"""Convierte una instantánea JSON del portal en páginas Markdown de oportunidad.

Entrada:  raw/portal-export/<fecha>/published-transformations.json
Salida:   opportunities/{en,es,pt}/<slug>.md
          opportunities/index.csv

Además, si existe raw/expert-edited/<fecha>/expert-edited-transformations.json
(contribuciones que no llegaron a publicarse en el portal, con las correcciones de la
última revisión experta), genera aparte, sin mezclarlas con las publicadas:
          opportunities/expert-edited/{en,es,pt}/<slug>.md
          opportunities/expert-edited/index.csv
Una oportunidad que ya figure en la instantánea del portal nunca se genera ahí.

Las páginas son GENERADAS: se regeneran enteras en cada corrida y no se editan a
mano. El conocimiento que se redacte sobre ellas va en wiki/ (patrón LLM Wiki).

Uso: python3 opportunities/build.py [carpeta-de-instantánea]
     (sin argumento, usa la instantánea más reciente)

Solo biblioteca estándar. Rutas relativas a la raíz del repositorio.
"""
import csv
from decimal import Decimal
import json
import os
import re
import shutil
import sys
import unicodedata
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
EXPORTS = os.path.join(REPO, 'raw', 'portal-export')
OUT = os.path.join(REPO, 'opportunities')
EDITED = os.path.join(REPO, 'raw', 'expert-edited')
OUT_EDITED = os.path.join(OUT, 'expert-edited')
IDIOMAS = ('en', 'es', 'pt')
GENERADOR = 'opportunities/build.py'
# Imagen genérica del portal (la de las oportunidades sin imagen propia). En el cierre se
# eligió para cada una de esas una imagen de la biblioteca del propio portal, relacionada
# con su biomasa o su producto: opportunities/pictures.csv (id, imagen, motivo).
IMAGEN_GENERICA = '1.jpg'
IMAGENES_PORTAL = os.path.join(REPO, 'code', 'portal', 'webapp', 'public', 'static', 'img', 'transformations')
ELEGIDAS_CSV = os.path.join(OUT, 'pictures.csv')
ELEGIDAS = {}
if os.path.exists(ELEGIDAS_CSV):
    with open(ELEGIDAS_CSV, encoding='utf-8') as _fh:
        ELEGIDAS = {int(r['id']): r['picture'] for r in csv.DictReader(_fh)}

