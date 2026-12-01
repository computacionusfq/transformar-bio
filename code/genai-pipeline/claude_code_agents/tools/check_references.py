#!/usr/bin/env python3
"""Check the documentary evidence of portal-format opportunities.

Language models invent references and attach real DOIs to the wrong articles
(Phase 2 evaluation). For every evidence this script:
  - with a DOI: asks CrossRef whether it exists and compares the registered title
    with the evidence description;
  - without a DOI: checks that the URL answers.

Usage:
    python3 check_references.py output/converted/ [--json] [--max N]
Set CROSSREF_MAILTO=you@example.org to use CrossRef's polite pool.

Verdicts:
  OK          DOI exists and its registered authors (or, without authors, its title)
              match what the evidence declares
  MISMATCH    DOI exists but none of the declared authors wrote it — the typical
              hallucination: a real DOI attached to an invented citation
  REVIEW      DOI exists; the description is a paraphrase without authors, so a
              person (or the reference-checker agent) must compare the titles
  NOT_FOUND   DOI unknown to CrossRef, or URL answers 404/410
  UNREACHABLE network error, timeout, or a publisher refusing scripts
  URL_OK      no DOI; the URL answers
Exit code 1 if any MISMATCH or NOT_FOUND. Standard library only; read-only.
"""
import argparse
import glob
import json
import os
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request

DOI = re.compile(r'10\.\d{4,9}/[^\s"<>?#]+', re.I)
UA = 'transformar-bio-reference-check/1.0 (+https://github.com/EL-BID)'


def words(s):
    s = unicodedata.normalize('NFKD', s or '').encode('ascii', 'ignore').decode().lower()
    return {w for w in re.findall(r'[a-z0-9]{4,}', s)}


def similarity(a, b):
    a, b = words(a), words(b)
    return len(a & b) / len(a) if a and b else 0.0  # share of the registered title found in the description


def surnames(text):
    """Surnames in an APA-style citation: 'Luzardo, F. H., Costa, J. S., & Silva, V. L.'"""
    found = re.findall(r"([A-ZÀ-Ý][A-Za-zÀ-ÿ'\-]+(?: [A-ZÀ-Ý][A-Za-zÀ-ÿ'\-]+)?), (?:[A-Z]\.\s?-?){1,3}", text or '')
    return {w for name in found for w in words(name)}


def get(url, timeout=20):
    req = urllib.request.Request(url, headers={'User-Agent': UA, 'Accept': 'application/json'})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.status, r.read()


def check_doi(doi):
    q = f'?mailto={urllib.parse.quote(os.environ["CROSSREF_MAILTO"])}' if os.environ.get('CROSSREF_MAILTO') else ''
    try:
        _, body = get(f'https://api.crossref.org/works/{urllib.parse.quote(doi)}{q}')
        msg = json.loads(body)['message']
        authors = {w for au in msg.get('author') or [] for w in words(au.get('family', ''))}
        return 'FOUND', (msg.get('title') or [''])[0], (msg.get('issued', {}).get('date-parts') or [[None]])[0][0], authors
    except urllib.error.HTTPError as e:
        return ('NOT_FOUND' if e.code == 404 else 'UNREACHABLE'), '', None, set()
    except Exception:
        return 'UNREACHABLE', '', None, set()


def check_url(url):
    try:
        status, _ = get(url, timeout=15)
        return 'URL_OK' if status < 400 else 'NOT_FOUND'
    except urllib.error.HTTPError as e:
        # Publishers often refuse scripts (401/403/429) although the page exists
        return 'NOT_FOUND' if e.code in (404, 410) else 'UNREACHABLE'
    except Exception:
        return 'UNREACHABLE'


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('paths', nargs='+')
    ap.add_argument('--json', action='store_true')
    ap.add_argument('--max', type=int, default=0, help='check at most N evidences')
    a = ap.parse_args()
    files = []
    for p in a.paths:
        files += sorted(glob.glob(os.path.join(p, '*.json'))) if os.path.isdir(p) else [p]
    results, done = [], 0
    for f in files:
        evs = (json.load(open(f, encoding='utf-8')).get('transformation_process') or {}).get('evidences') or []
        for ev in evs:
            if a.max and done >= a.max:
                break
            url, desc = ev.get('evidence_url') or '', ev.get('url_description') or ''
            m = DOI.search(url) or DOI.search(desc)
            if m:
                doi = m.group(0).rstrip('.,;)')
                found, title, year, authors = check_doi(doi)
                declared = surnames(desc)
                sim = similarity(title, desc) if found == 'FOUND' else None
                if found != 'FOUND':
                    verdict = found
                elif declared and authors:
                    verdict = 'OK' if declared & authors else 'MISMATCH'
                else:
                    verdict = 'OK' if sim >= 0.5 else 'REVIEW'
                results.append({'file': f, 'doi': doi, 'verdict': verdict, 'registered_title': title,
                                'registered_year': year, 'declared_year': ev.get('publishing_year'),
                                'title_overlap': sim, 'declared_authors': sorted(declared),
                                'registered_authors': sorted(authors), 'description': desc[:160]})
                time.sleep(0.2)
            elif url:
                results.append({'file': f, 'url': url, 'verdict': check_url(url), 'description': desc[:160]})
            done += 1
    if a.json:
        print(json.dumps(results, ensure_ascii=False, indent=2))
    else:
        for r in results:
            ref = r.get('doi') or r.get('url')
            print(f"[{r['verdict']}] {os.path.basename(r['file'])}  {ref}")
            if r['verdict'] in ('MISMATCH', 'REVIEW'):
                print(f"    registered: {r['registered_title'][:110]}")
                print(f"    declared:   {r['description'][:110]}")
        counts = {}
        for r in results:
            counts[r['verdict']] = counts.get(r['verdict'], 0) + 1
        print('\n' + ' · '.join(f'{k} {v}' for k, v in sorted(counts.items())) + f'  ({len(results)} evidences)')
    sys.exit(1 if any(r['verdict'] in ('MISMATCH', 'NOT_FOUND') for r in results) else 0)


if __name__ == '__main__':
    main()
