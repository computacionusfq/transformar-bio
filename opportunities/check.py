#!/usr/bin/env python3
"""Verifica el corpus de oportunidades: los criterios de aceptación del entregable 3.

  1. Cada oportunidad tiene sus tres páginas (en, es, pt) con el mismo nombre.
  2. El front-matter es válido según la especificación de CLAUDE.md.
  3. Cada página declara si es original o traducción automática y si la contribución
     es humana o de IA, de forma coherente entre idiomas (una sola original).
  4. Los enlaces entre idiomas y las imágenes resuelven.
  5. No hay datos de usuarios (correos) ni tokens de sesión en los enlaces.
  6. index.csv coincide con las páginas, y la instantánea de origen pasa sus sumas.
  7. Las oportunidades con edición experta (opportunities/expert-edited/, no publicadas
     en el portal) cumplen lo mismo, llevan su estado en el front-matter y el aviso en
     la página, y ninguna coincide con una oportunidad publicada.

Uso: python3 opportunities/check.py      (desde la raíz del repositorio o desde cualquier lugar)
Sale con código 1 si hay errores. Solo biblioteca estándar.
"""
import csv
import hashlib
import json
import os
import re
import sys
from collections import defaultdict

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
OPP = os.path.join(REPO, 'opportunities')
EDITED = os.path.join(OPP, 'expert-edited')  # con edición experta, no publicadas en el portal
LANGS = ('en', 'es', 'pt')
REQUIRED = ('id', 'slug', 'title', 'language', 'original_language', 'translation', 'contribution', 'source', 'generated_by')
ENUMS = {'language': set(LANGS), 'original_language': set(LANGS), 'translation': {'original', 'automatic'},
         'contribution': {'human', 'ai'}, 'contributor_role': {'expert', 'contributor', 'administrator'},
         'biomass_class': {'N', 'R', 'P'}, 'status': {'expert-edited'},
         'portal_status': {'CHANGES_REQUESTED', 'AWAITING_CURATION', 'IN_CURATION'}}
LISTS = ('common_names', 'products_or_services', 'developed_technologies', 'industrial_applications', 'sdgs')
DATE = re.compile(r'^\d{4}-\d{2}-\d{2}$')
EMAIL = re.compile(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}')
MT_NOTICE = {'en': 'Machine translation', 'es': 'Traducción automática', 'pt': 'Tradução automática'}
EE_NOTICE = {'en': 'not published in the portal', 'es': 'no publicada en el portal', 'pt': 'não publicada no portal'}
EE_REQUIRED = ('status', 'portal_status', 'reviewed_at')

errors = []


def err(where, msg):
    errors.append(f'{where}: {msg}')


def front_matter(path):
    text = open(path, encoding='utf-8').read()
    m = re.match(r'---\n(.*?)\n---\n', text, re.S)
    if not m:
        err(path, 'sin front-matter'); return {}, text
    fm = {}
    for line in m.group(1).split('\n'):
        k, _, v = line.partition(': ')
        try:
            fm[k] = json.loads(v)  # valores en JSON (subconjunto de YAML)
        except json.JSONDecodeError:
            err(path, f'valor no válido en «{k}»')
    return fm, text[m.end():]