L = {
    'en': {
        'basic_information': 'Biomass', 'transformation_process': 'Transformation process',
        'scalability': 'Scalability', 'sustainability': 'Sustainability', 'market': 'Market',
        'regulations': 'Regulations', 'evidences': 'Documentary evidence',
        'other_languages': 'Other languages', 'provenance': 'Provenance',
        'img_chosen': '*Illustrative image, chosen at closure from the portal’s image library: the portal showed its generic image.*',
        'auto': '> **Machine translation.** This page was translated automatically by the portal from the {orig} original and was not reviewed by specialists.',
        'yes': 'Yes', 'no': 'No', 'idk': 'Unknown', 'true': 'Yes', 'false': 'No',
        'original_lang': 'Original language', 'translation': 'Translation', 'contribution': 'Contribution',
        'curated_at': 'Published after expert curation on', 'curation_rounds': 'Curation rounds',
        'origin': {'original': 'original text', 'automatic': 'automatic, not reviewed'},
        'contrib': {'human': 'human contributor', 'ai': 'generative AI pipeline (Phase 2)'},
        'source': 'Source: transformar.bio portal, export of {date}.',
        'range': 'Production range', 'availability': 'Months available', 'all_year': 'all year',
        'prod_value': 'Estimated production value', 'econ_value': 'Estimated economic value',
    },
    'es': {
        'basic_information': 'Biomasa', 'transformation_process': 'Proceso de transformación',
        'scalability': 'Escalabilidad', 'sustainability': 'Sostenibilidad', 'market': 'Mercado',
        'regulations': 'Regulaciones', 'evidences': 'Evidencia documental',
        'other_languages': 'Otros idiomas', 'provenance': 'Procedencia',
        'img_chosen': '*Imagen ilustrativa, elegida en el cierre entre las imágenes del portal: el portal mostraba su imagen genérica.*',
        'auto': '> **Traducción automática.** El portal tradujo esta página automáticamente desde el original en {orig}, sin revisión de especialistas.',
        'yes': 'Sí', 'no': 'No', 'idk': 'No se sabe', 'true': 'Sí', 'false': 'No',
        'original_lang': 'Idioma original', 'translation': 'Traducción', 'contribution': 'Contribución',
        'curated_at': 'Publicada tras curación experta el', 'curation_rounds': 'Rondas de curación',
        'origin': {'original': 'texto original', 'automatic': 'automática, sin revisar'},
        'contrib': {'human': 'contribuidor humano', 'ai': 'pipeline de IA generativa (Fase 2)'},
        'source': 'Fuente: portal transformar.bio, exportación del {date}.',
        'range': 'Rango de producción', 'availability': 'Meses de disponibilidad', 'all_year': 'todo el año',
        'prod_value': 'Valor estimado de producción', 'econ_value': 'Valor económico estimado',
    },
    'pt': {
        'basic_information': 'Biomassa', 'transformation_process': 'Processo de transformação',
        'scalability': 'Escalabilidade', 'sustainability': 'Sustentabilidade', 'market': 'Mercado',
        'regulations': 'Regulamentações', 'evidences': 'Evidência documental',
        'other_languages': 'Outros idiomas', 'provenance': 'Procedência',
        'img_chosen': '*Imagem ilustrativa, escolhida no encerramento entre as imagens do portal: o portal mostrava a sua imagem genérica.*',
        'auto': '> **Tradução automática.** O portal traduziu esta página automaticamente a partir do original em {orig}, sem revisão de especialistas.',
        'yes': 'Sim', 'no': 'Não', 'idk': 'Desconhecido', 'true': 'Sim', 'false': 'Não',
        'original_lang': 'Idioma original', 'translation': 'Tradução', 'contribution': 'Contribuição',
        'curated_at': 'Publicada após curadoria especializada em', 'curation_rounds': 'Rodadas de curadoria',
        'origin': {'original': 'texto original', 'automatic': 'automática, não revisada'},
        'contrib': {'human': 'contribuidor humano', 'ai': 'pipeline de IA generativa (Fase 2)'},
        'source': 'Fonte: portal transformar.bio, exportação de {date}.',
        'range': 'Faixa de produção', 'availability': 'Meses de disponibilidade', 'all_year': 'o ano todo',
        'prod_value': 'Valor estimado de produção', 'econ_value': 'Valor econômico estimado',
    },
}
MESES = {'en': 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split(),
         'es': 'ene feb mar abr may jun jul ago sep oct nov dic'.split(),
         'pt': 'jan fev mar abr mai jun jul ago set out nov dez'.split()}
NOMBRE_IDIOMA = {'en': {'en': 'English', 'es': 'Spanish', 'pt': 'Portuguese'},
                 'es': {'en': 'inglés', 'es': 'español', 'pt': 'portugués'},
                 'pt': {'en': 'inglês', 'es': 'espanhol', 'pt': 'português'}}

