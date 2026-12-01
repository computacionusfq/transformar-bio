"""Verifies the generated archive site (site/_site/) before it is published.

    python3 site/build.py && python3 site/check.py

1. Every internal link and resource (href, src, CSS url()) resolves to a file in
   site/_site/, and none is root-absolute ("/…"), so the site works both at the
   domain root (transformar.bio) and under a GitHub Pages project path
   (<owner>.github.io/<repository>/), whatever the owner and the repository are called.
2. No third-party resources are loaded (scripts, styles, images, fonts, frames):
   external URLs may only appear as links (<a href>).
3. Every opportunity in opportunities/index.csv has its page in the three languages.
4. 404.html redirects old portal URLs correctly on both hosts. Runs its script in
   Node with a simulated `location`; skipped with a notice if Node is not installed.
5. Links to the repository are consistent: all of them go to the one address that
   site/repo.py resolves (never to another copy of the repository), use the ref HEAD
   instead of a branch name, and point to files and folders that exist.

Standard library only. Exits with code 1 on any problem.
"""
import csv
import json
import os
import re
import shutil
import subprocess
import sys
from html.parser import HTMLParser

import repo

SITE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(SITE)
OUT = os.path.join(SITE, '_site')
LANGS = ('en', 'es', 'pt')
RESOURCE_TAGS = {('script', 'src'), ('link', 'href'), ('img', 'src'), ('source', 'src'),
                 ('source', 'srcset'), ('iframe', 'src'), ('video', 'src'), ('audio', 'src'), ('embed', 'src')}


