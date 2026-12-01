#!/usr/bin/env python3
"""Verifica y completa las evidencias documentales del corpus.

Para cada URL de evidencia de la instantánea más reciente de raw/portal-export/
(y de raw/expert-edited/, si existe):
  - estado HTTP del enlace (403/429: la editorial bloquea scripts, no está roto);
  - DOI: el que lleva la URL o la descripción, o el que CrossRef asocia al
    identificador interno de ScienceDirect (PII); con el DOI, título y año registrados;
  - copia más cercana en el Internet Archive (Wayback Machine), si existe.

Escribe opportunities/evidence.json, que build.py usa para añadir a cada evidencia
su DOI y su copia archivada. Solo lee servicios públicos; no envía nada.
Con --save pide además al Internet Archive que archive las URL sin copia
(Save Page Now): eso SÍ envía las URL a un servicio externo.

INCREMENTAL: reutiliza lo ya comprobado en evidence.json y solo consulta las URL nuevas;
las de evidencias que ya no están en la instantánea se descartan. --refrescar vuelve a
comprobarlas todas (los estados HTTP y las copias archivadas cambian con el tiempo).

Uso: python3 opportunities/evidence.py [--refrescar] [--save]
Solo biblioteca estándar.
"""
import concurrent.futures as cf
import datetime as dt
import glob
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
SALIDA = os.path.join(REPO, 'opportunities', 'evidence.json')
DOI = re.compile(r'10\.\d{4,9}/[^\s"<>#]+', re.I)
PII = re.compile(r'/pii/(S[0-9X]{16})', re.I)
UA_NAV = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126 Safari/537.36'
UA_API = 'transformar-bio-archive/1.0 (+https://github.com/EL-BID)'


def limpiar(u):
    p = urllib.parse.urlsplit(u.strip())
    q = [(k, v) for k, v in urllib.parse.parse_qsl(p.query, keep_blank_values=True) if k != 'casa_token']
    return urllib.parse.urlunsplit((p.scheme, p.netloc, p.path, urllib.parse.urlencode(q), p.fragment))


def pedir(url, ua=UA_API, timeout=25):
    with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': ua}), timeout=timeout) as r:
        return r.status, r.read()


def estado(url):
    try:
        return pedir(url, UA_NAV, 20)[0]
    except urllib.error.HTTPError as e:
        return e.code
    except Exception as e:
        return type(e).__name__


def crossref(ruta):
    try:
        return json.loads(pedir('https://api.crossref.org/' + ruta)[1])['message']
    except Exception:
        return None


def doi_de(url, descripcion):
    m = DOI.search(urllib.parse.unquote(url)) or DOI.search(descripcion or '')
    if m:
        return m.group(0).rstrip('.,;)').split('?')[0]
    m = PII.search(url)
    if m:  # ScienceDirect: CrossRef guarda el PII como identificador alternativo
        msg = crossref('works?filter=alternative-id:' + m.group(1) + '&rows=1')
        items = (msg or {}).get('items') or []
        return items[0]['DOI'] if items else None
    return None


def wayback(url):
    try:
        q = 'https://archive.org/wayback/available?url=' + urllib.parse.quote(url, safe='')
        snap = json.loads(pedir(q, timeout=40)[1]).get('archived_snapshots', {}).get('closest') or {}
        return snap.get('url'), snap.get('timestamp')
    except Exception:
        return None, None


def guardar_en_archivo(url):
    try:
        pedir('https://web.archive.org/save/' + url, UA_API, 120)
        return True
    except Exception:
        return False


def revisar(item):
    url, desc = item
    doi = doi_de(url, desc)
    meta = crossref('works/' + urllib.parse.quote(doi)) if doi else None
    wb, ts = wayback(url)
    return url, {
        'status': estado(url), 'doi': doi,
        'doi_title': ((meta or {}).get('title') or [None])[0],
        'doi_year': ((meta or {}).get('issued', {}).get('date-parts') or [[None]])[0][0],
        'wayback': wb, 'wayback_timestamp': ts,
    }


def main():
    snaps = sorted(glob.glob(os.path.join(REPO, 'raw', 'portal-export', '2???-??-??')))
    datos = json.load(open(os.path.join(snaps[-1], 'published-transformations.json'), encoding='utf-8'))
    # …y las de las oportunidades con edición experta (no publicadas en el portal), si las hay
    editadas = sorted(glob.glob(os.path.join(REPO, 'raw', 'expert-edited', '2???-??-??')))
    if editadas:
        datos += json.load(open(os.path.join(editadas[-1], 'expert-edited-transformations.json'), encoding='utf-8'))
    urls, publicadas = {}, set()
    for x in datos:
        if x['provenance']['translation'] != 'original':
            continue
        for e in x['portal']['transformation_process'].get('evidences') or []:
            if e.get('evidence_url'):
                urls.setdefault(limpiar(e['evidence_url']), e.get('url_description'))
                if x['provenance'].get('status') != 'expert-edited':
                    publicadas.add(limpiar(e['evidence_url']))
    previo = {}
    if os.path.exists(SALIDA) and '--refrescar' not in sys.argv:
        anterior = json.load(open(SALIDA, encoding='utf-8'))
        previo = {u: r for u, r in anterior.get('evidences', {}).items() if u in urls}
    nuevas = {u: d for u, d in urls.items() if u not in previo}
    with cf.ThreadPoolExecutor(4) as ex:
        res = {**previo, **dict(ex.map(revisar, nuevas.items()))}
    print(f'  {len(nuevas)} evidencias consultadas, {len(previo)} reutilizadas, '
          f'{len(anterior.get("evidences", {})) - len(previo) if previo or nuevas else 0} descartadas'
          if os.path.exists(SALIDA) and '--refrescar' not in sys.argv else f'  {len(nuevas)} evidencias consultadas')
    if '--save' in sys.argv:
        for u, r in res.items():
            if not r['wayback'] and r['status'] not in (404, 410):
                r['save_requested'] = guardar_en_archivo(u)
                time.sleep(6)  # límite de Save Page Now
    for u, r in res.items():  # las que solo cita una oportunidad con edición experta (no publicada)
        r.pop('expert_edited_only', None)
        if u not in publicadas:
            r['expert_edited_only'] = True
    fecha = dt.date.today().isoformat() if nuevas or '--refrescar' in sys.argv or not previo else anterior.get('checked_at')
    out = {'checked_at': fecha, 'snapshot': os.path.basename(snaps[-1]),
           'evidences': dict(sorted(res.items()))}
    with open(SALIDA, 'w', encoding='utf-8') as fh:
        json.dump(out, fh, ensure_ascii=False, indent=1)
    n = len(res)
    print(f'✓ {n} evidencias · con DOI {sum(1 for r in res.values() if r["doi"])} · '
          f'con copia archivada {sum(1 for r in res.values() if r["wayback"])} · '
          f'bloqueadas por la editorial {sum(1 for r in res.values() if r["status"] in (401, 403, 429))} · '
          f'rotas {sum(1 for r in res.values() if r["status"] in (404, 410))} · '
          f'sin respuesta {sum(1 for r in res.values() if isinstance(r["status"], str))}')
    print(f'  {os.path.relpath(SALIDA, REPO)}')


if __name__ == '__main__':
    main()