# Etiquetas de campo, por sección. El orden es el de la página.
CAMPOS = {
    'basic_information': [
        ('producing_species_name', {'en': 'Producing species', 'es': 'Especie productora', 'pt': 'Espécie produtora'}),
        ('common_names', {'en': 'Common names', 'es': 'Nombres comunes', 'pt': 'Nomes comuns'}),
        ('organic_material_name', {'en': 'Organic material', 'es': 'Material orgánico', 'pt': 'Material orgânico'}),
        ('brief_biomass_description', {'en': 'Description', 'es': 'Descripción', 'pt': 'Descrição'}),
        ('biomass_class', {'en': 'Biomass class', 'es': 'Clase de biomasa', 'pt': 'Classe de biomassa'}),
        ('source_type', {'en': 'Source type', 'es': 'Tipo de fuente', 'pt': 'Tipo de fonte'}),
        ('source_class', {'en': 'Source class', 'es': 'Clase de fuente', 'pt': 'Classe de fonte'}),
        ('source_sub_class', {'en': 'Source subclass', 'es': 'Subclase de fuente', 'pt': 'Subclasse de fonte'}),
        ('location', {'en': 'Location', 'es': 'Ubicación', 'pt': 'Localização'}),
        ('trl_eu', {'en': 'Technology readiness (TRL-EU)', 'es': 'Madurez tecnológica (TRL-EU)', 'pt': 'Maturidade tecnológica (TRL-EU)'}),
        ('current_uses_or_transformations', {'en': 'Current uses', 'es': 'Usos actuales', 'pt': 'Usos atuais'}),
        ('current_negative_impact', {'en': 'Current negative impact', 'es': 'Impacto negativo actual', 'pt': 'Impacto negativo atual'}),
    ],
    'transformation_process': [
        ('brief_description', {'en': 'Description', 'es': 'Descripción', 'pt': 'Descrição'}),
        ('developed_technologies', {'en': 'Technologies', 'es': 'Tecnologías', 'pt': 'Tecnologias'}),
        ('products_or_services', {'en': 'Products or services', 'es': 'Productos o servicios', 'pt': 'Produtos ou serviços'}),
        ('industrial_applications', {'en': 'Industrial applications', 'es': 'Aplicaciones industriales', 'pt': 'Aplicações industriais'}),
        ('associated_pollutants', {'en': 'Associated pollutants', 'es': 'Contaminantes asociados', 'pt': 'Poluentes associados'}),
        ('patents_associated', {'en': 'Associated patents', 'es': 'Patentes asociadas', 'pt': 'Patentes associadas'}),
        ('licenses_emitted', {'en': 'Licenses issued', 'es': 'Licencias emitidas', 'pt': 'Licenças emitidas'}),
        ('free_access', {'en': 'Free access', 'es': 'Acceso libre', 'pt': 'Acesso livre'}),
    ],
    'scalability': [
        ('technical_scalability', {'en': 'Technical scalability', 'es': 'Escalabilidad técnica', 'pt': 'Escalabilidade técnica'}),
        ('technical_scalability_challenges', {'en': 'Technical challenges', 'es': 'Retos técnicos', 'pt': 'Desafios técnicos'}),
        ('economical_scalability', {'en': 'Economic scalability', 'es': 'Escalabilidad económica', 'pt': 'Escalabilidade econômica'}),
        ('economical_scalability_challenges', {'en': 'Economic challenges', 'es': 'Retos económicos', 'pt': 'Desafios econômicos'}),
        ('logistical_scalability', {'en': 'Logistical scalability', 'es': 'Escalabilidad logística', 'pt': 'Escalabilidade logística'}),
        ('logistical_scalability_challenges', {'en': 'Logistical challenges', 'es': 'Retos logísticos', 'pt': 'Desafios logísticos'}),
        ('required_equipment', {'en': 'Required equipment', 'es': 'Equipos requeridos', 'pt': 'Equipamentos necessários'}),
        ('required_supplies', {'en': 'Required supplies', 'es': 'Insumos requeridos', 'pt': 'Insumos necessários'}),
        ('required_skills', {'en': 'Required skills', 'es': 'Habilidades requeridas', 'pt': 'Habilidades necessárias'}),
        ('_range', None),
        ('annual_availability', None),
        ('climate', {'en': 'Climate', 'es': 'Clima', 'pt': 'Clima'}),
        ('geographical_location', {'en': 'Geographical location', 'es': 'Ubicación geográfica', 'pt': 'Localização geográfica'}),
    ],
    'sustainability': [
        ('sustainable_development_goals', {'en': 'Sustainable Development Goals', 'es': 'Objetivos de Desarrollo Sostenible', 'pt': 'Objetivos de Desenvolvimento Sustentável'}),
        ('contributes_species_preservation', {'en': 'Contribution to species preservation', 'es': 'Contribución a la preservación de especies', 'pt': 'Contribuição para a preservação de espécies'}),
        ('contributes_circular_economy', {'en': 'Contribution to the circular economy', 'es': 'Contribución a la economía circular', 'pt': 'Contribuição para a economia circular'}),
        ('closes_productive_cycle_gap', {'en': 'Closes a productive-cycle gap', 'es': 'Cierra una brecha del ciclo productivo', 'pt': 'Fecha uma lacuna do ciclo produtivo'}),
        ('replaces_materials_fossil_origin', {'en': 'Replaces fossil-origin materials', 'es': 'Reemplaza materiales de origen fósil', 'pt': 'Substitui materiais de origem fóssil'}),
        ('reduces_greenhouse_effect_gasses', {'en': 'Reduces greenhouse gases', 'es': 'Reduce gases de efecto invernadero', 'pt': 'Reduz gases de efeito estufa'}),
    ],
    'market': [
        ('market_analysis', {'en': 'Market analysis', 'es': 'Análisis de mercado', 'pt': 'Análise de mercado'}),
        ('structure_costs_analysis', {'en': 'Cost structure', 'es': 'Estructura de costos', 'pt': 'Estrutura de custos'}),
        ('_prod_value', None),
        ('_econ_value', None),
        ('referent_region_businesses', {'en': 'Reference businesses in the region', 'es': 'Empresas referentes en la región', 'pt': 'Empresas de referência na região'}),
        ('donors_financing_institutions', {'en': 'Donors and financing institutions', 'es': 'Donantes e instituciones de financiamiento', 'pt': 'Doadores e instituições de financiamento'}),
    ],
    'regulations': [
        ('regulations', {'en': 'Regulations', 'es': 'Regulaciones', 'pt': 'Regulamentações'}),
        ('permissions_access_resource', {'en': 'Permits to access the resource', 'es': 'Permisos de acceso al recurso', 'pt': 'Licenças de acesso ao recurso'}),
        ('indigenous_people_logistics', {'en': 'Indigenous peoples', 'es': 'Pueblos indígenas', 'pt': 'Povos indígenas'}),
        ('certifications', {'en': 'Certifications', 'es': 'Certificaciones', 'pt': 'Certificações'}),
        ('quality_risks_standards', {'en': 'Quality, risks and standards', 'es': 'Calidad, riesgos y normas', 'pt': 'Qualidade, riscos e normas'}),
        ('waste_management', {'en': 'Waste management', 'es': 'Gestión de residuos', 'pt': 'Gestão de resíduos'}),
    ],
}