def revisar(BASE, RAW, EE):
    """Revisa una carpeta de páginas: la publicada (OPP) o la de edición experta."""
    pages = {}
    for lang in LANGS:
        for f in sorted(os.listdir(os.path.join(BASE, lang))):
            if not f.endswith('.md'):
                continue
            path = os.path.join(BASE, lang, f)
            rel = os.path.relpath(path, REPO)
            fm, body = front_matter(path)
            pages[(lang, f[:-3])] = fm
            for k in REQUIRED:
                if k not in fm:
                    err(rel, f'falta «{k}»')
            for k, allowed in ENUMS.items():
                if k in fm and fm[k] not in allowed:
                    err(rel, f'«{k}» = {fm[k]!r} no permitido')
            for k in LISTS:
                if k in fm and (not isinstance(fm[k], list) or not all(isinstance(x, str) for x in fm[k])):
                    err(rel, f'«{k}» debe ser una lista de textos')
            for k in ('created_at', 'curated_at', 'reviewed_at', 'validated_at'):
                if k in fm and not DATE.match(str(fm[k])):
                    err(rel, f'«{k}» no es una fecha AAAA-MM-DD')
            if fm.get('slug') != f[:-3]:
                err(rel, 'el slug no coincide con el nombre del archivo')
            if fm.get('language') != lang:
                err(rel, f'language = {fm.get("language")!r} en la carpeta {lang}/')
            if (fm.get('translation') == 'original') != (fm.get('language') == fm.get('original_language')):
                err(rel, 'translation incoherente con original_language')
            if fm.get('translation') == 'automatic' and MT_NOTICE[lang] not in body:
                err(rel, 'traducción automática sin el aviso en la página')
            if EE:
                for k in EE_REQUIRED:
                    if k not in fm:
                        err(rel, f'falta «{k}» (edición experta)')
                if EE_NOTICE[lang] not in body:
                    err(rel, 'edición experta sin el aviso de que no se publicó en el portal')
                if fm.get('curated_at'):
                    err(rel, 'una edición experta no lleva curated_at: no se publicó tras la curación')
            elif 'status' in fm:
                err(rel, 'una oportunidad publicada no lleva «status»')
            for target in re.findall(r'\]\((\.\./[^)\s]+)\)', body):
                if not os.path.exists(os.path.normpath(os.path.join(BASE, lang, target))):
                    err(rel, f'enlace roto {target}')
            if fm.get('image') and not os.path.exists(os.path.normpath(os.path.join(BASE, lang, fm['image']))):
                err(rel, 'la imagen no existe')
            if EMAIL.search(body) or EMAIL.search(json.dumps(fm)):
                err(rel, 'contiene una dirección de correo')
            if 'casa_token' in body:
                err(rel, 'enlace con token de sesión (casa_token)')

    # Coherencia entre idiomas
    by_id = defaultdict(dict)
    for (lang, slug), fm in pages.items():
        by_id[fm.get('id')][lang] = (slug, fm)
    for i, versions in sorted(by_id.items(), key=lambda kv: str(kv[0])):
        if set(versions) != set(LANGS):
            err(f'oportunidad {i}', f'faltan idiomas: {sorted(set(LANGS) - set(versions))}')
        if len({s for s, _ in versions.values()}) > 1:
            err(f'oportunidad {i}', 'nombres de archivo distintos entre idiomas')
        fms = [fm for _, fm in versions.values()]
        if sum(fm.get('translation') == 'original' for fm in fms) != 1:
            err(f'oportunidad {i}', 'debe haber exactamente una versión original')
        for k in ('original_language', 'contribution', 'species', 'created_at', 'curated_at'):
            if len({json.dumps(fm.get(k)) for fm in fms}) > 1:
                err(f'oportunidad {i}', f'«{k}» difiere entre idiomas')
        # Nombres propios (empresas, financiadores) idénticos en los tres idiomas
        def propios(lang_slug):
            lang, slug = lang_slug
            body = open(os.path.join(BASE, lang, slug + '.md'), encoding='utf-8').read()
            return re.findall(r'^\| (?:Reference businesses|Empresas referentes|Empresas de referência|Donors|Donantes|Doadores)[^|]*\| (.*) \|$', body, re.M)
        if len({json.dumps(propios((l, s))) for l, (s, _) in versions.items()}) > 1:
            err(f'oportunidad {i}', 'nombres de empresas o financiadores distintos entre idiomas (no se traducen)')

    # index.csv
    with open(os.path.join(BASE, 'index.csv'), encoding='utf-8') as fh:
        index = {int(r['id']): r['slug'] for r in csv.DictReader(fh)}
    for i, versions in by_id.items():
        if index.get(i) != next(iter(versions.values()))[0]:
            err(os.path.relpath(os.path.join(BASE, 'index.csv'), REPO), f'la oportunidad {i} falta o tiene otro slug')
    if set(index) - set(by_id):
        err(os.path.relpath(os.path.join(BASE, 'index.csv'), REPO), f'ids sin páginas: {sorted(set(index) - set(by_id))}')

    # Instantánea de origen
    sources = {fm.get('source', '').split()[-1] for fm in pages.values() if fm.get('source')}
    for snap in sorted(sources):
        d = os.path.join(REPO, 'raw', RAW, snap)
        sums = os.path.join(d, 'SHA256SUMS')
        if not os.path.exists(sums):
            err(f'raw/{RAW}/{snap}', 'falta SHA256SUMS'); continue
        for line in open(sums, encoding='utf-8'):
            h, _, name = line.strip().partition('  ')
            p = os.path.join(d, name)
            if not os.path.exists(p) or hashlib.sha256(open(p, 'rb').read()).hexdigest() != h:
                err(f'raw/{RAW}/{snap}', f'{name} no coincide con su suma')

    return by_id, pages, sources


by_id, pages, sources = revisar(OPP, 'portal-export', False)
ee_by_id, ee_pages, ee_sources = revisar(EDITED, 'expert-edited', True) if os.path.isdir(EDITED) else ({}, {}, set())
for i in sorted(set(by_id) & set(ee_by_id), key=str):
    err(f'oportunidad {i}', 'está publicada y además en expert-edited/: manda la publicada')

n = len(by_id)
if errors:
    print(f'✗ {len(errors)} problemas en el corpus ({n} oportunidades):')
    for e_ in errors:
        print('   ', e_)
    sys.exit(1)
auto = sum(fm.get('translation') == 'automatic' for fm in pages.values())
print(f'✓ corpus válido: {n} oportunidades × {len(LANGS)} idiomas = {len(pages)} páginas '
      f'({auto} traducciones automáticas), index.csv e instantánea {", ".join(sorted(sources))} coherentes')
if ee_by_id:
    print(f'✓ edición experta (no publicadas en el portal): {len(ee_by_id)} oportunidades × {len(LANGS)} idiomas = '
          f'{len(ee_pages)} páginas, fuente raw/expert-edited/{", ".join(sorted(ee_sources))}')
