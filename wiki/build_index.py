"""Genera index.md, el catálogo de todas las páginas del acervo (patrón LLM Wiki).

    python3 wiki/build_index.py

Lee el front-matter de wiki/, opportunities/es/ y md/phase-*/ y escribe en la raíz:
la wiki por tipo de página, el corpus con índices por clase de biomasa, país, nivel de
madurez tecnológica y ODS, los documentos de las Fases 1 y 2, el código (componentes,
puntos de entrada, rutas de la API y documentación original) y las guías del
repositorio. No editar index.md a mano. Solo biblioteca estándar.
"""
import glob
import os
import re
import sys
from collections import defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check import front_matter  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TYPE_ORDER = [('overview', 'Visión general'), ('phase', 'Fases'), ('process', 'Procesos'),
              ('concept', 'Conceptos'), ('event', 'Eventos'), ('lessons', 'Lecciones'),
              ('guide', 'Guías'), ('glossary', 'Referencia')]
BIOMASS_CLASS = {'N': 'Natural', 'R': 'Residual', 'P': 'Producida'}  # data/data-dictionary.md
GUIDES = [
    ('README.md', 'Presentación del repositorio: contexto, guía de uso e instalación, licencia'),
    ('CLAUDE.md', 'Esquema del acervo: capas, convenciones y cómo ampliarlo'),
    ('opportunities/README.md', 'El corpus de oportunidades y sus herramientas'),
    ('raw/README.md', 'Fuentes originales inmutables y su manifiesto'),
    ('md/README.md', 'Conversiones a Markdown de los documentos de las Fases 1 y 2'),
    ('data/README.md', 'Respaldo anonimizado de la base de datos: restaurar y verificar'),
    ('data/data-dictionary.md', 'Diccionario de datos: cada tabla, vista y columna'),
    ('code/README.md', 'El código: portal y pipeline de IA'),
    ('code/portal/README.md', 'Código original del portal: procedencia, arquitectura y cómo desplegarlo'),
    ('code/portal/API.md', 'Contrato de la API del portal (generado desde serverless.yml)'),
    ('code/genai-pipeline/README.md', 'Pipeline de IA generativa de la Fase 2'),
    ('site/README.md', 'Sitio estático de archivo (GitHub Pages)'),
    ('CONTRIBUTING.md', 'Cómo contribuir'),
    ('THIRD-PARTY-LICENSES.md', 'Licencias de las dependencias de terceros'),
    ('log.md', 'Bitácora del cierre'),
]


# Código: (carpeta, qué es, [(ruta relativa a la carpeta, para qué)])
CODE = [
    ('code/portal/webapp', 'Frontend del portal: React 18 (Create React App), Semantic UI, AWS Amplify', [
        ('README.md', 'instrucciones originales'), ('package.json', 'dependencias y scripts'),
        ('src/App.jsx', 'aplicación'), ('src/router', 'rutas y permisos por rol'),
        ('src/pages', 'pantallas'), ('src/components/forms', 'formularios de contribución y curación'),
        ('src/services/api', 'cliente de la API'), ('src/i18n/strings', 'textos en en, es y pt'),
        ('serverless.yml', 'despliegue en S3')]),
    ('code/portal/backend', 'API del portal: TypeScript sobre AWS Lambda y API Gateway (Serverless Framework)', [
        ('README.md', 'instrucciones originales'), ('serverless.yml', 'infraestructura y funciones'),
        ('src/handlers', 'una entrada por función'), ('src/functions', 'lógica de cada operación'),
        ('src/db/sql', 'esquema de la base'), ('src/common/aws', 'Cognito, SES, Translate'),
        ('documentation', 'especificación de las rutas')]),
    ('code/portal/resource-uploader', 'Carga inicial de catálogos en un despliegue nuevo (Node.js)', [
        ('README.md', 'instrucciones'), ('src/index.js', 'script'), ('csv', 'catálogos en CSV'), ('data', 'catálogos en JSON')]),
    ('code/portal/docs', 'Documentación de desarrollo y despliegue del portal (MkDocs)', [
        ('README.md', 'presentación'), ('backend/docs', 'backend'), ('webapp/docs', 'frontend')]),
    ('code/genai-pipeline', 'Pipeline de IA generativa de la Fase 2 (Python)', [
        ('README.md', 'documentación técnica'), ('run_pipeline.py', 'punto de entrada'),
        ('pipeline', 'etapas'), ('prompts', 'instrucciones a los modelos'),
        ('claude_code_agents/README.md', 'capa de agentes y revisores')]),
]
EXT = {'.js': 'JavaScript', '.jsx': 'JavaScript', '.ts': 'TypeScript', '.py': 'Python', '.sql': 'SQL',
       '.scss': 'SCSS', '.less': 'Less', '.md': 'Markdown', '.yml': 'YAML', '.yaml': 'YAML'}