# Oportunidades con edición experta: no se publicaron en el portal (ver raw/expert-edited/)
LE = {
    'en': {
        'banner': '> **Edited by an expert · not published in the portal.** The author submitted this opportunity to transformar.bio. The expert curation returned it with requested changes on {date}, and no revised version was received before the portal closed. An expert edited this page to apply the corrections indicated in that review.{validated} It was not published in the portal, and its author has not reviewed the edits.',
        'validated': ' The expert curator who made that review validated the edits on {date}.',
        'auto': '> **Machine translation.** This page was translated automatically from the {orig} original while preparing this archive (not by the portal) and was not reviewed by specialists.',
        'notes': 'Expert review: what remains open', 'added': 'added in the expert review',
        'status': 'Status', 'status_v': 'Edited by an expert; not published in the portal',
        'reviewed': 'Expert review', 'rounds': 'Curation rounds', 'edited': 'Fields edited to apply that review',
        'validated_row': 'Edits validated by the expert curation',
        'kinds': {'expert': 'expert review', 'editorial': 'editorial', 'privacy': 'privacy'},
        'source': 'Source: contribution submitted to the transformar.bio portal, with the expert edits of {date}.',
    },
    'es': {
        'banner': '> **Editada por un experto · no publicada en el portal.** Esta oportunidad se envió a transformar.bio. La curación experta la devolvió con cambios pedidos el {date} y no se recibió una versión corregida antes del cierre del portal. Un experto editó esta página para aplicar las correcciones indicadas en esa revisión.{validated} No se publicó en el portal y quien la contribuyó no ha revisado las ediciones.',
        'validated': ' La curación experta que hizo esa revisión validó las ediciones el {date}.',
        'auto': '> **Traducción automática.** Esta página se tradujo automáticamente desde el original en {orig} al preparar este archivo (no la tradujo el portal), sin revisión de especialistas.',
        'notes': 'Revisión experta: lo que queda pendiente', 'added': 'añadida en la revisión experta',
        'status': 'Estado', 'status_v': 'Editada por un experto; no publicada en el portal',
        'reviewed': 'Revisión experta', 'rounds': 'Rondas de curación', 'edited': 'Campos editados para aplicar esa revisión',
        'validated_row': 'Ediciones validadas por la curación experta',
        'kinds': {'expert': 'revisión experta', 'editorial': 'editorial', 'privacy': 'privacidad'},
        'source': 'Fuente: contribución enviada al portal transformar.bio, con las ediciones expertas del {date}.',
    },
    'pt': {
        'banner': '> **Editada por um especialista · não publicada no portal.** Esta oportunidade foi enviada ao transformar.bio. A curadoria especializada devolveu-a com pedidos de alteração em {date} e não se recebeu uma versão corrigida antes do encerramento do portal. Um especialista editou esta página para aplicar as correções indicadas nessa revisão.{validated} Não foi publicada no portal e quem a contribuiu não revisou as edições.',
        'validated': ' A curadoria especializada que fez essa revisão validou as edições em {date}.',
        'auto': '> **Tradução automática.** Esta página foi traduzida automaticamente a partir do original em {orig} durante a preparação deste arquivo (não pelo portal), sem revisão de especialistas.',
        'notes': 'Revisão especializada: o que fica pendente', 'added': 'acrescentada na revisão especializada',
        'status': 'Estado', 'status_v': 'Editada por um especialista; não publicada no portal',
        'reviewed': 'Revisão especializada', 'rounds': 'Rodadas de curadoria', 'edited': 'Campos editados para aplicar essa revisão',
        'validated_row': 'Edições validadas pela curadoria especializada',
        'kinds': {'expert': 'revisão especializada', 'editorial': 'editorial', 'privacy': 'privacidade'},
        'source': 'Fonte: contribuição enviada ao portal transformar.bio, com as edições especializadas de {date}.',
    },
}
# Campos del registro de ediciones que no tienen etiqueta propia en CAMPOS
ALIAS_CAMPO = {'evidences': 'evidences', 'min_value': 'range', 'max_value': 'range',
               'production_estimated_value': 'prod_value', 'economical_estimated_value': 'econ_value',
               'id_sustainable_development_goals': 'sustainable_development_goals'}


