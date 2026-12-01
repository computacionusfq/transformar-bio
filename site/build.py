#!/usr/bin/env python3
"""Builds the static archive site of Transformar.bio (GitHub Pages).

Reads the latest snapshot in raw/portal-export/<date>/ and the slugs in
opportunities/index.csv, and writes a self-contained static site to
site/_site/: home, catalogue and one page per opportunity, in English,
Spanish and Portuguese, plus a 404 page that redirects the old portal URLs.

Standard library only. If Pillow is installed, opportunity images are resized
for the web; otherwise they are copied as they are.

    python3 site/build.py            # → site/_site/
    python3 -m http.server -d site/_site 8000
"""
import csv
from decimal import Decimal
import html
import json
import os
import re
import shutil
import unicodedata
from collections import Counter
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

from history import HISTORY, RG3439, RG4005
from methodology import METHOD, REFERENCES
from guides import GUIDES
import repo

# The address of the repository is never written down: it is resolved when the site is
# built (see site/repo.py), so the links follow the repository wherever it is hosted.
# BRANCH is the ref 'HEAD', which GitHub resolves to the default branch.
REPO_URL, REPO_FROM = repo.resolve()
BRANCH = repo.REF

SITE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(SITE)
OUT = os.path.join(SITE, '_site')
EXPORTS = os.path.join(ROOT, 'raw', 'portal-export')
EDITED = os.path.join(ROOT, 'raw', 'expert-edited')  # expert-edited, never published in the portal
LANGS = ('en', 'es', 'pt')
DEFAULT_PICTURE = '1.jpg'  # the portal's generic image for opportunities without their own
BLOG_ARCHIVE = ('https://web.archive.org/web/20231001154243/https://blogs.iadb.org/innovacion/es/'
                'biomasa-en-que-se-puede-transformar-y-quien-sabe-como/')