class Refs(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links, self.resources, self.ids = [], [], set()

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get('id'):
            self.ids.add(a['id'])
        if tag == 'a' and a.get('href'):
            self.links.append(a['href'])
        for t, attr in RESOURCE_TAGS:
            if tag == t and a.get(attr):
                if tag == 'link' and a.get('rel') not in ('stylesheet', 'icon', 'apple-touch-icon', 'manifest', 'preload'):
                    continue
                self.resources.append(a[attr].split()[0])


def local(page, url):
    """Path of a relative URL inside _site, or None for external/anchor/data URLs."""
    if re.match(r'[a-z][a-z0-9+.-]*:', url, re.I) or url.startswith(('#', '//')):
        return None
    path = url.split('#', 1)[0].split('?', 1)[0]
    if not path:
        return None
    dest = os.path.normpath(os.path.join(os.path.dirname(page), path))
    if os.path.isdir(dest):
        dest = os.path.join(dest, 'index.html')
    return dest


def static_checks(problems):
    pages = []
    for base, _, files in os.walk(OUT):
        for f in files:
            if f.endswith('.html'):
                pages.append(os.path.join(base, f))
    n_links = 0
    for page in sorted(pages):
        rel = os.path.relpath(page, OUT)
        p = Refs()
        p.feed(open(page, encoding='utf-8').read())
        for kind, urls in (('link', p.links), ('resource', p.resources)):
            for url in urls:
                if url.startswith('/') and not url.startswith('//'):
                    problems.append(f'{rel}: root-absolute {kind} {url} (breaks under a GitHub Pages project path)')
                    continue
                if kind == 'resource' and re.match(r'(https?:)?//', url):
                    problems.append(f'{rel}: third-party resource {url}')
                    continue
                dest = local(page, url)
                if dest is None:
                    continue
                n_links += 1
                if rel != '404.html' and not os.path.exists(dest):
                    problems.append(f'{rel}: broken {kind} {url}')
    for css in (os.path.join(b, f) for b, _, fs in os.walk(OUT) for f in fs if f.endswith('.css')):
        for url in re.findall(r'url\(\s*["\']?([^"\')]+)', open(css, encoding='utf-8').read()):
            if re.match(r'(https?:)?//', url):
                problems.append(f'{os.path.relpath(css, OUT)}: third-party resource {url}')
            elif not url.startswith('data:') and not os.path.exists(local(css, url) or ''):
                problems.append(f'{os.path.relpath(css, OUT)}: broken url({url})')
    return pages, n_links


def corpus_checks(problems):
    rows = list(csv.DictReader(open(os.path.join(ROOT, 'opportunities', 'index.csv'), encoding='utf-8')))
    for r in rows:
        for lang in LANGS:
            if not os.path.exists(os.path.join(OUT, lang, 'opportunities', r['slug'] + '.html')):
                problems.append(f'missing page {lang}/opportunities/{r["slug"]}.html')
    # Expert-edited opportunities (never published in the portal): page in the three
    # languages, each one carrying the notice that says so.
    edited = os.path.join(ROOT, 'opportunities', 'expert-edited', 'index.csv')
    if os.path.exists(edited):
        for r in csv.DictReader(open(edited, encoding='utf-8')):
            for lang in LANGS:
                page = os.path.join(OUT, lang, 'opportunities', r['slug'] + '.html')
                if not os.path.exists(page):
                    problems.append(f'missing page {lang}/opportunities/{r["slug"]}.html (expert-edited)')
                elif 'class="note ee"' not in open(page, encoding='utf-8').read():
                    problems.append(f'{lang}/opportunities/{r["slug"]}.html: expert-edited page without its notice')
    return rows


def repo_checks(problems, pages):
    """Every link to the repository goes to the address resolved by site/repo.py, with
    the ref HEAD, and to something that exists in the working tree."""
    url, origin = repo.resolve()
    host, name = url.split('/')[2], url.rsplit('/', 1)[1]
    other = re.compile(r'https?://%s/([\w.-]+)/%s(?![\w.-])' % (re.escape(host), re.escape(name)))
    n = 0
    for page in sorted(pages):
        rel = os.path.relpath(page, OUT)
        text = open(page, encoding='utf-8').read()
        for m in other.finditer(text):
            if m.group(0) != url:
                problems.append(f'{rel}: mentions another copy of the repository ({m.group(0)}); expected {url}')
        p = Refs()
        p.feed(text)
        for link in p.links:
            if link != url and not link.startswith(url + '/'):
                continue
            n += 1
            if link == url:
                continue
            m = re.fullmatch(r'/(tree|blob)/([^/]+)/(.+?)/?', link[len(url):].split('#', 1)[0])
            if not m:
                problems.append(f'{rel}: repository link of unknown form {link}')
            elif m.group(2) != repo.REF:
                problems.append(f'{rel}: repository link tied to a branch name ({m.group(2)}), use {repo.REF}: {link}')
            else:
                dest = os.path.join(ROOT, m.group(3))
                if not (os.path.isdir(dest) if m.group(1) == 'tree' else os.path.isfile(dest)):
                    problems.append(f'{rel}: repository link to a path that does not exist: {m.group(3)}')
    return n, url, origin


# Any GitHub Pages project address: the owner and the repository name are examples,
# so that nothing here depends on where the repository finally lives.
PAGES_EXAMPLE = ('https://some-owner.github.io', '/some-repository/')

NODE_HARNESS = r'''
const fs = require('fs');
const html = fs.readFileSync(process.argv[1], 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
const cases = JSON.parse(process.argv[2]);
const out = [];
for (const c of cases) {
  const u = new URL(c.url);
  let replaced = null;
  const el = () => ({ set src(v) {}, set textContent(v) {}, set innerHTML(v) {} });
  const sandbox = {
    location: { pathname: u.pathname, hostname: u.hostname, hash: u.hash, replace: (t) => { replaced = t; } },
    navigator: { languages: [c.nav || 'en'], language: c.nav || 'en' },
    document: { documentElement: {}, getElementById: el },
  };
  new Function('location', 'navigator', 'document', script)(sandbox.location, sandbox.navigator, sandbox.document);
  out.push({ url: c.url, got: replaced, want: c.want });
}
console.log(JSON.stringify(out));
'''


def redirect_checks(problems, rows):
    node = shutil.which('node')
    if not node:
        print('  (skipped: Node is not installed, 404.html redirects not tested)')
        return 0
    rid, slug = rows[0]['id'], rows[0]['slug']
    cases = []
    for origin, base in (('https://transformar.bio', '/'), PAGES_EXAMPLE):
        p = base
        cases += [
            {'url': f'{origin}{p}transformation/{rid}', 'nav': 'es', 'want': f'{base}es/opportunities/{slug}.html'},
            {'url': f'{origin}{p}transformation/{rid}/', 'nav': 'pt', 'want': f'{base}pt/opportunities/{slug}.html'},
            {'url': f'{origin}{p}explore', 'nav': 'en', 'want': f'{base}en/opportunities/'},
            {'url': f'{origin}{p}about', 'nav': 'es', 'want': f'{base}es/history.html'},
            {'url': f'{origin}{p}login', 'nav': 'fr', 'want': f'{base}en/'},
            {'url': f'{origin}{p}es/no-such-page', 'nav': 'en', 'want': None},
        ]
    res = subprocess.run([node, '-e', NODE_HARNESS, os.path.join(OUT, '404.html'), json.dumps(cases)],
                         capture_output=True, text=True)
    if res.returncode:
        problems.append(f'404.html script failed in Node: {res.stderr.strip()[:300]}')
        return 0
    for r in json.loads(res.stdout):
        if r['got'] != r['want']:
            problems.append(f'404.html: {r["url"]} → {r["got"]} (expected {r["want"]})')
        elif r['got'] and not os.path.exists(local(os.path.join(OUT, 'x'), r['got'][len(PAGES_EXAMPLE[1]) if r['got'].startswith(PAGES_EXAMPLE[1]) else 1:])):
            problems.append(f'404.html: {r["url"]} redirects to a page that does not exist ({r["got"]})')
    return len(cases)


def main():
    if not os.path.isdir(OUT):
        sys.exit('✗ site/_site/ does not exist: run python3 site/build.py first')
    problems = []
    pages, n_links = static_checks(problems)
    rows = corpus_checks(problems)
    n_redirects = redirect_checks(problems, rows)
    n_repo, repo_url, repo_from = repo_checks(problems, pages)
    size = sum(os.path.getsize(os.path.join(b, f)) for b, _, fs in os.walk(OUT) for f in fs)
    if problems:
        print(f'✗ {len(problems)} problems:')
        for p in problems[:80]:
            print('   ', p)
        sys.exit(1)
    print(f'✓ site/_site/: {len(pages)} pages, {n_links} internal links and resources resolved, '
          f'no third-party resources, {len(rows)} opportunities × {len(LANGS)} languages, '
          f'{n_redirects} old-portal redirects tested on both hosts, '
          f'{n_repo} repository links → {repo_url} ({repo_from}), {size / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