def etiqueta_campo(ruta, lang):
    """'scalability.min_value' → 'Scalability: Production range', con las etiquetas de la página."""
    sec, k = ruta.split('.', 1)
    k = ALIAS_CAMPO.get(k, k)
    etq = next((e[lang] for c, e in CAMPOS.get(sec, []) if c == k and e), None) or L[lang].get(k) or k
    return f"{L[lang][sec]}: {etq}"


def slugify(s, n=40):
    s = unicodedata.normalize('NFKD', s or '')
    s = ''.join(c for c in s if not unicodedata.combining(c)).lower()
    s = re.sub(r'[^a-z0-9]+', '-', s).strip('-')
    if len(s) <= n:
        return s
    corte = s[:n + 1].rfind('-')  # corta en límite de palabra
    return s[:corte if corte > 0 else n].rstrip('-')


def vacio(v):
    return v is None or v == '' or v == [] or v == {} or (isinstance(v, dict) and all(vacio(x) for x in v.values()))


# DOI y copia archivada de cada evidencia, si se ejecutó opportunities/evidence.py
EVID_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'evidence.json')
EVID = json.load(open(EVID_PATH, encoding='utf-8'))['evidences'] if os.path.exists(EVID_PATH) else {}
L_EXTRA = {'en': 'archived copy', 'es': 'copia archivada', 'pt': 'cópia arquivada'}


def extras_evidencia(url, lang):
    """' · DOI … · copia archivada' para una evidencia, a partir de evidence.json."""
    info = EVID.get(limpiar_url(url)) if url else None
    if not info:
        return ''
    out = ''
    if info.get('doi') and info['doi'].lower() not in url.lower():
        out += f" · DOI [{info['doi']}](https://doi.org/{info['doi']})"
    if info.get('wayback'):
        out += f" · [{L_EXTRA[lang]}]({info['wayback']})"
    return out


def limpiar_url(u):
    """Quita tokens de sesión institucional (casa_token) sin cambiar el destino."""
    p = urlsplit(u)
    q = [(k, v) for k, v in parse_qsl(p.query, keep_blank_values=True) if k != 'casa_token']
    return urlunsplit((p.scheme, p.netloc, p.path, urlencode(q), p.fragment))


def valor(v, lang):
    if isinstance(v, bool):
        return L[lang]['true' if v else 'false']
    if isinstance(v, list):
        return ', '.join(str(x).strip() for x in v if not vacio(x))
    if isinstance(v, dict):
        if 'name' in v:
            return f"{v['name']} ({v['short_name']})" if v.get('short_name') else v['name']
        return json.dumps(v, ensure_ascii=False)
    s = str(v).strip()
    return L[lang].get(s.lower(), s) if s.lower() in ('yes', 'no', 'idk') else s


def meses(v, lang):
    """annual_availability es un campo de 12 bits, enero el más significativo
    (utils/bitfield.js del frontend): 4095 = todo el año, 1920 = feb–may."""
    v = int(v)
    if v == 4095:
        return L[lang]['all_year']
    return ', '.join(m for i, m in enumerate(MESES[lang]) if v >> (11 - i) & 1)


def numero(v):
    """A number as the portal showed it: never in exponent notation (3400000, not 3.4e+06)."""
    if isinstance(v, bool) or not isinstance(v, (int, float)):
        return str(v)
    if isinstance(v, float) and v.is_integer():
        v = int(v)
    if isinstance(v, int):
        return str(v)
    s = format(Decimal(repr(v)), 'f')
    return s.rstrip('0').rstrip('.') if '.' in s else s


def yaml_val(v):
    # JSON es un subconjunto de YAML: cadenas entre comillas y listas en flujo
    return json.dumps(v, ensure_ascii=False)