# --- Interface text ------------------------------------------------------------
T = {
    'en': {
        'lang_name': 'English', 'html_lang': 'en',
        'ee_tag': 'Edited by an expert · not published',
        'ee_banner': '<strong>Edited by an expert · not published in the portal.</strong> This opportunity was submitted to transformar.bio. The expert curation returned it with requested changes on {date}, and no revised version was received before the portal closed. An expert edited this page to apply the corrections indicated in that review.{validated} It was not published in the portal, and its author has not reviewed the edits.',
        'ee_validated': ' The expert curator who made that review validated the edits on {date}.', 'ee_validated_row': 'Edits validated by the expert curation',
        'ee_mt_banner': '<strong>Machine translation.</strong> This page was translated automatically from the {orig} original while preparing this archive (not by the portal) and was not reviewed by specialists. <a href="{href}">Read the original</a>.',
        'ee_notes': 'Expert review: what remains open', 'ee_added': 'added in the expert review',
        'ee_status': 'Status', 'ee_status_v': 'Edited by an expert; not published in the portal',
        'ee_reviewed': 'Expert review', 'ee_rounds': 'Curation rounds', 'ee_source_json': 'Edited data',
        'ee_catalog_note': '<strong>{n} opportunities were not published in the portal.</strong> The expert curation returned them with requested changes and no revised version arrived before the portal closed. An expert edited them with the corrections of that review, the expert curation validated the edits, and they carry the label “Edited by an expert · not published”.',
        'skip': 'Skip to content',
        'archive_bar': '<strong>Archive.</strong> The transformar.bio portal was active from 2022 to 2026. This site preserves its catalogue.',
        'nav_catalog': 'Catalogue', 'nav_about': 'About', 'nav_repo': 'Repository',
        'title_home': 'Transformar.bio — Archive of biomass transformation opportunities',
        'desc_home': 'Archive of Transformar.bio, the open catalogue of science-based opportunities to transform biomass into bio-based products in Latin America and the Caribbean (IDB · USFQ, 2022–2026).',
        'hero_eyebrow': 'Transformar.bio · 2022–2026',
        'hero_title': 'An open catalogue of opportunities to transform biomass',
        'hero_lead': 'Transformar.bio gathered science-based opportunities to turn renewable biological resources into bio-based products in Latin America and the Caribbean. The portal has closed; its curated catalogue, documentation and data are preserved here and in an open repository.',
        'cta_catalog': 'Explore the catalogue', 'cta_repo': 'Go to the repository',
        'stat_opps': 'curated opportunities', 'stat_split': '{p} published in the portal · {x} edited by an expert', 'stat_countries': 'countries', 'stat_sdgs': 'Sustainable Development Goals', 'stat_langs': 'languages',
        'latest_title': 'From the catalogue', 'latest_lead': 'Each opportunity describes a biomass, the process that transforms it and its scalability, sustainability, market and regulatory context, with documentary evidence.',
        'see_all': 'See all {n} opportunities',
        'about_eyebrow': 'About the project', 'about_title': 'What Transformar.bio was',
        'about_quote_cite': 'From the portal’s “About us” page', 'history_link': 'Read the full history',
        'about_closure': 'The portal was designed and sponsored by the Inter-American Development Bank and developed by Universidad San Francisco de Quito. In 2026, at the end of its third phase, the dynamic platform was retired. Its content was preserved: every opportunity curated by experts is available on this site in three languages, and the complete archive — documents from both phases, an anonymized copy of the database and the source code that survived — lives in an open repository in the IDB’s GitHub organization.',
        'phases': [
            ('2022 – 2023', 'Phase 1 · Building the portal', 'USFQ designed and built transformar.bio for the IDB and populated it with opportunities curated by subject-matter experts. The IDB presented it on its innovation blog in March 2023 (<a href="{blog}">archived copy</a>).'),
            ('2024 – 2026', 'Phase 2 · Generative AI', 'A pipeline based on large language models proposed new opportunities, which specialists evaluated with the same criteria used to curate the portal. The results were presented at the IDB–USFQ webinar of 18 March 2026.'),
            ('2026', 'Phase 3 · Closure and legacy', 'The pending contributions were curated, the platform was shut down and its catalogue, documentation, data and code were transferred to an open repository, with this site as its public face.'),
        ],
        'kept_title': 'What is preserved', 'kept_lead': 'Everything lives in plain, open formats that can be read without the original platform.',
        'kept': [
            ('Catalogue', 'Each opportunity as a Markdown page with structured metadata, in English, Spanish and Portuguese.', 'opportunities/'),
            ('Documentation', 'Reports and products of Phases 1 and 2, converted to Markdown, and a wiki on methodology and lessons learned.', 'wiki/'),
            ('Data', 'The portal database without personal data, with its schema and a data dictionary.', 'data/'),
            ('Code', 'The original code of the portal (web application, API and deployment) and the generative-AI pipeline of Phase 2.', 'code/'),
        ],
        'mt_note': '<strong>About translations.</strong> Opportunities were written and curated in their original language. The other versions were translated automatically by the portal and were never reviewed by specialists; each page says which is which.',
        'partners_title': 'An initiative of',
        'idb': 'Inter-American Development Bank', 'usfq': 'Universidad San Francisco de Quito',
        'catalog_title': 'Catalogue of opportunities', 'title_catalog': 'Catalogue of opportunities — Transformar.bio',
        'catalog_lead': 'Science-based opportunities to transform biomass into bio-based products, curated by experts. Filter by country, biomass source, technology readiness or Sustainable Development Goal.',
        'f_search': 'Search', 'f_search_ph': 'Species, material, product…', 'f_country': 'Country', 'f_source': 'Biomass source',
        'f_trl': 'Readiness', 'f_sdg': 'SDG', 'f_all': 'All',
        'count': '{n} of {total} opportunities', 'empty': 'No opportunity matches these filters.',
        'home': 'Home',
        'mt_banner': '<strong>Machine translation.</strong> This page was translated automatically by the portal from the {orig} original and was not reviewed by specialists. <a href="{href}">Read the original</a>.',
        'sections': {'basic_information': 'Biomass', 'transformation_process': 'Transformation process', 'scalability': 'Scalability',
                     'sustainability': 'Sustainability', 'market': 'Market', 'regulations': 'Regulations'},
        'evidence': 'Documentary evidence',
        'facts': 'At a glance', 'provenance': 'Provenance', 'read_in': 'Also available in',
        'original_language': 'Original language', 'translation': 'Text', 'contribution': 'Contribution', 'published': 'Published after curation', 'img_chosen': 'Image', 'img_chosen_v': 'Illustrative, chosen at closure from the portal’s image library (the portal showed its generic image)',
        'origin': {'original': 'Original', 'automatic': 'Machine translation'},
        'contrib': {'human': 'Human contributor', 'ai': 'Generative AI (Phase 2)'},
        'source_md': 'Markdown source on GitHub', 'source_json': 'Data snapshot',
        'months_label': 'Months available', 'all_year': 'All year',
        'months': 'J F M A M J J A S O N D'.split(), 'months_long': 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split(),
        'yes': 'Yes', 'no': 'No', 'idk': 'Unknown',
        'range': 'Production range', 'prod_value': 'Estimated production value', 'econ_value': 'Estimated economic value',
        'bc': {'N': 'Natural biomass', 'R': 'Residual biomass', 'P': 'Produced biomass'},
        'lang_names': {'en': 'English', 'es': 'Spanish', 'pt': 'Portuguese'},
        'foot_about': 'Archive of the transformar.bio portal (2022–2026), designed and sponsored by the Inter-American Development Bank and developed by Universidad San Francisco de Quito.',
        'foot_explore': 'Explore', 'foot_repo': 'Repository',
        'foot_links': [('Opportunities in Markdown', 'opportunities'), ('Data and dictionary', 'data'), ('Wiki', 'wiki')],
        'foot_fine': 'Opportunities are published as their contributors wrote them and experts curated them. Static site generated from the portal export of {date}. No cookies, no tracking.',
        'nf_title': 'Page not found',
        'nf_text': 'The transformar.bio portal has been retired and this address no longer exists. Its opportunities are preserved in the catalogue.',
        'nf_redirect': 'Redirecting to the archived version of this page…',
    },
    'es': {
        'lang_name': 'Español', 'html_lang': 'es',
        'ee_tag': 'Editada por un experto · no publicada',
        'ee_banner': '<strong>Editada por un experto · no publicada en el portal.</strong> Esta oportunidad se envió a transformar.bio. La curación experta la devolvió con cambios pedidos el {date} y no se recibió una versión corregida antes del cierre del portal. Un experto editó esta página para aplicar las correcciones indicadas en esa revisión.{validated} No se publicó en el portal y quien la contribuyó no ha revisado las ediciones.',
        'ee_validated': ' La curación experta que hizo esa revisión validó las ediciones el {date}.', 'ee_validated_row': 'Ediciones validadas por la curación experta',
        'ee_mt_banner': '<strong>Traducción automática.</strong> Esta página se tradujo automáticamente desde el original en {orig} al preparar este archivo (no la tradujo el portal), sin revisión de especialistas. <a href="{href}">Leer el original</a>.',
        'ee_notes': 'Revisión experta: lo que queda pendiente', 'ee_added': 'añadida en la revisión experta',
        'ee_status': 'Estado', 'ee_status_v': 'Editada por un experto; no publicada en el portal',
        'ee_reviewed': 'Revisión experta', 'ee_rounds': 'Rondas de curación', 'ee_source_json': 'Datos editados',
        'ee_catalog_note': '<strong>{n} oportunidades no se publicaron en el portal.</strong> La curación experta las devolvió con cambios pedidos y no llegó una versión corregida antes del cierre del portal. Un experto las editó con las correcciones de esa revisión, la curación experta validó las ediciones y llevan la etiqueta «Editada por un experto · no publicada».',
        'skip': 'Ir al contenido',
        'archive_bar': '<strong>Archivo.</strong> El portal transformar.bio estuvo activo de 2022 a 2026. Este sitio preserva su catálogo.',
        'nav_catalog': 'Catálogo', 'nav_about': 'El proyecto', 'nav_repo': 'Repositorio',
        'title_home': 'Transformar.bio — Archivo de oportunidades de transformación de biomasa',
        'desc_home': 'Archivo de Transformar.bio, el catálogo abierto de oportunidades basadas en ciencia para transformar biomasa en productos de base biológica en América Latina y el Caribe (BID · USFQ, 2022–2026).',
        'hero_eyebrow': 'Transformar.bio · 2022–2026',
        'hero_title': 'Un catálogo abierto de oportunidades para transformar la biomasa',
        'hero_lead': 'Transformar.bio reunió oportunidades basadas en ciencia para convertir recursos biológicos renovables en productos de base biológica en América Latina y el Caribe. El portal cerró; su catálogo curado, su documentación y sus datos se conservan aquí y en un repositorio abierto.',
        'cta_catalog': 'Explorar el catálogo', 'cta_repo': 'Ir al repositorio',
        'stat_opps': 'oportunidades curadas', 'stat_split': '{p} publicadas en el portal · {x} editadas por un experto', 'stat_countries': 'países', 'stat_sdgs': 'Objetivos de Desarrollo Sostenible', 'stat_langs': 'idiomas',
        'latest_title': 'Del catálogo', 'latest_lead': 'Cada oportunidad describe una biomasa, el proceso que la transforma y su escalabilidad, sostenibilidad, mercado y marco regulatorio, con evidencia documental.',
        'see_all': 'Ver las {n} oportunidades',
        'about_eyebrow': 'El proyecto', 'about_title': 'Qué fue Transformar.bio',
        'about_quote_cite': 'De la página «Quiénes somos» del portal', 'history_link': 'Leer la historia completa',
        'about_closure': 'El portal fue diseñado y patrocinado por el Banco Interamericano de Desarrollo y desarrollado por la Universidad San Francisco de Quito. En 2026, al cierre de su tercera fase, la plataforma dinámica se retiró. Su contenido se preservó: todas las oportunidades curadas por expertos están en este sitio en tres idiomas, y el acervo completo —los documentos de ambas fases, una copia anonimizada de la base de datos y el código fuente que sobrevivió— vive en un repositorio abierto en la organización del BID en GitHub.',
        'phases': [
            ('2022 – 2023', 'Fase 1 · Construcción del portal', 'La USFQ diseñó y construyó transformar.bio para el BID y lo pobló con oportunidades curadas por especialistas. El BID lo presentó en su blog de innovación en marzo de 2023 (<a href="{blog}">copia archivada</a>).'),
            ('2024 – 2026', 'Fase 2 · IA generativa', 'Un pipeline basado en modelos de lenguaje propuso nuevas oportunidades, que especialistas evaluaron con los mismos criterios con que se curaba el portal. Los resultados se presentaron en el webinario BID–USFQ del 18 de marzo de 2026.'),
            ('2026', 'Fase 3 · Cierre y legado', 'Se curaron las contribuciones pendientes, se apagó la plataforma y su catálogo, documentación, datos y código se trasladaron a un repositorio abierto, con este sitio como cara pública.'),
        ],
        'kept_title': 'Qué se conserva', 'kept_lead': 'Todo en formatos abiertos y sencillos, legibles sin la plataforma original.',
        'kept': [
            ('Catálogo', 'Cada oportunidad como página Markdown con metadatos estructurados, en inglés, español y portugués.', 'opportunities/'),
            ('Documentación', 'Informes y productos de las Fases 1 y 2, convertidos a Markdown, y una wiki sobre metodología y lecciones aprendidas.', 'wiki/'),
            ('Datos', 'La base de datos del portal sin datos personales, con su esquema y un diccionario de datos.', 'data/'),
            ('Código', 'El código original del portal (aplicación web, API y despliegue) y el pipeline de IA generativa de la Fase 2.', 'code/'),
        ],
        'mt_note': '<strong>Sobre las traducciones.</strong> Las oportunidades se redactaron y curaron en su idioma original. Las demás versiones las tradujo automáticamente el portal y nunca las revisaron especialistas; cada página indica cuál es cuál.',
        'partners_title': 'Una iniciativa de',
        'idb': 'Banco Interamericano de Desarrollo', 'usfq': 'Universidad San Francisco de Quito',
        'catalog_title': 'Catálogo de oportunidades', 'title_catalog': 'Catálogo de oportunidades — Transformar.bio',
        'catalog_lead': 'Oportunidades basadas en ciencia para transformar biomasa en productos de base biológica, curadas por especialistas. Filtra por país, fuente de biomasa, madurez tecnológica u Objetivo de Desarrollo Sostenible.',
        'f_search': 'Buscar', 'f_search_ph': 'Especie, material, producto…', 'f_country': 'País', 'f_source': 'Fuente de biomasa',
        'f_trl': 'Madurez', 'f_sdg': 'ODS', 'f_all': 'Todos',
        'count': '{n} de {total} oportunidades', 'empty': 'Ninguna oportunidad coincide con estos filtros.',
        'home': 'Inicio',
        'mt_banner': '<strong>Traducción automática.</strong> El portal tradujo esta página automáticamente desde el original en {orig}, sin revisión de especialistas. <a href="{href}">Leer el original</a>.',
        'sections': {'basic_information': 'Biomasa', 'transformation_process': 'Proceso de transformación', 'scalability': 'Escalabilidad',
                     'sustainability': 'Sostenibilidad', 'market': 'Mercado', 'regulations': 'Regulaciones'},
        'evidence': 'Evidencia documental',
        'facts': 'En resumen', 'provenance': 'Procedencia', 'read_in': 'También en',
        'original_language': 'Idioma original', 'translation': 'Texto', 'contribution': 'Contribución', 'published': 'Publicada tras la curación', 'img_chosen': 'Imagen', 'img_chosen_v': 'Ilustrativa, elegida en el cierre entre las imágenes del portal (el portal mostraba su imagen genérica)',
        'origin': {'original': 'Original', 'automatic': 'Traducción automática'},
        'contrib': {'human': 'Contribuidor humano', 'ai': 'IA generativa (Fase 2)'},
        'source_md': 'Fuente Markdown en GitHub', 'source_json': 'Instantánea de datos',
        'months_label': 'Meses de disponibilidad', 'all_year': 'Todo el año',
        'months': 'E F M A M J J A S O N D'.split(), 'months_long': 'ene feb mar abr may jun jul ago sep oct nov dic'.split(),
        'yes': 'Sí', 'no': 'No', 'idk': 'No se sabe',
        'range': 'Rango de producción', 'prod_value': 'Valor estimado de producción', 'econ_value': 'Valor económico estimado',
        'bc': {'N': 'Biomasa natural', 'R': 'Biomasa residual', 'P': 'Biomasa producida'},
        'lang_names': {'en': 'inglés', 'es': 'español', 'pt': 'portugués'},
        'foot_about': 'Archivo del portal transformar.bio (2022–2026), diseñado y patrocinado por el Banco Interamericano de Desarrollo y desarrollado por la Universidad San Francisco de Quito.',
        'foot_explore': 'Explorar', 'foot_repo': 'Repositorio',
        'foot_links': [('Oportunidades en Markdown', 'opportunities'), ('Datos y diccionario', 'data'), ('Wiki', 'wiki')],
        'foot_fine': 'Las oportunidades se publican tal como las escribieron sus contribuidores y las curaron los especialistas. Sitio estático generado a partir de la exportación del portal del {date}. Sin cookies ni rastreo.',
        'nf_title': 'Página no encontrada',
        'nf_text': 'El portal transformar.bio se retiró y esta dirección ya no existe. Sus oportunidades se conservan en el catálogo.',
        'nf_redirect': 'Redirigiendo a la versión archivada de esta página…',
    },
    'pt': {
        'lang_name': 'Português', 'html_lang': 'pt',
        'ee_tag': 'Editada por um especialista · não publicada',
        'ee_banner': '<strong>Editada por um especialista · não publicada no portal.</strong> Esta oportunidade foi enviada ao transformar.bio. A curadoria especializada devolveu-a com pedidos de alteração em {date} e não se recebeu uma versão corrigida antes do encerramento do portal. Um especialista editou esta página para aplicar as correções indicadas nessa revisão.{validated} Não foi publicada no portal e quem a contribuiu não revisou as edições.',
        'ee_validated': ' A curadoria especializada que fez essa revisão validou as edições em {date}.', 'ee_validated_row': 'Edições validadas pela curadoria especializada',
        'ee_mt_banner': '<strong>Tradução automática.</strong> Esta página foi traduzida automaticamente a partir do original em {orig} durante a preparação deste arquivo (não pelo portal), sem revisão de especialistas. <a href="{href}">Ler o original</a>.',
        'ee_notes': 'Revisão especializada: o que fica pendente', 'ee_added': 'acrescentada na revisão especializada',
        'ee_status': 'Estado', 'ee_status_v': 'Editada por um especialista; não publicada no portal',
        'ee_reviewed': 'Revisão especializada', 'ee_rounds': 'Rodadas de curadoria', 'ee_source_json': 'Dados editados',
        'ee_catalog_note': '<strong>{n} oportunidades não foram publicadas no portal.</strong> A curadoria especializada devolveu-as com pedidos de alteração e não chegou uma versão corrigida antes do encerramento do portal. Um especialista editou-as com as correções dessa revisão, a curadoria especializada validou as edições e levam a etiqueta «Editada por um especialista · não publicada».',
        'skip': 'Ir para o conteúdo',
        'archive_bar': '<strong>Arquivo.</strong> O portal transformar.bio esteve ativo de 2022 a 2026. Este site preserva o seu catálogo.',
        'nav_catalog': 'Catálogo', 'nav_about': 'O projeto', 'nav_repo': 'Repositório',
        'title_home': 'Transformar.bio — Arquivo de oportunidades de transformação de biomassa',
        'desc_home': 'Arquivo do Transformar.bio, o catálogo aberto de oportunidades baseadas em ciência para transformar biomassa em produtos de base biológica na América Latina e no Caribe (BID · USFQ, 2022–2026).',
        'hero_eyebrow': 'Transformar.bio · 2022–2026',
        'hero_title': 'Um catálogo aberto de oportunidades para transformar a biomassa',
        'hero_lead': 'O Transformar.bio reuniu oportunidades baseadas em ciência para converter recursos biológicos renováveis em produtos de base biológica na América Latina e no Caribe. O portal foi encerrado; o seu catálogo curado, a sua documentação e os seus dados estão preservados aqui e num repositório aberto.',
        'cta_catalog': 'Explorar o catálogo', 'cta_repo': 'Ir para o repositório',
        'stat_opps': 'oportunidades curadas', 'stat_split': '{p} publicadas no portal · {x} editadas por um especialista', 'stat_countries': 'países', 'stat_sdgs': 'Objetivos de Desenvolvimento Sustentável', 'stat_langs': 'idiomas',
        'latest_title': 'Do catálogo', 'latest_lead': 'Cada oportunidade descreve uma biomassa, o processo que a transforma e a sua escalabilidade, sustentabilidade, mercado e quadro regulatório, com evidência documental.',
        'see_all': 'Ver as {n} oportunidades',
        'about_eyebrow': 'O projeto', 'about_title': 'O que foi o Transformar.bio',
        'about_quote_cite': 'Da página «Quem somos» do portal', 'history_link': 'Ler a história completa',
        'about_closure': 'O portal foi concebido e patrocinado pelo Banco Interamericano de Desenvolvimento e desenvolvido pela Universidad San Francisco de Quito. Em 2026, no fim da sua terceira fase, a plataforma dinâmica foi desativada. O seu conteúdo foi preservado: todas as oportunidades curadas por especialistas estão neste site em três idiomas, e o acervo completo — os documentos das duas fases, uma cópia anonimizada da base de dados e o código-fonte que sobreviveu — está num repositório aberto na organização do BID no GitHub.',
        'phases': [
            ('2022 – 2023', 'Fase 1 · Construção do portal', 'A USFQ concebeu e construiu o transformar.bio para o BID e povoou-o com oportunidades curadas por especialistas. O BID apresentou-o no seu blog de inovação em março de 2023 (<a href="{blog}">cópia arquivada</a>).'),
            ('2024 – 2026', 'Fase 2 · IA generativa', 'Um pipeline baseado em modelos de linguagem propôs novas oportunidades, que especialistas avaliaram com os mesmos critérios usados na curadoria do portal. Os resultados foram apresentados no webinar BID–USFQ de 18 de março de 2026.'),
            ('2026', 'Fase 3 · Encerramento e legado', 'As contribuições pendentes foram curadas, a plataforma foi desligada e o seu catálogo, documentação, dados e código foram transferidos para um repositório aberto, com este site como face pública.'),
        ],
        'kept_title': 'O que se preserva', 'kept_lead': 'Tudo em formatos abertos e simples, legíveis sem a plataforma original.',
        'kept': [
            ('Catálogo', 'Cada oportunidade como página Markdown com metadados estruturados, em inglês, espanhol e português.', 'opportunities/'),
            ('Documentação', 'Relatórios e produtos das Fases 1 e 2, convertidos para Markdown, e uma wiki sobre metodologia e lições aprendidas.', 'wiki/'),
            ('Dados', 'A base de dados do portal sem dados pessoais, com o seu esquema e um dicionário de dados.', 'data/'),
            ('Código', 'O código original do portal (aplicação web, API e implantação) e o pipeline de IA generativa da Fase 2.', 'code/'),
        ],
        'mt_note': '<strong>Sobre as traduções.</strong> As oportunidades foram redigidas e curadas no seu idioma original. As outras versões foram traduzidas automaticamente pelo portal e nunca foram revistas por especialistas; cada página indica qual é qual.',
        'partners_title': 'Uma iniciativa de',
        'idb': 'Banco Interamericano de Desenvolvimento', 'usfq': 'Universidad San Francisco de Quito',
        'catalog_title': 'Catálogo de oportunidades', 'title_catalog': 'Catálogo de oportunidades — Transformar.bio',
        'catalog_lead': 'Oportunidades baseadas em ciência para transformar biomassa em produtos de base biológica, curadas por especialistas. Filtre por país, fonte de biomassa, maturidade tecnológica ou Objetivo de Desenvolvimento Sustentável.',
        'f_search': 'Pesquisar', 'f_search_ph': 'Espécie, material, produto…', 'f_country': 'País', 'f_source': 'Fonte de biomassa',
        'f_trl': 'Maturidade', 'f_sdg': 'ODS', 'f_all': 'Todos',
        'count': '{n} de {total} oportunidades', 'empty': 'Nenhuma oportunidade corresponde a estes filtros.',
        'home': 'Início',
        'mt_banner': '<strong>Tradução automática.</strong> O portal traduziu esta página automaticamente a partir do original em {orig}, sem revisão de especialistas. <a href="{href}">Ler o original</a>.',
        'sections': {'basic_information': 'Biomassa', 'transformation_process': 'Processo de transformação', 'scalability': 'Escalabilidade',
                     'sustainability': 'Sustentabilidade', 'market': 'Mercado', 'regulations': 'Regulamentações'},
        'evidence': 'Evidência documental',
        'facts': 'Em resumo', 'provenance': 'Procedência', 'read_in': 'Também em',
        'original_language': 'Idioma original', 'translation': 'Texto', 'contribution': 'Contribuição', 'published': 'Publicada após a curadoria', 'img_chosen': 'Imagem', 'img_chosen_v': 'Ilustrativa, escolhida no encerramento entre as imagens do portal (o portal mostrava a sua imagem genérica)',
        'origin': {'original': 'Original', 'automatic': 'Tradução automática'},
        'contrib': {'human': 'Contribuidor humano', 'ai': 'IA generativa (Fase 2)'},
        'source_md': 'Fonte Markdown no GitHub', 'source_json': 'Instantâneo de dados',
        'months_label': 'Meses de disponibilidade', 'all_year': 'O ano todo',
        'months': 'J F M A M J J A S O N D'.split(), 'months_long': 'jan fev mar abr mai jun jul ago set out nov dez'.split(),
        'yes': 'Sim', 'no': 'Não', 'idk': 'Desconhecido',
        'range': 'Faixa de produção', 'prod_value': 'Valor estimado de produção', 'econ_value': 'Valor econômico estimado',
        'bc': {'N': 'Biomassa natural', 'R': 'Biomassa residual', 'P': 'Biomassa produzida'},
        'lang_names': {'en': 'inglês', 'es': 'espanhol', 'pt': 'português'},
        'foot_about': 'Arquivo do portal transformar.bio (2022–2026), concebido e patrocinado pelo Banco Interamericano de Desenvolvimento e desenvolvido pela Universidad San Francisco de Quito.',
        'foot_explore': 'Explorar', 'foot_repo': 'Repositório',
        'foot_links': [('Oportunidades em Markdown', 'opportunities'), ('Dados e dicionário', 'data'), ('Wiki', 'wiki')],
        'foot_fine': 'As oportunidades são publicadas tal como os seus contribuidores as escreveram e os especialistas as curaram. Site estático gerado a partir da exportação do portal de {date}. Sem cookies nem rastreamento.',
        'nf_title': 'Página não encontrada',
        'nf_text': 'O portal transformar.bio foi desativado e este endereço já não existe. As suas oportunidades estão preservadas no catálogo.',
        'nf_redirect': 'A redirecionar para a versão arquivada desta página…',
    },
}

