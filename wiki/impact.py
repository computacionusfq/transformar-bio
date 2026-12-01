"""Qué hay que revisar en la wiki después de añadir, cambiar o retirar fuentes.

    python3 wiki/impact.py [--ref <commit>] [--actualizar]

La wiki la escriben personas o agentes: no se regenera, se revisa. Este informe dice qué:

1. Fuentes cambiadas desde <ref> (por defecto, el último commit) en md/, raw/,
   opportunities/ y data/, y las páginas de la wiki que las citan (en `sources:` o
   con un enlace): son las que hay que releer.
2. Fuentes retiradas que alguna página todavía cita (wiki/check.py además fallará).
3. Documentos de md/ que ninguna página de la wiki cita: los nuevos esperan su
   «ingesta» (resumirlos e integrarlos en las páginas que correspondan, ver CLAUDE.md).
4. Cifras del acervo (oportunidades, países, documentos, imágenes, cuentas…) que
   cambiaron respecto de wiki/facts.json, y los lugares del texto (README, wiki,
   páginas del sitio) donde todavía aparece el valor anterior.

Con --actualizar reescribe wiki/facts.json con las cifras actuales, una vez revisado
el texto. Solo informa: sale con 0 aunque haya pendientes. Solo biblioteca estándar.
"""
import csv
import glob
import json
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check import LINK, front_matter, without_code  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FACTS = os.path.join(ROOT, 'wiki', 'facts.json')
SOURCES = ('md/', 'raw/', 'opportunities/', 'data/')
# Texto redactado a mano donde pueden quedar cifras viejas (no los generados ni la bitácora)
PROSE = ['README.md', 'CLAUDE.md', 'CONTRIBUTING.md', 'wiki/*.md', 'data/README.md', 'opportunities/README.md',
         'raw/README.md', 'md/README.md', 'code/README.md', 'code/portal/README.md', 'site/README.md', 'site/*.py']
# cifra → expresiones que la acompañan en el texto (es, en, pt)
NOUNS = {
    'opportunities': r'oportunidades|opportunities',
    'countries': r'pa[ií]ses|countries',
    'corpus_pages': r'p[aá]ginas|pages',
    'documents': r'documentos|documents',
    'originals': r'original(?:es|s|is)?\b',
    'md_only': r'solo (?:como |la )?conversi[oó]n|only as (?:a )?conversion',
    'conversions': r'conversiones|conversions|convers[õo]es',
    'images_published': r'im[aá]genes publicadas|images published|publicaron',
    'images_withheld': r'retiradas|withheld',
    'accounts': r'cuentas|accounts|contas',
    'curator_applications': r'postulaciones|applications|candidaturas',
    'ratings': r'valoraciones|ratings|avalia[çc][õo]es',
    'curation_rounds': r'rondas|rounds',
    'evidences': r'evidencias|evidences|evid[êe]ncias',
    'expert_edited': r'(?:con )?edici[oó]n experta|expert-edited',
    'wiki_pages': r'p[aá]ginas de (la )?wiki|wiki pages',
}


def facts():
    rows = list(csv.DictReader(open(os.path.join(ROOT, 'opportunities', 'index.csv'), encoding='utf-8')))
    manifest = list(csv.DictReader(open(os.path.join(ROOT, 'raw', 'MANIFEST.csv'), encoding='utf-8')))
    counts = {r['table']: int(r['rows']) for r in csv.DictReader(open(os.path.join(ROOT, 'data', 'row-counts.csv'), encoding='utf-8'))}
    ev = os.path.join(ROOT, 'opportunities', 'evidence.json')
    ee = os.path.join(ROOT, 'opportunities', 'expert-edited', 'index.csv')  # no publicadas en el portal
    return {
        'opportunities': len(rows),
        'countries': len({r['country_code'] for r in rows if r['country_code']}),
        'corpus_pages': len(glob.glob(os.path.join(ROOT, 'opportunities', '*', '*.md'))),
        'documents': len(manifest),
        'originals': sum(1 for m in manifest if m['original']),
        'conversions': len(manifest),
        'md_only': sum(1 for m in manifest if not m['original']),
        'images_published': sum(int(m['imagenes'] or 0) for m in manifest),
        'images_withheld': sum(int(m['imagenes_retiradas'] or 0) for m in manifest),
        'accounts': counts.get('User', 0),
        'curator_applications': counts.get('CuratorApplication', 0),
        'ratings': counts.get('UserTransformationCrowdSourcingLike', 0),
        'curation_rounds': counts.get('TransformationOBJCuration', 0),
        'evidences': sum(1 for r in json.load(open(ev, encoding='utf-8'))['evidences'].values()
                         if not r.get('expert_edited_only')) if os.path.exists(ev) else 0,
        'expert_edited': len(list(csv.DictReader(open(ee, encoding='utf-8')))) if os.path.exists(ee) else 0,
        'wiki_pages': len([f for f in glob.glob(os.path.join(ROOT, 'wiki', '*.md')) if not f.endswith('README.md')]),
    }