def titulo(b, tp):
    prods = [p for p in (tp.get('products_or_services') or []) if p][:2]
    base = (b.get('organic_material_name') or b.get('producing_species_name') or '').strip()
    return f"{base} → {', '.join(p.strip() for p in prods)}" if prods else base


def slug_de(registros_en):
    b = registros_en['portal']['basic_information']
    tp = registros_en['portal']['transformation_process']
    prod = (tp.get('products_or_services') or [''])[0]
    return f"{registros_en['id_transformation']:03d}-{slugify(b.get('organic_material_name'), 30)}-{slugify(prod, 25)}".rstrip('-')


def pagina(x, slug, fecha, img_rel, elegida=False):
    lang, p, pv = x['language'], x['portal'], x['provenance']
    t = L[lang]
    ee = pv.get('status') == 'expert-edited'  # no publicada en el portal: ver raw/expert-edited/
    te = LE[lang]
    b, tp = p['basic_information'], p['transformation_process']
    fm = {
        'id': x['id_transformation'],
        'slug': slug,
        'title': titulo(b, tp),
        'language': lang,
        'status': 'expert-edited' if ee else None,
        'portal_status': pv.get('portal_status') if ee else None,
        'original_language': pv['original_language'],
        'translation': pv['translation'],
        'contribution': pv['contribution'],
        'contributor_role': pv['contributor_role'],
        'species': b.get('producing_species_name'),
        'common_names': b.get('common_names') or [],
        'organic_material': b.get('organic_material_name'),
        'biomass_class': b.get('biomass_class'),
        'source_type': b.get('source_type'),
        'source_class': b.get('source_class'),
        'source_sub_class': b.get('source_sub_class'),
        'country': (b.get('location') or {}).get('name'),
        'country_code': (b.get('location') or {}).get('short_name'),
        'trl_eu': b.get('trl_eu'),
        'products_or_services': tp.get('products_or_services') or [],
        'developed_technologies': tp.get('developed_technologies') or [],
        'industrial_applications': tp.get('industrial_applications') or [],
        'sdgs': (p.get('sustainability') or {}).get('sustainable_development_goals') or [],
        'created_at': (p.get('created_at') or '')[:10],
        'curated_at': (pv.get('curated_at') or '')[:10],
        'reviewed_at': pv.get('reviewed_at') if ee else None,
        'validated_at': pv.get('validated_at') if ee else None,
        'image': img_rel,
        'image_chosen': True if elegida else None,
        'source': f'transformar.bio contribution with expert edits {fecha}' if ee else f'transformar.bio portal export {fecha}',
        'generated_by': GENERADOR,
    }
    out = ['---'] + [f'{k}: {yaml_val(v)}' for k, v in fm.items() if not vacio(v)] + ['---', '']
    out += [f"# {fm['title']}", '']
    if ee:
        val = te['validated'].format(date=pv['validated_at']) if pv.get('validated_at') else ''
        out += [te['banner'].format(date=pv['reviewed_at'], validated=val), '']
    if pv['translation'] == 'automatic':
        out += [(te if ee else t)['auto'].format(orig=NOMBRE_IDIOMA[lang][pv['original_language']]), '']
    sp = b.get('producing_species_name')
    if sp:
        out += [f"*{sp.strip()}* · {valor(b.get('location'), lang) if b.get('location') else ''}".rstrip(' ·'), '']
    if img_rel:
        out += [f'![]({img_rel})', '']
        if elegida:
            out += [t['img_chosen'], '']
    if tp.get('brief_description'):
        out += [tp['brief_description'].strip(), '']

    for sec, campos in CAMPOS.items():
        d = p.get(sec) or {}
        filas = []
        for k, etq in campos:
            if k == '_range' and not (vacio(d.get('min_value')) and vacio(d.get('max_value'))):
                filas.append((t['range'], f"{numero(d.get('min_value'))} {d.get('min_unit') or ''} – {numero(d.get('max_value'))} {d.get('max_unit') or ''}".strip()))
            elif k == 'annual_availability' and not vacio(d.get(k)):
                filas.append((t['availability'], meses(d[k], lang)))
            elif k in ('_prod_value', '_econ_value'):
                base = 'production' if k == '_prod_value' else 'economical'
                v = d.get(f'{base}_estimated_value')
                if not vacio(v):
                    cur = (d.get(f'{base}_estimated_currency') or {}).get('unit') or ''
                    filas.append((t[k[1:]], (f"{numero(v)} {cur} / {d[f'{base}_estimated_unit']}" if d.get(f'{base}_estimated_unit') else f"{numero(v)} {cur}").strip()))
            elif etq and not vacio(d.get(k)):
                if sec == 'transformation_process' and k == 'brief_description':
                    continue  # ya va como entradilla
                filas.append((etq[lang], valor(d[k], lang).replace('\n', ' ').replace('|', '\\|')))
        if filas:
            out += [f"## {t[sec]}", '', '| | |', '|---|---|'] + [f'| {a} | {b_} |' for a, b_ in filas] + ['']

    ev = [e for e in (tp.get('evidences') or []) if e and (e.get('evidence_url') or e.get('url_description'))]
    if ev:
        out += [f"## {t['evidences']}", '']
        for e in ev:
            desc = (e.get('url_description') or e.get('evidence_url')).strip()
            anio = f" ({e['publishing_year']})" if e.get('publishing_year') else ''
            url = e.get('evidence_url')
            nueva = f" — *{te['added']}*" if e.get('added_by') == 'expert-review' else ''
            out.append((f'- [{desc}]({limpiar_url(url)}){anio}{extras_evidencia(url, lang)}' if url else f'- {desc}{anio}') + nueva)
        out.append('')

    if ee and pv.get('review_notes'):
        out += [f"## {te['notes']}", '']
        out += [f'- **{t[sec]}.** {nota}' for sec, nota in pv['review_notes'].items() if sec in CAMPOS and nota]
        out.append('')

    otros = [o for o in IDIOMAS if o != lang]
    out += [f"## {t['other_languages']}", ''] + [f'- [{NOMBRE_IDIOMA[lang][o]}](../{o}/{slug}.md)' for o in otros] + ['']
    out += [f"## {t['provenance']}", '', '| | |', '|---|---|']
    if ee:
        out.append(f"| {te['status']} | {te['status_v']} |")
    out += [f"| {t['original_lang']} | {NOMBRE_IDIOMA[lang][pv['original_language']]} |",
            f"| {t['translation']} | {t['origin'][pv['translation']]} |",
            f"| {t['contribution']} | {t['contrib'][pv['contribution']]} |"]
    if fm['curated_at']:
        out.append(f"| {t['curated_at']} | {fm['curated_at']} |")
    if ee:
        out += [f"| {te['reviewed']} | {pv['reviewed_at']} |", f"| {te['rounds']} | {pv.get('curation_rounds')} |"]
        if pv.get('validated_at'):
            out.append(f"| {te['validated_row']} | {pv['validated_at']} |")
        campos = [f"{etiqueta_campo(c['field'], lang)} ({te['kinds'][c['kind']]})" for c in pv.get('edited_fields') or []]
        if campos:
            out.append(f"| {te['edited']} | {'; '.join(dict.fromkeys(campos))} |")
    out += ['', (te if ee else t)['source'].format(date=fecha), '']
    return '\n'.join(out)


