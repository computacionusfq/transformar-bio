"""Revisión de la wiki y de los enlaces de todo el acervo.

    python3 wiki/check.py

Comprueba:
  1. El front-matter de cada página de wiki/: campos obligatorios, tipo válido,
     resumen de hasta 160 caracteres, fuentes que existen.
  2. Que ningún enlace relativo de ningún Markdown del repositorio esté roto
     (enlaces e imágenes; un enlace a una carpeta cuenta si la carpeta existe).
  3. Que no haya [[wikilinks]] ni anclas a encabezados de otra página, que GitHub y
     Obsidian resuelven distinto.
  4. Que ninguna página quede huérfana: cada página de wiki/ recibe al menos un
     enlace desde otra página que no sea index.md; cada página de opportunities/ y
     de md/, al menos uno desde cualquier página.
  5. Que ningún Markdown enlace al propio repositorio con su dirección de GitHub:
     entre páginas del acervo los enlaces son relativos, para que sigan funcionando
     si el repositorio cambia de organización o de nombre (y en una copia local).
Solo biblioteca estándar. Sale con código 1 si hay problemas.
"""
import os
import re
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP_DIRS = {'.git', '_site', 'node_modules', '__pycache__', '.obsidian'}
TYPES = {'overview', 'phase', 'concept', 'process', 'event', 'lessons', 'guide', 'glossary'}
REQUIRED = ('title', 'type', 'summary', 'sources', 'updated')
LINK = re.compile(r'!?\[(?:[^\]\[]|\[[^\]]*\])*\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\s*\)')
HTML_SRC = re.compile(r'<(?:img|a)\b[^>]*\b(?:src|href)="([^"]+)"', re.I)

# La dirección del repositorio no se escribe en ninguna parte: site/repo.py la deduce.
sys.path.insert(0, os.path.join(ROOT, 'site'))
import repo  # noqa: E402

OWN = re.compile(r'https?://(?:www\.)?(?:github\.com|raw\.githubusercontent\.com)/[\w.-]+/(?:%s)(?![\w.-])'
                 % '|'.join(sorted({re.escape(u.rsplit('/', 1)[1]) for u in (repo.resolve()[0], repo.DEFAULT_REPO_URL)})), re.I)


def markdown_files():
    for base, dirs, files in os.walk(ROOT):
        dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
        for f in sorted(files):
            if f.endswith('.md'):
                yield os.path.join(base, f)


def front_matter(text):
    """Front-matter YAML sencillo: escalares, listas [..] y listas con guiones."""
    m = re.match(r'---\n(.*?)\n---\n', text, re.S)
    if not m:
        return None
    data, key = {}, None
    for line in m.group(1).splitlines():
        if re.match(r'\s+-\s+', line) and key:
            data.setdefault(key, [])
            if isinstance(data[key], list):
                data[key].append(line.split('-', 1)[1].strip().strip('"\''))
            continue
        kv = re.match(r'([A-Za-z_]+):\s*(.*?)\s*(?:#.*)?$', line)
        if kv:
            key, value = kv.group(1), kv.group(2)
            if value == '':
                data[key] = []
            elif value.startswith('['):
                data[key] = [v.strip().strip('"\'') for v in value.strip('[]').split(',') if v.strip()]
            else:
                data[key] = value.strip('"\'')
    return data


def without_code(text):
    text = re.sub(r'^(```|~~~).*?^\1', '', text, flags=re.S | re.M)
    return re.sub(r'`[^`\n]*`', '', text)


def resolve(page, target):
    path = target.split('#', 1)[0].split('?', 1)[0]
    if not path:
        return None
    path = re.sub(r'%20', ' ', path)
    return os.path.normpath(os.path.join(os.path.dirname(page), path))


def main():
    problems = []
    inbound = defaultdict(set)
    pages = list(markdown_files())

    for page in pages:
        rel = os.path.relpath(page, ROOT)
        text = open(page, encoding='utf-8').read()
        body = without_code(text)
        if rel.startswith('wiki/') and rel != 'wiki/README.md':
            fm = front_matter(text)
            if fm is None:
                problems.append(f'{rel}: sin front-matter')
            else:
                for k in REQUIRED:
                    if not fm.get(k):
                        problems.append(f'{rel}: falta «{k}» en el front-matter')
                if fm.get('type') and fm['type'] not in TYPES:
                    problems.append(f'{rel}: tipo «{fm["type"]}» no válido')
                if len(fm.get('summary', '')) > 160:
                    problems.append(f'{rel}: el resumen pasa de 160 caracteres')
                for src in fm.get('sources', []) if isinstance(fm.get('sources'), list) else []:
                    if not os.path.exists(os.path.join(ROOT, src)):
                        problems.append(f'{rel}: la fuente {src} no existe')
            if '[[' in body:
                problems.append(f'{rel}: usa [[wikilinks]]')
        for target in LINK.findall(body) + HTML_SRC.findall(body):
            if OWN.match(target):
                problems.append(f'{rel}: enlace absoluto al propio repositorio → {target} (usar una ruta relativa)')
            if re.match(r'[a-z][a-z0-9+.-]*:', target, re.I) or target.startswith('#'):
                continue
            dest = resolve(page, target)
            if dest is None:
                continue
            if not os.path.exists(dest):
                problems.append(f'{rel}: enlace roto → {target}')
                continue
            if '#' in target and dest != page and rel.startswith('wiki/'):
                problems.append(f'{rel}: ancla a otra página → {target}')
            if os.path.isdir(dest):
                dest = os.path.join(dest, 'README.md')
            if dest != page:
                inbound[dest].add(rel)

    index = 'index.md'
    for page in pages:
        rel = os.path.relpath(page, ROOT)
        if os.path.basename(rel) == 'README.md' or rel in (index, 'log.md', 'CLAUDE.md'):
            continue
        sources = inbound.get(page, set())
        if rel.startswith('wiki/'):
            if not sources - {index}:
                problems.append(f'{rel}: página huérfana (solo la enlaza el índice, o nadie)')
        elif rel.startswith(('opportunities/', 'md/')) and not sources:
            problems.append(f'{rel}: página huérfana')

    if problems:
        print(f'✗ {len(problems)} problemas:')
        for p in problems:
            print('   ', p)
        sys.exit(1)
    n_wiki = sum(1 for p in pages if os.path.relpath(p, ROOT).startswith('wiki/'))
    n_links = sum(len(v) for v in inbound.values())
    print(f'✓ {len(pages)} páginas Markdown ({n_wiki} de la wiki): front-matter válido, '
          f'{n_links} enlaces internos sin roturas y todos relativos, sin páginas huérfanas')


if __name__ == '__main__':
    main()