def git(*args):
    r = subprocess.run(['git', '-C', ROOT, *args], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else ''


def changed_sources(ref):
    out = {}
    for line in git('diff', '--name-status', '--no-renames', ref).splitlines():
        st, path = line.split('\t', 1)
        if path.startswith(SOURCES) and not path.endswith('.py'):
            out[path] = {'A': 'añadida', 'D': 'retirada'}.get(st[0], 'cambiada')
    for path in git('ls-files', '--others', '--exclude-standard').splitlines():
        if path.startswith(SOURCES) and not path.endswith('.py'):
            out[path] = 'añadida'
    return out


def wiki_refs():
    """página de la wiki → rutas del repositorio que cita (sources y enlaces)."""
    refs = {}
    for page in sorted(glob.glob(os.path.join(ROOT, 'wiki', '*.md'))):
        rel = os.path.relpath(page, ROOT)
        text = open(page, encoding='utf-8').read()
        fm = front_matter(text) or {}
        cited = set(fm.get('sources') or []) if isinstance(fm.get('sources'), list) else set()
        for target in LINK.findall(without_code(text)):
            if re.match(r'[a-z][a-z0-9+.-]*:', target, re.I) or target.startswith('#'):
                continue
            p = os.path.normpath(os.path.join(os.path.dirname(rel), target.split('#')[0]))
            cited.add(p.rstrip('/'))
        refs[rel] = cited
    return refs


def cites(cited, path):
    """Solo cuentan las citas a archivos concretos: un enlace a una carpeta no es una cita."""
    return path in cited


def main():
    ref = sys.argv[sys.argv.index('--ref') + 1] if '--ref' in sys.argv else 'HEAD'
    changes = changed_sources(ref)
    refs = wiki_refs()
    lines = [f'Impacto en la wiki respecto de {ref}']

    to_review = {}
    for path, kind in sorted(changes.items()):
        for page, cited in refs.items():
            if cites(cited, path):
                to_review.setdefault(page, []).append(f'{path} ({kind})')
    n_changes = len(changes)
    lines.append(f'\n1. Fuentes cambiadas: {n_changes}' + (' — ninguna' if not n_changes else ''))
    for path, kind in sorted(changes.items())[:40]:
        lines.append(f'   {kind:9s} {path}')
    if n_changes > 40:
        lines.append(f'   … y {n_changes - 40} más')
    lines.append(f'\n2. Páginas de la wiki que citan esas fuentes: {len(to_review)}')
    for page, why in sorted(to_review.items()):
        lines.append(f'   {page}')
        for w in why[:8]:
            lines.append(f'      ← {w}')

    all_cited = set().union(*refs.values()) if refs else set()
    uncited = [os.path.relpath(f, ROOT) for f in sorted(glob.glob(os.path.join(ROOT, 'md', 'phase-*', '*.md')))
               if not cites(all_cited, os.path.relpath(f, ROOT))]
    new_uncited = [u for u in uncited if changes.get(u) == 'añadida']
    lines.append(f'\n3. Documentos de md/ que ninguna página de la wiki cita: {len(uncited)}'
                 + (f' (nuevos desde {ref}: {len(new_uncited)})' if new_uncited else ''))
    for u in new_uncited:
        lines.append(f'   NUEVO  {u}  → integrarlo en la wiki (ingesta)')

    now = facts()
    before = json.load(open(FACTS, encoding='utf-8')) if os.path.exists(FACTS) else {}
    diffs = {k: (before.get(k), v) for k, v in now.items() if before.get(k) is not None and before.get(k) != v}
    lines.append(f'\n4. Cifras del acervo que cambiaron: {len(diffs)}' + ('' if before else ' (sin wiki/facts.json previo)'))
    files = sorted({f for pat in PROSE for f in glob.glob(os.path.join(ROOT, pat))})
    for k, (old, new) in sorted(diffs.items()):
        lines.append(f'   {k}: {old} → {new}')
        rx = re.compile(r'(?<![\d.,])' + re.escape(str(old)) + r'(?![\d.,])\s+(?:[\wáéíóúñ]+\s+){0,3}?(?:' + NOUNS[k] + r')', re.I)
        for f in files:  # sobre el texto entero: la cifra y su sustantivo pueden caer en líneas distintas
            text = open(f, encoding='utf-8').read()
            for m in rx.finditer(text):
                i = text.count('\n', 0, m.start()) + 1
                lines.append(f'      {os.path.relpath(f, ROOT)}:{i}: {" ".join(m.group(0).split())[:110]}')
    print('\n'.join(lines))
    if '--actualizar' in sys.argv or not before:
        json.dump(now, open(FACTS, 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
        open(FACTS, 'a', encoding='utf-8').write('\n')
        print(f'\n→ wiki/facts.json {"actualizado" if before else "creado"}')


if __name__ == '__main__':
    main()