def code_section():
    L = []
    filas, total = [], 0
    for carpeta, que, entradas in CODE:
        base = os.path.join(ROOT, carpeta)
        if not os.path.isdir(base):
            continue
        n, langs = 0, defaultdict(int)
        for d, dirs, files in os.walk(base):
            dirs[:] = [x for x in dirs if x not in ('node_modules', '__pycache__', '.venv')]
            for f in files:
                if f == '.DS_Store':
                    continue
                n += 1
                lang = EXT.get(os.path.splitext(f)[1])
                if lang and lang not in ('Markdown', 'YAML'):
                    langs[lang] += 1
        total += n
        lng = ', '.join(f'{k} ({v})' for k, v in sorted(langs.items(), key=lambda x: -x[1]))
        ent = ' · '.join(f'[`{e}`]({carpeta}/{e}) {d}' for e, d in entradas if os.path.exists(os.path.join(base, e)))
        filas.append(f'| [`{carpeta}/`]({carpeta}/) | {que} | {n} | {lng} | {ent} |')
    L += [f'## Código ({total} archivos)', '',
          'Los cuatro repositorios originales del portal y el pipeline de la Fase 2. Procedencia y '
          'arquitectura en [`code/README.md`](code/README.md) y [`code/portal/README.md`](code/portal/README.md); '
          'cómo volver a desplegarlo, en la [guía de despliegue](wiki/portal-architecture.md).', '',
          '| Componente | Qué es | Archivos | Lenguajes (archivos) | Puntos de entrada |', '|---|---|---:|---|---|']
    L += filas + ['']

    api = os.path.join(ROOT, 'code', 'portal', 'API.md')
    if os.path.exists(api):
        grupos = defaultdict(int)
        for m in re.finditer(r'^\| `(/[^`]*)` \| [A-Z]+ \|', open(api, encoding='utf-8').read(), re.M):
            grupos['/' + m.group(1).strip('/').split('/')[0]] += 1
        L += [f'### API del portal ({sum(grupos.values())} rutas)', '',
              'Detalle de cada ruta (autorización, función y uso desde el frontend) en '
              '[`code/portal/API.md`](code/portal/API.md).', '',
              '| Recurso | Rutas |', '|---|---:|']
        L += [f'| `{g}` | {n} |' for g, n in sorted(grupos.items())] + ['']

    docs = sorted(glob.glob(os.path.join(ROOT, 'code', 'portal', 'docs', '*', 'docs', '**', '*.md'), recursive=True))
    if docs:
        L += ['### Documentación original del portal (en inglés)', '', '| Página | Sitio |', '|---|---|']
        for f in docs:
            m = re.search(r'^# (.+)$', open(f, encoding='utf-8').read(), re.M)
            rel = os.path.relpath(f, ROOT)
            L.append(f'| [{cell(m.group(1) if m else os.path.basename(f))}]({rel}) | {rel.split("/")[3]} |')
        L.append('')
    return L


def read(path):
    return front_matter(open(path, encoding='utf-8').read()) or {}


def cell(text):
    return str(text or '').replace('|', '\\|').replace('\n', ' ')