# The portal's own "What is Transformar?" text, in its three languages
ABOUT_QUOTE = {
    'en': 'Transformar is a digital public square for open knowledge sharing about opportunities for the sustainable transformation of renewable biological resources into bio-based products. It aims to support decision making of the different stakeholders of the bioeconomy in Latin America and the Caribbean.',
    'es': 'Transformar es una plaza pública digital para el intercambio abierto de conocimientos sobre oportunidades para la transformación sostenible de los recursos biológicos renovables en productos de base biológica. Su objetivo es apoyar la toma de decisiones de los diferentes actores de la bioeconomía en América Latina y el Caribe.',
    'pt': 'Transformar é uma praça pública digital para uma partilha de conhecimento aberto sobre oportunidades para a transformação sustentável dos recursos biológicos renováveis em produtos bio-baseados. Visa apoiar a tomada de decisões das diferentes partes interessadas da bioeconomia na América Latina e no Caribe.',
}

# Fields of each section, in page order: (key, {lang: label})
FIELDS = {
    'basic_information': [
        ('brief_biomass_description', {'en': 'Description', 'es': 'Descripción', 'pt': 'Descrição'}),
        ('common_names', {'en': 'Common names', 'es': 'Nombres comunes', 'pt': 'Nomes comuns'}),
        ('source_type', {'en': 'Source type', 'es': 'Tipo de fuente', 'pt': 'Tipo de fonte'}),
        ('source_class', {'en': 'Source class', 'es': 'Clase de fuente', 'pt': 'Classe de fonte'}),
        ('source_sub_class', {'en': 'Source subclass', 'es': 'Subclase de fuente', 'pt': 'Subclasse de fonte'}),
        ('current_uses_or_transformations', {'en': 'Current uses', 'es': 'Usos actuales', 'pt': 'Usos atuais'}),
        ('current_negative_impact', {'en': 'Current negative impact', 'es': 'Impacto negativo actual', 'pt': 'Impacto negativo atual'}),
    ],
    'transformation_process': [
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
    ],
    'sustainability': [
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
LIST_CHIPS = {'common_names', 'developed_technologies', 'products_or_services', 'industrial_applications',
              'associated_pollutants', 'required_equipment', 'required_supplies', 'required_skills',
              'current_uses_or_transformations', 'referent_region_businesses', 'donors_financing_institutions'}


# --- Helpers ------------------------------------------------------------------------
def e(s):
    return html.escape(str(s), quote=True)


def empty(v):
    return v is None or (isinstance(v, str) and not v.strip()) or v in ([], {}) or \
        (isinstance(v, str) and v.strip().upper() in ('N/A', 'NA', '-'))


def norm(s):
    s = unicodedata.normalize('NFKD', str(s or ''))
    return ''.join(c for c in s if not unicodedata.combining(c)).lower()


EVID_PATH = os.path.join(ROOT, 'opportunities', 'evidence.json')
EVID = json.load(open(EVID_PATH, encoding='utf-8'))['evidences'] if os.path.exists(EVID_PATH) else {}
ARCHIVED = {'en': 'archived copy', 'es': 'copia archivada', 'pt': 'cópia arquivada'}


def evidence_extras(url, lang):
    """DOI and archived copy of an evidence, from opportunities/evidence.json."""
    info = EVID.get(clean_url(url).strip()) if url else None
    if not info:
        return ''
    out = ''
    if info.get('doi') and info['doi'].lower() not in url.lower():
        out += f' · <a href="https://doi.org/{e(info["doi"])}" rel="noopener">DOI {e(info["doi"])}</a>'
    if info.get('wayback'):
        out += f' · <a href="{e(info["wayback"])}" rel="noopener">{ARCHIVED[lang]}</a>'
    return f'<span class="yr">{out}</span>' if out else ''


def clean_url(u):
    """Drop institutional session tokens (casa_token) without changing the target."""
    p = urlsplit(u)
    q = [(k, v) for k, v in parse_qsl(p.query, keep_blank_values=True) if k != 'casa_token']
    return urlunsplit((p.scheme, p.netloc, p.path, urlencode(q), p.fragment))


# Bare web addresses inside free text (contributors pasted sources in any field, sometimes
# glued to the previous word: «economyhttps://…»).
URL_RE = re.compile(r'(?:https?://|www\.)[^\s<>"«»]+', re.I)


def _trim(u):
    """Leave out trailing punctuation that belongs to the sentence, keeping balanced brackets."""
    while u and u[-1] in '.,;:!?\'’”)]}':
        if u[-1] in ')]}' and u.count(u[-1]) <= u.count({')': '(', ']': '[', '}': '{'}[u[-1]]):
            break
        u = u[:-1]
    return u


def urls_in(text):
    return [_trim(m.group(0)) for m in URL_RE.finditer(str(text or ''))]


def linkify(text):
    """Escape a text and turn the web addresses in it into links."""
    text, out, pos = str(text), [], 0
    for m in URL_RE.finditer(text):
        u = _trim(m.group(0))
        out.append(sci(e(text[pos:m.start()])))
        if m.start() and text[m.start() - 1].isalnum():
            out.append(' ')  # «economyhttps://…»: the address was glued to the previous word
        href = clean_url(u if u.lower().startswith('http') else 'https://' + u)
        out.append(f'<a href="{e(href)}" rel="noopener">{e(u)}</a>')
        pos = m.start() + len(u)
    return ''.join(out) + sci(e(text[pos:]))


# Scientific names: in italics, genus capitalised and epithet in lower case, wherever they
# appear (rule of the expert curation, 2026-11-21). Contributors wrote them in any case
# («moringa oleifera», «Synsepalum Dulcificum»); the list covers every binomial in the
# catalogue, spelled as it appears (also «Sacchromyces», as written). Authorities (L., Lam.)
# and «sp.»/«spp.» stay upright.
SCIENTIFIC_NAMES = [
    'Astrocaryum chambira', 'Aphidoletes aphidimyza', 'Brassica napus', 'Chelyocarpus ulei', 'Chenopodium quinoa',
    'Chrysanthemum cinerariifolium', 'Chrysoperla carnea', 'Cinnamomum zeylanicum', 'Coffea arabica',
    'Colocasia esculenta', 'Elaeis guineensis', 'Eucalyptus bosistoana', 'Eucalyptus globulus', 'Euterpe oleracea',
    'Euterpe precatoria', 'Frankliniella occidentalis', 'Hevea brasiliensis', 'Hippophae rhamnoides',
    'Lupinus mutabilis', 'Manihot esculenta', 'Mauritia flexuosa', 'Metopolophium dirhodum', 'Moringa oleifera',
    'Musa paradisiaca', 'Persea americana', 'Pinus radiata', 'Plukenetia volubilis', 'Pycnoporus sanguineus',
    'Pyrus communis', 'Quassia amara', 'Saccharomyces cerevisiae', 'Saccharomyces cerevisae',
    'Sacchromyces cerevisiae', 'Spodoptera littoralis', 'Synsepalum dulcificum', 'Tetranychus urticae',
    'Theobroma cacao', 'Urtica dioica', 'Vibrio parahaemolyticus',
]
_SCI_GENERA = sorted({n.split()[0] for n in SCIENTIFIC_NAMES}, key=len, reverse=True)
_SCI_EPITHETS = sorted({n.split()[1] for n in SCIENTIFIC_NAMES}, key=len, reverse=True)
_SCI_PAIRS = {tuple(n.lower().split()) for n in SCIENTIFIC_NAMES}
SCI_RE = re.compile(
    r'(?<![\w/.-])(?:(?P<g>' + '|'.join(_SCI_GENERA) + r')(?:\s+(?P<x>[x×])\s*|\s+)(?P<e>' + '|'.join(_SCI_EPITHETS) + r')'
    r'|(?P<i>[A-Z])\.\s?(?P<e2>' + '|'.join(_SCI_EPITHETS) + r')'
    r'|(?P<g2>' + '|'.join(_SCI_GENERA) + r')(?P<sp>\s+spp?\.?))(?![\w-])', re.I)


def sci(escaped):
    """Italicise the scientific names in an already escaped text."""
    def sub(m):
        if m.group('g'):
            g, ep = m.group('g'), m.group('e')
            if (g.lower(), ep.lower()) not in _SCI_PAIRS:
                return m.group(0)
            x = f' {m.group("x")} ' if m.group('x') else ' '
            return f'<em>{g.capitalize()}{x}{ep.lower()}</em>'
        if m.group('e2'):
            i, ep = m.group('i'), m.group('e2')
            if not any(pe == ep.lower() and pg.startswith(i.lower()) for pg, pe in _SCI_PAIRS):
                return m.group(0)  # «P. sanguineus» only for a genus of that species
            return f'<em>{i.upper()}. {ep.lower()}</em>'
        return f'<em>{m.group("g2").capitalize()}</em>{m.group("sp")}'
    return SCI_RE.sub(sub, escaped)


def species_html(sp):
    """The species field: binomials in italics, authorities («l.», «lam.») with their capital."""
    out = sci(e(sp))
    return re.sub(r'(<em>[^<]+ [^<]+</em>\s+)([a-z]{1,4}\.)', lambda m: m.group(1) + m.group(2).capitalize(), out)


def paras(text):
    blocks = [b.strip() for b in re.split(r'\n\s*\n', str(text).strip()) if b.strip()]
    return ''.join(f'<p>{linkify(b).replace(chr(10), "<br>")}</p>' for b in blocks)


def flag(cc):
    return ''.join(chr(0x1F1E6 + ord(c) - 65) for c in cc.upper()) if cc and len(cc) == 2 and cc.isalpha() else ''


def trl(s):
    """'TLR5: Technology validated…' → ('5', 'Technology validated…'); the portal wrote TLR."""
    if not s:
        return None, ''
    m = re.search(r'(\d+)', s)
    return (m.group(1) if m else None), (s.split(':', 1)[1].strip() if ':' in s else s)


def months_on(v):
    """annual_availability: 12-bit field, January = most significant bit (frontend utils/bitfield.js)."""
    v = int(v)
    return [bool(v >> (11 - i) & 1) for i in range(12)]


def num(v):
    """A number as the portal showed it: never in exponent notation (3400000, not 3.4e+06)."""
    if isinstance(v, bool) or not isinstance(v, (int, float)):
        return str(v)
    if isinstance(v, float) and v.is_integer():
        v = int(v)
    if isinstance(v, int):
        return str(v)
    s = format(Decimal(repr(v)), 'f')
    return s.rstrip('0').rstrip('.') if '.' in s else s


def short(s, n=60):
    """Some contributors wrote whole sentences as product names: cut at a word boundary."""
    s = re.split(r'(?<=[a-z]{3})\. ', s.strip(), maxsplit=1)[0].rstrip('.')
    if len(s) <= n:
        return s
    words = s[:n].split(' ')[:-1]
    while words and len(words[-1].rstrip('.,;:')) <= 2:  # no dangling «de», «P.»
        words.pop()
    return ' '.join(words).rstrip(',;:') + '…'


def title_of(b, tp):
    prods = [short(p) for p in (tp.get('products_or_services') or []) if p and p.strip()][:2]
    base = (b.get('organic_material_name') or b.get('producing_species_name') or '').strip()
    t = f"{base} → {', '.join(prods)}" if prods else base
    return t[:1].upper() + t[1:]


# Opportunities left with the portal's generic image: during the closure an image of the
# portal's own library (code/portal/webapp/public/static/img/transformations/) was chosen
# for each, related to its biomass or product. opportunities/pictures.csv records the choice.
PORTAL_IMAGES = os.path.join(ROOT, 'code', 'portal', 'webapp', 'public', 'static', 'img', 'transformations')
PICTURES_CSV = os.path.join(ROOT, 'opportunities', 'pictures.csv')
CHOSEN = {}
if os.path.exists(PICTURES_CSV):
    with open(PICTURES_CSV, encoding='utf-8') as fh:
        CHOSEN = {int(r['id']): r['picture'] for r in csv.DictReader(fh)}


def picture_of(p, rid=None):
    """The opportunity's own image; for the generic one, the image chosen at closure (or None)."""
    name = os.path.basename((p.get('metadata') or {}).get('picture') or '')
    if name and name != DEFAULT_PICTURE:
        return name
    return CHOSEN.get(rid)


# --- Data -----------------------------------------------------------------------
def group(recs):
    """Records by opportunity and language, with the proper names of the original version."""
    by_id = {}
    for r in recs:
        by_id.setdefault(r['id_transformation'], {})[r['language']] = r
    # The scientific name is never translated: the portal's machine translation
    # mangled some ("Moringa oleifera Lam." → "lámpara de moringa"), so every
    # language shows the name of the original version.
    for versions in by_id.values():
        orig = next((r for r in versions.values() if r['provenance']['translation'] == 'original'), None)
        if orig:
            ob = orig['portal']['basic_information']
            sp = ob.get('producing_species_name')
            # …and so is the organic material when it is just the scientific name
            om = (ob.get('organic_material_name') or '').strip().lower()
            same = bool(om) and om in (sp or '').lower()
            # Company and institution names are proper names: never translated either
            om_market = orig['portal'].get('market') or {}
            for r in versions.values():
                r['portal']['basic_information']['producing_species_name'] = sp
                for k in ('referent_region_businesses', 'donors_financing_institutions'):
                    if om_market.get(k) is not None and r['portal'].get('market') is not None:
                        r['portal']['market'][k] = om_market[k]
                if same:
                    r['portal']['basic_information']['organic_material_name'] = ob.get('organic_material_name')
    return by_id


def load():
    snaps = sorted(d for d in os.listdir(EXPORTS) if re.fullmatch(r'\d{4}-\d{2}-\d{2}', d))
    if not snaps:
        raise SystemExit(f'No snapshot in {EXPORTS}')
    snap = os.path.join(EXPORTS, snaps[-1])
    recs = json.load(open(os.path.join(snap, 'published-transformations.json'), encoding='utf-8'))
    with open(os.path.join(ROOT, 'opportunities', 'index.csv'), encoding='utf-8') as fh:
        slugs = {int(r['id']): r['slug'] for r in csv.DictReader(fh)}
    by_id = group(recs)
    missing = set(by_id) - set(slugs)
    if missing:
        raise SystemExit(f'opportunities/index.csv lacks ids {sorted(missing)}: regenerate the corpus first')
    return snap, snaps[-1], by_id, slugs


def load_edited(published):
    """Expert-edited opportunities (raw/expert-edited/<date>/): contributions that were never
    published in the portal, with the corrections of their last expert review. Kept apart from
    the published ones; an opportunity that is in the portal snapshot is never taken from here."""
    snaps = sorted(d for d in os.listdir(EDITED) if re.fullmatch(r'\d{4}-\d{2}-\d{2}', d)) if os.path.isdir(EDITED) else []
    index = os.path.join(ROOT, 'opportunities', 'expert-edited', 'index.csv')
    if not snaps or not os.path.exists(index):
        return None, '', {}, {}
    snap = os.path.join(EDITED, snaps[-1])
    recs = json.load(open(os.path.join(snap, 'expert-edited-transformations.json'), encoding='utf-8'))
    by_id = group([r for r in recs if r['id_transformation'] not in published])
    with open(index, encoding='utf-8') as fh:
        slugs = {int(r['id']): r['slug'] for r in csv.DictReader(fh)}
    missing = set(by_id) - set(slugs)
    if missing:
        raise SystemExit(f'opportunities/expert-edited/index.csv lacks ids {sorted(missing)}: regenerate the corpus first')
    return snap, snaps[-1], by_id, slugs


def item(r, slug):
    """Flat view of one opportunity in one language, for cards and filters."""
    p, pv = r['portal'], r['provenance']
    b, tp = p['basic_information'], p['transformation_process']
    loc = b.get('location') or {}
    n, _ = trl(b.get('trl_eu'))
    sdgs = [s for s in ((p.get('sustainability') or {}).get('sustainable_development_goals') or []) if s]
    text = ' '.join(str(x) for x in [title_of(b, tp), b.get('producing_species_name'), b.get('organic_material_name'),
                                       ' '.join(b.get('common_names') or []), ' '.join(tp.get('products_or_services') or []),
                                       ' '.join(tp.get('developed_technologies') or []), ' '.join(tp.get('industrial_applications') or []),
                                       loc.get('name'), b.get('source_type')] if x)
    return {
        'id': r['id_transformation'], 'slug': slug, 'title': title_of(b, tp),
        'species': (b.get('producing_species_name') or '').strip(), 'country': loc.get('name') or '',
        'cc': loc.get('short_name') or '', 'source': b.get('source_type') or '', 'trl': n or '',
        'sdgs': sdgs, 'contribution': pv['contribution'], 'translation': pv['translation'],
        'original': pv['original_language'], 'picture': picture_of(p, r['id_transformation']),
        'curated': (pv.get('curated_at') or '')[:10], 'text': norm(text),
        'edited': pv.get('status') == 'expert-edited',
        # last expert decision: publication after curation, or the expert review of an edited one
        'date': ((pv.get('curated_at') or pv.get('reviewed_at')) or '')[:10],
    }


# --- Layout ---------------------------------------------------------------------
def page(lang, rel, title, desc, body, alt_paths, current='', extra_head='', scripts=''):
    """alt_paths: {lang: path relative to the site root} of this same page."""
    t = T[lang]
    langs = ''.join(f'<span aria-current="true">{l}</span>' if l == lang else
                    f'<a href="{rel}{alt_paths[l]}" hreflang="{l}" lang="{l}" title="{T[l]["lang_name"]}">{l}</a>'
                    for l in LANGS)
    home = f'{rel}{lang}/'
    cat = f'{rel}{lang}/opportunities/'
    cur = lambda k: ' aria-current="page"' if current == k else ''
    links = ''.join(f'<li><a href="{REPO_URL}/tree/{BRANCH}/{path}">{e(name)}</a></li>' for name, path in t['foot_links'])
    return f'''<!DOCTYPE html>
<html lang="{t['html_lang']}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{e(title)}</title>
<meta name="description" content="{e(desc)}">
<meta property="og:title" content="{e(title)}">
<meta property="og:description" content="{e(desc)}">
<meta property="og:type" content="website">
<meta name="theme-color" content="#0f2a1f">
<link rel="icon" type="image/png" sizes="32x32" href="{rel}assets/brand/favicon-32x32.png">
<link rel="icon" type="image/png" sizes="16x16" href="{rel}assets/brand/favicon-16x16.png">
<link rel="apple-touch-icon" href="{rel}assets/brand/apple-touch-icon.png">
<link rel="preload" href="{rel}assets/fonts/plus-jakarta-sans-latin-800-normal.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="{rel}assets/site.css">
{extra_head}</head>
<body>
<a class="skip" href="#main">{t['skip']}</a>
<div class="archive-bar"><div class="wrap"><span class="dot" aria-hidden="true"></span><span>{t['archive_bar']}</span></div></div>
<header class="site-head"><div class="wrap">
  <a class="logo" href="{home}"><img src="{rel}assets/brand/imagotype_green.svg" alt="Transformar" width="152" height="30"></a>
  <nav class="nav" aria-label="main">
    <a href="{cat}"{cur('catalog')}>{t['nav_catalog']}</a>
    <a href="{rel}{lang}/methodology.html"{cur('methodology')}>{METHOD[lang]['nav']}</a>
    <a href="{rel}{lang}/pipeline.html"{cur('pipeline')}>{GUIDES['pipeline'][lang]['nav']}</a>
    <a href="{rel}{lang}/history.html"{cur('history')}>{HISTORY[lang]['nav']}</a>
    <a href="{rel}{lang}/archive.html"{cur('archive')}>{GUIDES['archive'][lang]['nav']}</a>
    <a href="{REPO_URL}">{t['nav_repo']} ↗</a>
    <div class="langs" role="group" aria-label="Language">{langs}</div>
  </nav>
</div></header>
<main id="main">
{body}
</main>
<footer class="site-foot"><div class="wrap">
  <div><img class="logo-w" src="{rel}assets/brand/imagotype_white.svg" alt="Transformar" width="142" height="28"><p>{t['foot_about']}</p></div>
  <div><h4>{t['foot_explore']}</h4><ul><li><a href="{home}">{t['home']}</a></li><li><a href="{cat}">{t['nav_catalog']}</a></li><li><a href="{rel}{lang}/methodology.html">{METHOD[lang]['nav']}</a></li><li><a href="{rel}{lang}/history.html">{HISTORY[lang]['nav']}</a></li><li><a href="{rel}{lang}/pipeline.html">{GUIDES['pipeline'][lang]['nav']}</a></li><li><a href="{rel}{lang}/archive.html">{GUIDES['archive'][lang]['nav']}</a></li></ul></div>
  <div><h4>{t['foot_repo']}</h4><ul><li><a href="{REPO_URL}">GitHub ↗</a></li>{links}</ul></div>
  <p class="fine">{t['foot_fine'].format(date=SNAPSHOT_DATE)}</p>
</div></footer>
{scripts}</body>
</html>
'''


def card(it, rel, lang):
    t = T[lang]
    pic = (f'<img src="{rel}assets/img/{e(it["picture"])}" alt="" loading="lazy">' if it['picture'] else
           f'<div class="ph"><img src="{rel}assets/brand/symbol_green.svg" alt=""></div>')
    tags = []
    if it['trl']:
        tags.append(f'<span class="tag brand">TRL {e(it["trl"])}</span>')
    if it['country']:
        tags.append(f'<span class="tag">{flag(it["cc"])} {e(it["country"])}</span>')
    if it['contribution'] == 'ai':
        tags.append(f'<span class="tag ai">{e(t["contrib"]["ai"])}</span>')
    if it['translation'] == 'automatic':
        tags.append(f'<span class="tag mt">{e(t["origin"]["automatic"])}</span>')
    if it['edited']:
        tags.insert(0, f'<span class="tag ee">{e(t["ee_tag"])}</span>')
    return (f'<a class="card" href="{rel}{lang}/opportunities/{e(it["slug"])}.html" data-card '
            f'data-text="{e(it["text"])}" data-country="{e(it["cc"])}" data-source="{e(it["source"])}" '
            f'data-trl="{e(it["trl"])}" data-sdgs="{e("|".join(it["sdgs"]))}">'
            f'<div class="pic">{pic}</div><div class="body"><h3>{sci(e(it["title"]))}</h3>'
            f'<span class="sp">{species_html(it["species"])}</span><div class="meta">{"".join(tags)}</div></div></a>')


# --- Pages ----------------------------------------------------------------------
def build_home(lang, items):
    t, rel = T[lang], '../'
    countries = {i['cc'] for i in items if i['cc']}
    sdgs = {s for i in items for s in i['sdgs']}
    latest = sorted(items, key=lambda i: (i['picture'] is not None, i['date']), reverse=True)[:8]
    n_edited = sum(1 for i in items if i['edited'])
    split = (f'<small class="split">{e(t["stat_split"].format(p=len(items) - n_edited, x=n_edited))}</small>'
             if n_edited else '')
    phases = ''.join(f'<li><span class="when">{e(w)}</span><h3>{e(h)}</h3><p>{d.format(blog=BLOG_ARCHIVE)}</p></li>'
                     for w, h, d in t['phases'])
    tiles = ''.join(f'<a class="tile" href="{REPO_URL}/tree/{BRANCH}/{path}"><span class="ico" aria-hidden="true">{i + 1}</span>'
                    f'<h3>{e(name)}</h3><p>{e(d)}</p><code>{e(path)}</code></a>'
                    for i, (name, d, path) in enumerate(t['kept']))
    body = f'''
<section class="hero" style="background-image:url('{rel}assets/brand/landing.webp')"><div class="wrap">
  <span class="eyebrow">{e(t['hero_eyebrow'])}</span>
  <h1>{e(t['hero_title'])}</h1>
  <p class="lead">{e(t['hero_lead'])}</p>
  <div class="actions"><a class="btn btn-primary" href="opportunities/">{e(t['cta_catalog'])} →</a><a class="btn btn-ghost" href="{REPO_URL}">{e(t['cta_repo'])} ↗</a></div>
</div></section>
<div class="wrap"><div class="stats">
  <div class="stat"><b>{len(items)}</b><span>{e(t['stat_opps'])}</span>{split}</div>
  <div class="stat"><b>{len(countries)}</b><span>{e(t['stat_countries'])}</span></div>
  <div class="stat"><b>{len(sdgs)}</b><span>{e(t['stat_sdgs'])}</span></div>
  <div class="stat"><b>3</b><span>{e(t['stat_langs'])}</span></div>
</div></div>
<section class="block"><div class="wrap">
  <div class="section-head"><div><h2>{e(t['latest_title'])}</h2><p>{e(t['latest_lead'])}</p></div>
  <a class="btn btn-outline" href="opportunities/">{e(t['see_all'].format(n=len(items)))} →</a></div>
  <div class="grid">{''.join(card(i, rel, lang) for i in latest)}</div>
</div></section>
<section class="block" id="about"><div class="wrap two-col">
  <div><span class="eyebrow">{e(t['about_eyebrow'])}</span><h2>{e(t['about_title'])}</h2>
    <blockquote class="quote">{e(ABOUT_QUOTE[lang])}<cite>— {e(t['about_quote_cite'])}</cite></blockquote>
    <p>{e(t['about_closure'])}</p>
    <a class="btn btn-outline" href="history.html">{e(t['history_link'])} →</a></div>
  <ol class="timeline">{phases}</ol>
</div></section>
<section class="block"><div class="wrap">
  <div class="section-head"><div><h2>{e(t['kept_title'])}</h2><p>{e(t['kept_lead'])}</p></div></div>
  <div class="tiles">{tiles}</div>
  <p class="note" style="margin-top:20px">{t['mt_note']}</p>
</div></section>
<section class="block"><div class="wrap">
  <span class="eyebrow">{e(t['partners_title'])}</span>
  <div class="partners"><img class="idb" src="{rel}assets/brand/idb-logo-2026.webp" alt="{e(t['idb'])}" height="44"><img src="{rel}assets/brand/usfq-logo.svg" alt="{e(t['usfq'])}" height="44"></div>
</div></section>'''
    return page(lang, rel, t['title_home'], t['desc_home'], body, {l: f'{l}/' for l in LANGS})


def build_catalog(lang, items):
    t, rel = T[lang], '../../'
    items = sorted(items, key=lambda i: i['date'], reverse=True)  # most recent expert decision first
    n_edited = sum(1 for i in items if i['edited'])
    ee_note = f'<p class="note ee" style="margin:0 0 18px">{t["ee_catalog_note"].format(n=n_edited)}</p>' if n_edited else ''

    def options(pairs):
        return f'<option value="">{e(t["f_all"])}</option>' + ''.join(
            f'<option value="{e(v)}">{e(lbl)}</option>' for v, lbl in sorted(set(pairs), key=lambda x: norm(x[1])))

    countries = options((i['cc'], f'{flag(i["cc"])} {i["country"]}') for i in items if i['cc'])
    sources = options((i['source'], i['source']) for i in items if i['source'])
    trls = options((i['trl'], f'TRL {i["trl"]}') for i in items if i['trl'])
    sdgs = options((s, s) for i in items for s in i['sdgs'])
    body = f'''
<div class="wrap">
  <div class="page-head"><span class="eyebrow">Transformar.bio</span><h1>{e(t['catalog_title'])}</h1><p>{e(t['catalog_lead'])}</p></div>
  <form class="filters" id="filters" role="search">
    <label>{e(t['f_search'])}<input type="search" name="q" placeholder="{e(t['f_search_ph'])}" autocomplete="off"></label>
    <label>{e(t['f_country'])}<select name="country">{countries}</select></label>
    <label>{e(t['f_source'])}<select name="source">{sources}</select></label>
    <label>{e(t['f_trl'])}<select name="trl">{trls}</select></label>
    <label>{e(t['f_sdg'])}<select name="sdg">{sdgs}</select></label>
  </form>
  {ee_note}<p class="count" id="count" aria-live="polite" data-template="{e(t['count'])}">{e(t['count'].format(n=len(items), total=len(items)))}</p>
  <div class="grid">{''.join(card(i, rel, lang) for i in items)}</div>
  <p class="empty" id="empty" hidden>{e(t['empty'])}</p>
</div>'''
    return page(lang, rel, t['title_catalog'], t['catalog_lead'], body,
                {l: f'{l}/opportunities/' for l in LANGS}, current='catalog',
                scripts=f'<script src="{rel}assets/catalog.js" defer></script>\n')


def value_html(k, v, lang):
    t = T[lang]
    if isinstance(v, bool):
        return f'<span class="yn {"yes" if v else "no"}">{t["yes"] if v else t["no"]}</span>'
    if isinstance(v, str) and v.strip().lower() in ('yes', 'no', 'idk'):
        x = v.strip().lower()
        return f'<span class="yn {x}">{t[x]}</span>'
    if isinstance(v, list):
        vals = [str(x).strip() for x in v if not empty(x)]
        if k in LIST_CHIPS:
            return '<div class="chips">' + ''.join(f'<span class="chip">{linkify(x)}</span>' for x in vals) + '</div>'
        return linkify(', '.join(vals))
    return paras(v)


def section(sec, d, lang, n):
    t = T[lang]
    rows = []
    for k, lbl in FIELDS[sec]:
        if k == '_range':
            if not (empty(d.get('min_value')) and empty(d.get('max_value'))):
                rows.append((t['range'], e(f"{num(d.get('min_value'))} {d.get('min_unit') or ''} – {num(d.get('max_value'))} {d.get('max_unit') or ''}".strip())))
        elif k in ('_prod_value', '_econ_value'):
            base = 'production' if k == '_prod_value' else 'economical'
            v = d.get(f'{base}_estimated_value')
            if not empty(v):
                cur = (d.get(f'{base}_estimated_currency') or {}).get('unit') or ''
                rows.append((t[k[1:]], e((f"{num(v)} {cur} / {d[f'{base}_estimated_unit']}" if d.get(f'{base}_estimated_unit') else f"{num(v)} {cur}").strip())))
        elif not empty(d.get(k)):
            rows.append((lbl[lang], value_html(k, d[k], lang)))
    if not rows:
        return ''
    dl = ''.join(f'<dt>{e(a)}</dt><dd>{b}</dd>' for a, b in rows)
    return f'<section class="panel"><h2><span class="n">{n}</span>{e(t["sections"][sec])}</h2><dl class="fields">{dl}</dl></section>'


def build_opportunity(lang, r, slug, versions):
    t, rel = T[lang], '../../'
    p, pv = r['portal'], r['provenance']
    b, tp = p['basic_information'], p['transformation_process']
    it = item(r, slug)
    loc = b.get('location') or {}
    n, trl_desc = trl(b.get('trl_eu'))

    tags = [f'<span class="tag brand">TRL {e(n)}</span>' if n else '',
            f'<span class="tag">{e(t["bc"].get(b.get("biomass_class"), b.get("biomass_class") or ""))}</span>' if b.get('biomass_class') else '',
            f'<span class="tag ai">{e(t["contrib"]["ai"])}</span>' if pv['contribution'] == 'ai' else '',
            f'<span class="tag mt">{e(t["origin"]["automatic"])}</span>' if pv['translation'] == 'automatic' else '']
    edited = pv.get('status') == 'expert-edited'
    if edited:
        tags.insert(0, f'<span class="tag ee">{e(t["ee_tag"])}</span>')
    val = t['ee_validated'].format(date=e(pv['validated_at'])) if edited and pv.get('validated_at') else ''
    banner = f'<p class="note ee">{t["ee_banner"].format(date=e(pv["reviewed_at"]), validated=val)}</p>' if edited else ''
    if pv['translation'] == 'automatic':
        orig = pv['original_language']
        gap = ' style="margin-top:10px"' if banner else ''
        banner += f'<p class="note"{gap}>{t["ee_mt_banner" if edited else "mt_banner"].format(orig=e(t["lang_names"][orig]), href=f"{rel}{orig}/opportunities/{slug}.html")}</p>'
    hero = f'<div class="opp-hero"><img src="{rel}assets/img/{e(it["picture"])}" alt=""></div>' if it['picture'] else ''
    lede = f'<div class="lede">{paras(tp["brief_description"])}</div>' if not empty(tp.get('brief_description')) else ''

    secs = []
    for sec in FIELDS:
        html_ = section(sec, p.get(sec) or {}, lang, len([s for s in secs if s]) + 1)
        if html_:
            secs.append(html_)
    ev = [x for x in (tp.get('evidences') or []) if x and (x.get('evidence_url') or x.get('url_description'))]
    if ev:
        lis = ''
        for x in ev:
            raw = (x.get('url_description') or x.get('evidence_url')).strip()
            url = (x.get('evidence_url') or '').strip()
            yr = f' <span class="yr">({e(x["publishing_year"])})</span>' if x.get('publishing_year') else ''
            if x.get('added_by') == 'expert-review':
                yr += f' <span class="yr">· {e(t["ee_added"])}</span>'
            inner = urls_in(raw)
            if url and inner and raw != url:
                # A description that carries its own addresses: each one is a link (a link cannot
                # hold another), and the evidence address is added if the text does not include it.
                same = lambda a: clean_url(a).rstrip('/').lower() == clean_url(url).rstrip('/').lower()
                extra = '' if any(same(u) for u in inner) else f' · <a href="{e(clean_url(url))}" rel="noopener">{e(url)}</a>'
                lis += f'<li>{linkify(raw).replace(chr(10), "<br>")}{extra}{yr}{evidence_extras(url, lang)}</li>'
            elif url:
                lis += f'<li><a href="{e(clean_url(url))}" rel="noopener">{sci(e(raw))}</a>{yr}{evidence_extras(url, lang)}</li>'
            else:
                lis += f'<li>{linkify(raw)}{yr}</li>'
        secs.append(f'<section class="panel"><h2><span class="n">{len(secs) + 1}</span>{e(t["evidence"])}</h2><ol class="evidence">{lis}</ol></section>')

    notes = [(sec, n_) for sec, n_ in (pv.get('review_notes') or {}).items() if sec in FIELDS and n_] if edited else []
    if notes:
        lis = ''.join(f'<li><strong>{e(t["sections"][sec])}.</strong> {linkify(n_)}</li>' for sec, n_ in notes)
        secs.append(f'<section class="panel ee"><h2><span class="n">{len(secs) + 1}</span>{e(t["ee_notes"])}</h2><ul class="ticks">{lis}</ul></section>')

    sc = p.get('scalability') or {}
    facts = [(t['f_country'], f'{flag(loc.get("short_name"))} {e(loc.get("name"))}' if loc.get('name') else '')]
    facts.append((FIELDS['basic_information'][2][1][lang], e(b.get('source_type') or '')))
    facts.append(('TRL-EU', f'{e(n)} · {e(trl_desc)}' if n else ''))
    if not empty(sc.get('annual_availability')):
        on = months_on(sc['annual_availability'])
        bar = ''.join(f'<span class="{"on" if x else ""}" title="{t["months_long"][i]}">{t["months"][i]}</span>' for i, x in enumerate(on))
        facts.append((t['months_label'], (e(t['all_year']) if all(on) else '') + f'<div class="months" aria-hidden="true">{bar}</div>'
                      + ('' if all(on) else f'<span class="sr-only">{", ".join(m for m, x in zip(t["months_long"], on) if x)}</span>')))
    if sc.get('climate'):
        facts.append(({'en': 'Biome', 'es': 'Bioma', 'pt': 'Bioma'}[lang], e(sc['climate'])))
    if it['sdgs']:
        facts.append((t['f_sdg'], '<div class="chips">' + ''.join(f'<span class="chip">{e(s)}</span>' for s in it['sdgs']) + '</div>'))
    facts_html = ''.join(f'<dt>{e(a)}</dt><dd>{v}</dd>' for a, v in facts if v)

    prov = [(t['original_language'], e(t['lang_names'][pv['original_language']])),
            (t['translation'], e(t['origin'][pv['translation']])),
            (t['contribution'], e(t['contrib'][pv['contribution']]))]
    if pv.get('curated_at'):
        prov.append((t['published'], e(pv['curated_at'][:10])))
    if edited:
        prov = [(t['ee_status'], e(t['ee_status_v']))] + prov + [(t['ee_reviewed'], e(pv['reviewed_at'])),
                                                             (t['ee_rounds'], e(pv.get('curation_rounds') or ''))]
        if pv.get('validated_at'):
            prov.append((t['ee_validated_row'], e(pv['validated_at'])))
    if it['picture'] and os.path.basename((p.get('metadata') or {}).get('picture') or '') in ('', DEFAULT_PICTURE):
        prov.append((t['img_chosen'], e(t['img_chosen_v'])))
    prov_html = ''.join(f'<dt>{e(a)}</dt><dd>{v}</dd>' for a, v in prov)
    others = ' · '.join(f'<a href="{rel}{l}/opportunities/{slug}.html" hreflang="{l}">{e(T[lang]["lang_names"][l])}</a>'
                        for l in LANGS if l != lang and l in versions)
    if edited:
        src = (f'<div class="src"><a href="{REPO_URL}/blob/{BRANCH}/opportunities/expert-edited/{lang}/{slug}.md">{e(t["source_md"])} ↗</a>'
               f'<a href="{REPO_URL}/tree/{BRANCH}/raw/expert-edited/{EDITED_DATE}">{e(t["ee_source_json"])} ↗</a></div>')
    else:
        src = (f'<div class="src"><a href="{REPO_URL}/blob/{BRANCH}/opportunities/{lang}/{slug}.md">{e(t["source_md"])} ↗</a>'
               f'<a href="{REPO_URL}/tree/{BRANCH}/raw/portal-export/{SNAPSHOT_DATE}">{e(t["source_json"])} ↗</a></div>')

    sp = (b.get('producing_species_name') or '').strip()
    body = f'''
<div class="wrap">
  <nav class="crumbs" aria-label="breadcrumb"><a href="../">{e(t['home'])}</a> / <a href="./">{e(t['nav_catalog'])}</a></nav>
  <header class="opp-head">
    <span class="eyebrow">{sci(e(b.get('organic_material_name') or ''))}</span>
    <h1>{sci(e(it['title']))}</h1>
    <div class="sp">{species_html(sp)}{' · ' + flag(loc.get('short_name')) + ' ' + e(loc.get('name')) if loc.get('name') else ''}</div>
    <div class="meta">{''.join(tags)}</div>
  </header>
  {banner}
  <div class="opp" style="margin-top:20px">
    <div>{hero}{lede}{''.join(secs)}</div>
    <aside class="facts">
      <div class="panel"><h2>{e(t['facts'])}</h2><dl>{facts_html}</dl></div>
      <div class="panel"><h2>{e(t['provenance'])}</h2><dl>{prov_html}</dl>
        {f'<p style="margin:14px 0 0">{e(t["read_in"])}: {others}</p>' if others else ''}{src}</div>
    </aside>
  </div>
</div>'''
    desc = (str(tp.get('brief_description') or b.get('brief_biomass_description') or it['title']).strip())[:300]
    return page(lang, rel, f'{it["title"]} — Transformar.bio', desc, body,
                {l: f'{l}/opportunities/{slug}.html' for l in LANGS if l in versions} | {lang: f'{lang}/opportunities/{slug}.html'},
                current='catalog')


def build_history(lang, items, counts):
    h, rel = HISTORY[lang], '../'
    years = Counter(i['curated'][:4] for i in items if i['curated'])
    top = max(years.values()) if years else 1
    vals = {'published': len(items), 'countries': len({i['cc'] for i in items if i['cc']}),
            'accounts': counts.get('User', 0), 'applications': counts.get('CuratorApplication', 0),
            'ratings': counts.get('UserTransformationCrowdSourcingLike', 0),
            'blog': BLOG_ARCHIVE, 'rg3439': RG3439, 'rg4005': RG4005}
    f = lambda s: s.format(**vals)
    problem = ''.join(f'<p>{f(x)}</p>' for x in h['problem'])
    timeline = ''.join(f'<li><span class="when">{e(w)}</span><h3>{e(t_)}</h3><p>{f(d)}</p></li>' for w, t_, d in h['timeline'])
    how = ''.join(f'<div class="step"><span class="ico" aria-hidden="true">{n + 1}</span><h3>{e(a)}</h3><p>{e(b)}</p></div>'
                  for n, (a, b) in enumerate(h['how']))
    stats = [(vals['published'], h['n_published']), (vals['countries'], h['n_countries']),
             (vals['accounts'], h['n_accounts']), (vals['applications'], h['n_applications']),
             (vals['ratings'], h['n_ratings'])]
    stats = ''.join(f'<div class="stat"><b>{v}</b><span>{e(lbl)}</span></div>' for v, lbl in stats if v)
    bars = ''.join(f'<div class="bar"><span class="v">{n}</span><span class="b" style="height:{round(100 * n / top)}%"></span><span class="y">{y}</span></div>'
                   for y, n in sorted(years.items()))
    lessons = ''.join(f'<div class="lesson"><h3>{e(a)}</h3><p>{e(f(b))}</p></div>' for a, b in h['lessons'])
    body = f'''
<div class="wrap">
  <div class="page-head"><span class="eyebrow">{e(h['eyebrow'])}</span><h1>{e(h['h1'])}</h1><p class="lede">{e(h['lead'])}</p></div>
  <section class="block first"><div class="two-col">
    <div><h2>{e(h['problem_h'])}</h2>{problem}</div>
    <blockquote class="quote">{e(ABOUT_QUOTE[lang])}<cite>— {e(T[lang]['about_quote_cite'])}</cite></blockquote>
  </div></section>
  <section class="block"><h2>{e(h['timeline_h'])}</h2><ol class="timeline big">{timeline}</ol></section>
  <section class="block"><h2>{e(h['how_h'])}</h2><div class="steps">{how}</div></section>
  <section class="block"><div class="section-head"><div><h2>{e(h['numbers_h'])}</h2><p>{e(h['numbers_lead'])}</p></div></div>
    <div class="stats static">{stats}</div>
    <figure class="chart"><figcaption>{e(h['per_year'])}</figcaption><div class="bars">{bars}</div></figure>
  </section>
  <section class="block"><h2>{e(h['lessons_h'])}</h2><div class="lessons">{lessons}</div></section>
  <section class="block"><h2>{e(h['credits_h'])}</h2>
    <div class="credits"><p>{h['credits']}</p>
    <div class="partners"><img class="idb" src="{rel}assets/brand/idb-logo-2026.webp" alt="{e(T[lang]['idb'])}" height="44"><img src="{rel}assets/brand/usfq-logo.svg" alt="{e(T[lang]['usfq'])}" height="44"></div></div>
    <div class="actions"><a class="btn btn-primary" href="opportunities/">{e(h['cta'])} →</a></div>
  </section>
</div>'''
    return page(lang, rel, h['title'], h['desc'], body, {l: f'{l}/history.html' for l in LANGS}, current='history')


def curation_stats(by_id, counts):
    """Figures of the curation process, from the snapshot (original-language records)."""
    import datetime as dt
    import statistics
    orig = [next(r for r in v.values() if r['provenance']['translation'] == 'original') for v in by_id.values()]
    rounds = Counter(r['provenance'].get('curation_rounds') or 1 for r in orig)
    days = [(dt.datetime.fromisoformat(r['provenance']['curated_at']) - dt.datetime.fromisoformat(r['portal']['created_at'])).days
            for r in orig if r['provenance'].get('curated_at') and r['portal'].get('created_at')]
    trls = Counter(trl(r['portal']['basic_information'].get('trl_eu'))[0] for r in orig)
    ev = [len(r['portal']['transformation_process'].get('evidences') or []) for r in orig]
    return {'published': len(orig), 'first_round': rounds.get(1, 0), 'changes': len(orig) - rounds.get(1, 0),
            'rounds': counts.get('TransformationOBJCuration', sum(k * v for k, v in rounds.items())),
            'max_rounds': max(rounds), 'median_days': round(statistics.median(days)) if days else 0,
            'applications': counts.get('CuratorApplication', 0), 'min_evidence': min(ev) if ev else 0,
            'median_evidence': round(statistics.median(ev)) if ev else 0,
            'repo': REPO_URL, 'rounds_dist': sorted(rounds.items()), 'trl_dist': sorted((k, v) for k, v in trls.items() if k)}


def bars_html(pairs, label=lambda k: k):
    top = max((v for _, v in pairs), default=1)
    return ''.join(f'<div class="bar"><span class="v">{v}</span><span class="b" style="height:{round(100 * v / top)}%"></span>'
                   f'<span class="y">{e(label(k))}</span></div>' for k, v in pairs)


def build_methodology(lang, st):
    m, rel = METHOD[lang], '../'
    f = lambda x: x.format(**st)
    principles = ''.join(f'<div class="lesson"><h3>{e(a)}</h3><p>{f(b)}</p></div>' for a, b in m['principles'])
    sections = ''.join(f'<div class="step"><span class="ico" aria-hidden="true">{n + 1}</span><h3>{e(a)}</h3><p>{e(b)}</p></div>'
                       for n, (a, b) in enumerate(m['sections']))
    flow = ''.join(f'<li><span class="when">{e(code)}</span><h3>{e(a)}</h3><p>{f(b)}</p></li>' for code, a, b in m['workflow'])
    curator = ''.join(f'<li>{f(x)}</li>' for x in m['curator_rules'])
    stats = [(st['first_round'], m['n_first_round']), (st['changes'], m['n_changes']), (st['rounds'], m['n_rounds']),
             (st['median_days'], m['n_days']), (st['applications'], m['n_applications'])]
    stats = ''.join(f'<div class="stat"><b>{v}</b><span>{e(lbl)}</span></div>' for v, lbl in stats)
    rounds_chart = bars_html(st['rounds_dist'], lambda k: m['round_label'].format(n=k))
    trl_chart = bars_html(st['trl_dist'], lambda k: f'TRL {k}')
    ai = ''.join(f'<p>{f(x)}</p>' for x in m['ai_intro'])
    ai_criteria = ''.join(f'<li>{f(x)}</li>' for x in m['ai_criteria'])
    ai_findings = ''.join(f'<div class="lesson"><h3>{e(a)}</h3><p>{f(b)}</p></div>' for a, b in m['ai_findings'])
    limits = ''.join(f'<li>{f(x)}</li>' for x in m['limits'])
    refs = ''.join(f'<li>{r}</li>' for r in REFERENCES)
    body = f'''
<div class="wrap">
  <div class="page-head"><span class="eyebrow">{e(m['eyebrow'])}</span><h1>{e(m['h1'])}</h1><p class="lede">{e(f(m['lead']))}</p></div>
  <section class="block first"><h2>{e(m['principles_h'])}</h2><div class="lessons">{principles}</div></section>
  <section class="block"><div class="section-head"><div><h2>{e(m['sections_h'])}</h2><p>{e(m['sections_lead'])}</p></div></div>
    <div class="steps six">{sections}</div></section>
  <section class="block"><div class="two-col">
    <div><h2>{e(m['workflow_h'])}</h2><ol class="timeline">{flow}</ol></div>
    <div class="panel"><h2>{e(m['curator_h'])}</h2><ul class="ticks">{curator}</ul></div>
  </div></section>
  <section class="block"><div class="section-head"><div><h2>{e(m['numbers_h'])}</h2><p>{e(m['numbers_lead'])}</p></div></div>
    <div class="stats static">{stats}</div>
    <div class="charts">
      <figure class="chart"><figcaption>{e(m['rounds_chart'])}</figcaption><div class="bars">{rounds_chart}</div></figure>
      <figure class="chart"><figcaption>{e(m['trl_chart'])}</figcaption><div class="bars">{trl_chart}</div></figure>
    </div></section>
  <section class="block"><h2>{e(m['ai_h'])}</h2><div class="two-col">
    <div>{ai}<p><a class="btn btn-outline" href="pipeline.html">{e(GUIDES['pipeline'][lang]['h1'])} →</a></p></div><div class="panel"><h2>{e(m['ai_criteria_h'])}</h2><ul class="ticks">{ai_criteria}</ul></div></div>
    <div class="lessons" style="margin-top:18px">{ai_findings}</div></section>
  <section class="block"><div class="two-col">
    <div><h2>{e(m['limits_h'])}</h2><ul class="ticks">{limits}</ul></div>
    <div><h2>{e(m['refs_h'])}</h2><ol class="refs">{refs}</ol></div>
  </div>
  <div class="actions"><a class="btn btn-primary" href="opportunities/">{e(HISTORY[lang]['cta'])} →</a></div></section>
</div>'''
    return page(lang, rel, m['title'], m['desc'], body, {l: f'{l}/methodology.html' for l in LANGS}, current='methodology')


def render_blocks(blocks, fmt):
    """Generic page body: a list of (kind, ...) blocks. Text may contain HTML and {placeholders}."""
    out, open_section = [], False
    for b in blocks:
        kind = b[0]
        if kind == 'h2':
            if open_section:
                out.append('</section>')
            out.append(f'<section class="block"><h2 id="{e(b[2]) if len(b) > 2 else ""}">{e(b[1])}</h2>')
            open_section = True
        elif kind == 'p':
            out.append(f'<p class="prose">{fmt(b[1])}</p>')
        elif kind == 'cards':
            out.append('<div class="lessons">' + ''.join(f'<div class="lesson"><h3>{e(t)}</h3><p>{fmt(x)}</p></div>' for t, x in b[1]) + '</div>')
        elif kind == 'steps':
            out.append('<div class="steps six">' + ''.join(
                f'<div class="step"><span class="ico" aria-hidden="true">{n + 1}</span><h3>{e(t)}</h3><p>{fmt(x)}</p></div>'
                for n, (t, x) in enumerate(b[1])) + '</div>')
        elif kind == 'flow':
            out.append('<ol class="timeline big">' + ''.join(
                f'<li><span class="when">{e(c)}</span><h3>{e(t)}</h3><p>{fmt(x)}</p></li>' for c, t, x in b[1]) + '</ol>')
        elif kind == 'list':
            out.append('<ul class="ticks">' + ''.join(f'<li>{fmt(x)}</li>' for x in b[1]) + '</ul>')
        elif kind == 'table':
            head = ''.join(f'<th>{e(h)}</th>' for h in b[1])
            rows = ''.join('<tr>' + ''.join(f'<td>{fmt(c)}</td>' for c in r) + '</tr>' for r in b[2])
            out.append(f'<div class="table-wrap"><table class="doc"><thead><tr>{head}</tr></thead><tbody>{rows}</tbody></table></div>')
        elif kind == 'code':
            cap = f'<figcaption>{fmt(b[1])}</figcaption>' if b[1] else ''
            out.append(f'<figure class="code">{cap}<pre><code>{e(b[2])}</code></pre></figure>')
        elif kind == 'codef':  # code block with {placeholders}
            cap = f'<figcaption>{fmt(b[1])}</figcaption>' if b[1] else ''
            out.append(f'<figure class="code">{cap}<pre><code>{e(fmt(b[2]))}</code></pre></figure>')
        elif kind == 'note':
            out.append(f'<p class="note">{fmt(b[1])}</p>')
        elif kind == 'cols':
            out.append('<div class="two-col"><div>' + render_blocks(b[1], fmt) + '</div><div>' + render_blocks(b[2], fmt) + '</div></div>')
    if open_section:
        out.append('</section>')
    return '\n'.join(out)


def build_guide(key, lang, values):
    g, rel = GUIDES[key][lang], '../'
    fmt = lambda x: x.format(**values)
    body = (f'<div class="wrap"><div class="page-head"><span class="eyebrow">{e(g["eyebrow"])}</span><h1>{e(g["h1"])}</h1>'
            f'<p class="lede">{e(fmt(g["lead"]))}</p></div>{render_blocks(g["blocks"], fmt)}'
            f'<div class="actions" style="margin-top:28px"><a class="btn btn-primary" href="{REPO_URL}">{e(T[lang]["cta_repo"])} ↗</a>'
            f'<a class="btn btn-outline" href="opportunities/">{e(T[lang]["cta_catalog"])} →</a></div></div>')
    return page(lang, rel, g['title'], g['desc'], body, {l: f'{l}/{key}.html' for l in LANGS}, current=key)


def build_root():
    """Root: send each visitor to their language (English by default)."""
    links = ' · '.join(f'<a href="{l}/" hreflang="{l}">{T[l]["lang_name"]}</a>' for l in LANGS)
    return f'''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Transformar.bio — Archive</title>
<meta name="description" content="{e(T['en']['desc_home'])}">
<link rel="icon" type="image/png" sizes="32x32" href="assets/brand/favicon-32x32.png">
<script>
(function () {{
  var l = ((navigator.languages && navigator.languages[0]) || navigator.language || 'en').slice(0, 2).toLowerCase();
  location.replace((l === 'es' || l === 'pt' ? l : 'en') + '/' + location.hash);
}})();
</script>
<style>body{{font:16px/1.6 system-ui,sans-serif;background:#0f2a1f;color:#d9efe5;display:grid;place-items:center;min-height:100vh;margin:0}}a{{color:#00ce7c}}</style>
</head><body><p><img src="assets/brand/imagotype_white.svg" alt="Transformar" width="152" height="30"><br><br>{links}</p></body></html>
'''


def build_404(slugs):
    """GitHub Pages serves this page for any unknown path. Old portal routes
    (/transformation/<id>, /explore, /about…) are redirected to their archived
    equivalent; the rest see a message. Works at the domain root and under
    /<repository>/ on github.io."""
    mapping = json.dumps({str(k): v for k, v in sorted(slugs.items())})
    msgs = {l: {'t': T[l]['nf_title'], 'p': T[l]['nf_text'], 'r': T[l]['nf_redirect'], 'c': T[l]['nav_catalog'], 'h': T[l]['home']} for l in LANGS}
    return f'''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Transformar.bio — Archive</title><meta name="robots" content="noindex">
<style>
body{{margin:0;font:16px/1.6 system-ui,-apple-system,"Segoe UI",sans-serif;background:#0f2a1f;color:#d9efe5;min-height:100vh;display:grid;place-items:center;padding:24px}}
main{{max-width:34em}} h1{{color:#fff;font-size:1.8rem;margin:.6em 0 .3em}} a{{color:#00ce7c;font-weight:700}} .links a{{margin-right:18px}}
</style></head>
<body><main><img id="logo" alt="Transformar" width="152" height="30"><h1 id="t"></h1><p id="p"></p><p class="links" id="l"></p></main>
<script>
(function () {{
  var SLUGS = {mapping}, MSG = {json.dumps(msgs, ensure_ascii=False)};
  var path = location.pathname, base = '/';
  if (/\\.github\\.io$/.test(location.hostname)) {{ base = '/' + path.split('/')[1] + '/'; }}
  var rest = path.slice(base.length).replace(/\\/+$/, '');
  var nav = ((navigator.languages && navigator.languages[0]) || navigator.language || 'en').slice(0, 2).toLowerCase();
  var lang = /^(en|es|pt)\\b/.test(rest) ? rest.slice(0, 2) : (nav === 'es' || nav === 'pt' ? nav : 'en');
  var m = rest.match(/^transformation\\/(\\d+)/), target = null;
  if (m && SLUGS[m[1]]) target = lang + '/opportunities/' + SLUGS[m[1]] + '.html';
  else if (/^(explore|transformation)/.test(rest)) target = lang + '/opportunities/';
  else if (/^about/.test(rest)) target = lang + '/history.html';
  else if (/^(login|signup|user|my-contributions|settings|awaiting-curation|become-curator|admin|forgot-password|resend-verification|terms-and-conditions)/.test(rest)) target = lang + '/';
  var M = MSG[lang];
  document.documentElement.lang = lang;
  document.getElementById('logo').src = base + 'assets/brand/imagotype_white.svg';
  document.getElementById('t').textContent = target ? 'Transformar.bio' : M.t;
  document.getElementById('p').textContent = target ? M.r : M.p;
  document.getElementById('l').innerHTML = '<a href="' + base + lang + '/opportunities/">' + M.c + '</a><a href="' + base + lang + '/">' + M.h + '</a>';
  if (target) location.replace(base + target);
}})();
</script></body></html>
'''


def copy_images(snap, out):
    os.makedirs(out, exist_ok=True)
    src = os.path.join(snap, 'img')
    try:
        from PIL import Image
    except ImportError:
        Image = None

    def put(path, f):
        if Image:
            with Image.open(path) as im:
                im = im.convert('RGB')
                im.thumbnail((1600, 1600))
                im.save(os.path.join(out, f), 'JPEG', quality=80, optimize=True, progressive=True)
        else:
            shutil.copy2(path, os.path.join(out, f))

    for f in sorted(os.listdir(src)):
        if f == DEFAULT_PICTURE or not f.lower().endswith(('.jpg', '.jpeg', '.png', '.webp')):
            continue
        put(os.path.join(src, f), f)
    # Images chosen at closure for the opportunities that only had the generic one
    for f in sorted(set(CHOSEN.values())):
        if not os.path.exists(os.path.join(out, f)):
            put(os.path.join(PORTAL_IMAGES, f), f)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as fh:
        fh.write(text)


def main():
    global SNAPSHOT_DATE, EDITED_DATE
    snap, SNAPSHOT_DATE, by_id, slugs = load()
    ee_snap, EDITED_DATE, ee_by_id, ee_slugs = load_edited(by_id)
    if os.path.isdir(OUT):
        shutil.rmtree(OUT)
    shutil.copytree(os.path.join(SITE, 'static'), os.path.join(OUT, 'assets'))
    copy_images(snap, os.path.join(OUT, 'assets', 'img'))
    if ee_snap:
        copy_images(ee_snap, os.path.join(OUT, 'assets', 'img'))
    counts = {}
    rc = os.path.join(ROOT, 'data', 'row-counts.csv')
    if os.path.exists(rc):
        with open(rc, encoding='utf-8') as fh:
            counts = {r['table']: int(r['rows']) for r in csv.DictReader(fh)}
    pages = 0
    for lang in LANGS:
        items = [item(v[lang], slugs[i]) for i, v in by_id.items() if lang in v]
        ee_items = [item(v[lang], ee_slugs[i]) for i, v in ee_by_id.items() if lang in v]
        # Every opportunity in the archive was curated by experts: the home page and the
        # catalogue count and list the published ones and the expert-edited ones (labelled).
        # History and methodology describe the portal, so they count the published ones only.
        write(os.path.join(OUT, lang, 'index.html'), build_home(lang, items + ee_items))
        write(os.path.join(OUT, lang, 'opportunities', 'index.html'), build_catalog(lang, items + ee_items))
        write(os.path.join(OUT, lang, 'history.html'), build_history(lang, items, counts))
        write(os.path.join(OUT, lang, 'methodology.html'), build_methodology(lang, curation_stats(by_id, counts)))
        values = {'repo': REPO_URL, 'branch': BRANCH, 'published': len(by_id), 'snapshot': SNAPSHOT_DATE,
                  'catalogued': len(by_id) + len(ee_by_id),
                  'site_root': '../'}
        for key in GUIDES:
            write(os.path.join(OUT, lang, f'{key}.html'), build_guide(key, lang, values))
        for i, v in by_id.items():
            if lang in v:
                write(os.path.join(OUT, lang, 'opportunities', f'{slugs[i]}.html'), build_opportunity(lang, v[lang], slugs[i], v))
                pages += 1
        for i, v in ee_by_id.items():
            if lang in v:
                write(os.path.join(OUT, lang, 'opportunities', f'{ee_slugs[i]}.html'), build_opportunity(lang, v[lang], ee_slugs[i], v))
    write(os.path.join(OUT, 'index.html'), build_root())
    write(os.path.join(OUT, '404.html'), build_404(slugs))
    write(os.path.join(OUT, '.nojekyll'), '')
    print(f'✓ site/_site/ — {len(by_id)} opportunities × {len(LANGS)} languages = {pages} pages, '
          f'snapshot {SNAPSHOT_DATE}'
          + (f'; + {len(ee_by_id)} expert-edited (not published in the portal), {EDITED_DATE}' if ee_by_id else '')
          + f'; repository links → {REPO_URL} ({REPO_FROM})')


SNAPSHOT_DATE = ''
EDITED_DATE = ''
if __name__ == '__main__':
    main()