def agrupar(xs):
    """Registros por oportunidad e idioma, con los nombres propios de la versión original."""
    por_id = {}
    for x in xs:
        por_id.setdefault(x['id_transformation'], {})[x['language']] = x
    # El nombre científico no se traduce: la traducción automática del portal alteró
    # algunos («Moringa oleifera Lam.» → «lámpara de moringa»), así que todas las
    # versiones llevan el de la original. La instantánea en raw/ no se modifica.
    for versiones in por_id.values():
        orig = next((x for x in versiones.values() if x['provenance']['translation'] == 'original'), None)
        if orig:
            ob = orig['portal']['basic_information']
            sp = ob.get('producing_species_name')
            # …y el material orgánico, cuando es solo el nombre científico
            om = (ob.get('organic_material_name') or '').strip().lower()
            igual = bool(om) and om in (sp or '').lower()
            # Nombres propios de empresas e instituciones: tampoco se traducen
            # («Ecovative Design» → «Diseño ecovativo», «Releaf» → «Repetição»)
            om_market = orig['portal'].get('market') or {}
            for x in versiones.values():
                x['portal']['basic_information']['producing_species_name'] = sp
                for k in ('referent_region_businesses', 'donors_financing_institutions'):
                    if om_market.get(k) is not None and x['portal'].get('market') is not None:
                        x['portal']['market'][k] = om_market[k]
                if igual:
                    x['portal']['basic_information']['organic_material_name'] = ob.get('organic_material_name')
    return por_id