def main():
    L = ['# Índice', '',
         '> Generado por `python3 wiki/build_index.py` desde el front-matter de las páginas. No editar a mano.', '',
         'Catálogo de todas las páginas del acervo de Transformar.bio. Para empezar, la '
         '[historia del proyecto](wiki/project-history.md); para entender una oportunidad, '
         '[qué es una oportunidad](wiki/opportunity-model.md).', '']

    # Wiki
    wiki = defaultdict(list)
    for f in sorted(glob.glob(os.path.join(ROOT, 'wiki', '*.md'))):
        if os.path.basename(f) != 'README.md':
            fm = read(f)
            wiki[fm.get('type', '')].append((os.path.relpath(f, ROOT), fm))
    n_wiki = sum(len(v) for v in wiki.values())
    L += [f'## Wiki ({n_wiki} páginas)', '', '| Página | Resumen |', '|---|---|']
    for t, label in TYPE_ORDER:
        for rel, fm in wiki.get(t, []):
            L.append(f'| [{cell(fm.get("title"))}]({rel}) | {cell(fm.get("summary"))} |')
    L.append('')

    # Corpus
    opps = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'opportunities', 'es', '*.md'))):
        fm = read(f)
        slug = os.path.basename(f)
        fm['links'] = ' · '.join(f'[{lang}](opportunities/{lang}/{slug})' for lang in ('es', 'en', 'pt')
                                 if os.path.exists(os.path.join(ROOT, 'opportunities', lang, slug)))
        fm['main'] = f'opportunities/es/{slug}'
        opps.append(fm)
    L += [f'## Oportunidades ({len(opps)})', '',
          'Títulos en español; el idioma original de cada una está en su página. Índice tabular en '
          '[`opportunities/index.csv`](opportunities/index.csv).', '',
          '| # | Oportunidad | Especie | País | TRL | Idiomas |', '|---:|---|---|---|---|---|']
    for o in opps:
        trl = (o.get('trl_eu') or '').split(':')[0]
        L.append(f'| {o.get("id")} | [{cell(o.get("title"))}]({o["main"]}) | *{cell(o.get("species"))}* | '
                 f'{cell(o.get("country"))} | {cell(trl)} | {o["links"]} |')
    L.append('')

    def facet(title, key_fn):
        groups = defaultdict(list)
        for o in opps:
            for k in key_fn(o):
                if k:
                    groups[k].append(o)
        L.extend([f'### {title}', ''])
        for k in sorted(groups, key=lambda x: (str(x).lower())):
            items = ', '.join(f'[{o.get("id")}]({o["main"]})' for o in sorted(groups[k], key=lambda o: int(o.get('id'))))
            L.append(f'- **{k}** ({len(groups[k])}): {items}')
        L.append('')

    L += ['## Índices del corpus', '']
    facet('Por clase de biomasa', lambda o: [BIOMASS_CLASS.get(o.get('biomass_class'), o.get('biomass_class'))])
    facet('Por tipo de fuente', lambda o: [o.get('source_type')])
    facet('Por país', lambda o: [o.get('country')])
    facet('Por nivel de madurez tecnológica (TRL)', lambda o: [(o.get('trl_eu') or '').strip()])
    facet('Por Objetivo de Desarrollo Sostenible', lambda o: [s.rstrip('.').strip() for s in o.get('sdgs') or []])

    # Oportunidades con edición experta: no se publicaron en el portal, van aparte
    edited = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'opportunities', 'expert-edited', 'es', '*.md'))):
        fm = read(f)
        slug = os.path.basename(f)
        fm['links'] = ' · '.join(f'[{lang}](opportunities/expert-edited/{lang}/{slug})' for lang in ('es', 'en', 'pt')
                                 if os.path.exists(os.path.join(ROOT, 'opportunities', 'expert-edited', lang, slug)))
        fm['main'] = f'opportunities/expert-edited/es/{slug}'
        edited.append(fm)
    if edited:
        L += [f'## Oportunidades con edición experta, no publicadas en el portal ({len(edited)})', '',
              'Contribuciones que la curación experta devolvió con cambios pedidos y que no se reenviaron antes del '
              'cierre del portal. Se conservan con las correcciones de esa revisión y **no cuentan entre las '
              'publicadas**: ver [`opportunities/README.md`](opportunities/README.md).', '',
              '| # | Oportunidad | Especie | País | TRL | Revisión experta | Idiomas |', '|---:|---|---|---|---|---|---|']
        for o in edited:
            trl = (o.get('trl_eu') or '').split(':')[0]
            L.append(f'| {o.get("id")} | [{cell(o.get("title"))}]({o["main"]}) | *{cell(o.get("species"))}* | '
                     f'{cell(o.get("country"))} | {cell(trl)} | {cell(o.get("reviewed_at"))} | {o["links"]} |')
        L.append('')

    # Documentos
    L += ['## Documentos de las Fases 1 y 2', '',
          'Conversiones a Markdown; el original, cuando se publica, está en `raw/` '
          '(ver [`raw/MANIFEST.csv`](raw/MANIFEST.csv)).', '']
    for phase, label in (('phase-1', 'Fase 1 (2022–2023)'), ('phase-2', 'Fase 2 (2024–2026)')):
        L += [f'### {label}', '', '| Documento | Formato original | Original publicado |', '|---|---|---|']
        for f in sorted(glob.glob(os.path.join(ROOT, 'md', phase, '*.md'))):
            if os.path.basename(f) == 'README.md':
                continue
            fm = read(f)
            orig = fm.get('original', '')
            orig_cell = f'[sí]({orig})' if orig.startswith('raw/') and os.path.exists(os.path.join(ROOT, orig)) else 'no'
            L.append(f'| [{cell(fm.get("title"))}]({os.path.relpath(f, ROOT)}) | {cell(fm.get("type"))} | {orig_cell} |')
        L.append('')

    L += code_section()

    L += ['## Guías del repositorio', '', '| Página | Contenido |', '|---|---|']
    L += [f'| [`{p}`]({p}) | {d} |' for p, d in GUIDES if os.path.exists(os.path.join(ROOT, p))]
    L.append('')

    with open(os.path.join(ROOT, 'index.md'), 'w', encoding='utf-8') as fh:
        fh.write('\n'.join(L))
    n_md = len([f for f in glob.glob(os.path.join(ROOT, 'md', 'phase-*', '*.md')) if not f.endswith('README.md')])
    print(f'✓ index.md: {n_wiki} páginas de wiki, {len(opps)} oportunidades'
          + (f' (+{len(edited)} con edición experta)' if edited else '') + f', {n_md} documentos')


if __name__ == '__main__':
    main()