def generar(por_id, snap, fecha, out, extra=()):
    """Escribe out/{en,es,pt}/<slug>.md y out/index.csv. Las páginas son generadas:
    se rehacen enteras, y las que ya no están en la fuente desaparecen."""
    # El slug sale de la versión en inglés, para que sea el mismo en los tres idiomas
    slugs = {i: slug_de(v.get('en') or next(iter(v.values()))) for i, v in por_id.items()}
    for lang in IDIOMAS:
        d = os.path.join(out, lang)
        os.makedirs(d, exist_ok=True)
        for f in os.listdir(d):
            if f.endswith('.md'):
                os.remove(os.path.join(d, f))

    filas = []
    for i in sorted(por_id):
        for lang, x in sorted(por_id[i].items()):
            pic = (x['portal'].get('metadata') or {}).get('picture')
            img = os.path.join(snap, 'img', os.path.basename(pic)) if pic else None
            elegida = (not pic or os.path.basename(pic) == IMAGEN_GENERICA) and i in ELEGIDAS
            if elegida:
                img = os.path.join(IMAGENES_PORTAL, ELEGIDAS[i])
            img_rel = os.path.relpath(img, os.path.join(out, lang)) if img and os.path.exists(img) else None
            with open(os.path.join(out, lang, f'{slugs[i]}.md'), 'w', encoding='utf-8') as fh:
                fh.write(pagina(x, slugs[i], fecha, img_rel, elegida and bool(img_rel)))
        en = por_id[i].get('en')
        b, tp, pv = en['portal']['basic_information'], en['portal']['transformation_process'], en['provenance']
        fila = {
            'id': i, 'slug': slugs[i], 'title_en': titulo(b, tp),
            'species': b.get('producing_species_name'), 'organic_material': b.get('organic_material_name'),
            'biomass_class': b.get('biomass_class'), 'source_type': b.get('source_type'),
            'country_code': (b.get('location') or {}).get('short_name'), 'trl_eu': b.get('trl_eu'),
            'products_or_services': '; '.join(tp.get('products_or_services') or []),
            'sdgs': '; '.join((en['portal'].get('sustainability') or {}).get('sustainable_development_goals') or []),
            'original_language': pv['original_language'], 'contribution': pv['contribution'],
            'created_at': (en['portal'].get('created_at') or '')[:10], 'curated_at': (pv.get('curated_at') or '')[:10],
        }
        fila.update({k: pv.get(k) for k in extra})
        filas.append(fila)
    with open(os.path.join(out, 'index.csv'), 'w', newline='', encoding='utf-8') as fh:
        w = csv.DictWriter(fh, fieldnames=list(filas[0]), lineterminator='\n')
        w.writeheader()
        w.writerows(filas)


def ultima(carpeta):
    fechas = sorted(d for d in os.listdir(carpeta) if re.fullmatch(r'\d{4}-\d{2}-\d{2}', d)) if os.path.isdir(carpeta) else []
    return os.path.join(carpeta, fechas[-1]) if fechas else None


def main():
    snap = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else ultima(EXPORTS)
    if not snap:
        sys.exit(f'No hay instantáneas en {os.path.relpath(EXPORTS, REPO)}/')
    fecha = os.path.basename(snap)
    xs = json.load(open(os.path.join(snap, 'published-transformations.json'), encoding='utf-8'))
    por_id = agrupar(xs)
    generar(por_id, snap, fecha, OUT)
    print(f'✓ {len(por_id)} oportunidades × {len(IDIOMAS)} idiomas = {len(xs)} páginas desde la instantánea {fecha}')
    print(f'  {os.path.relpath(OUT, REPO)}/{{en,es,pt}}/  ·  index.csv')

    # Contribuciones con edición experta, no publicadas en el portal: carpeta aparte.
    # Si una ya se publicó (está en la instantánea), manda la versión publicada.
    edit = ultima(EDITED)
    ee = agrupar([x for x in json.load(open(os.path.join(edit, 'expert-edited-transformations.json'), encoding='utf-8'))
                  if x['id_transformation'] not in por_id]) if edit else {}
    if ee:
        generar(ee, edit, os.path.basename(edit), OUT_EDITED, extra=('status', 'portal_status', 'reviewed_at', 'validated_at'))
        print(f'✓ {len(ee)} oportunidades con edición experta (no publicadas en el portal) × {len(IDIOMAS)} idiomas, '
              f'desde raw/expert-edited/{os.path.basename(edit)}')
        print(f'  {os.path.relpath(OUT_EDITED, REPO)}/{{en,es,pt}}/  ·  index.csv')
    elif os.path.isdir(OUT_EDITED):
        shutil.rmtree(OUT_EDITED)  # ya no queda ninguna: todas se publicaron o se retiraron


if __name__ == '__main__':
    main()
