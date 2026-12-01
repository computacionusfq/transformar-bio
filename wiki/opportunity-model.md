---
title: "Modelo de oportunidad"
type: concept
summary: "Qué es una oportunidad de transformación de biomasa: sus seis secciones, sus catálogos y cómo se representa en la base, en el JSON exportado y en Markdown."
sources:
  - md/phase-1/faqs-espanol.md
  - md/phase-1/anexo-11-registro-de-campos.md
  - md/phase-1/anexo-9-cacao-example.md
  - md/phase-1/es-guia-de-calidad-de-datos-2503.md
  - md/phase-2/template-de-evaluacion.md
  - data/data-dictionary.md
  - data/README.md
  - data/row-counts.csv
  - raw/README.md
  - raw/portal-export/2026-10-15/export-info.json
  - opportunities/README.md
  - opportunities/index.csv
  - CLAUDE.md
  - code/portal/README.md
  - log.md
updated: 2026-11-20
---

# Modelo de oportunidad

Una **oportunidad** es la unidad de contenido de transformar.bio: la descripción
estructurada de cómo una biomasa concreta —una especie y el material orgánico que se
aprovecha de ella— se transforma, mediante un proceso respaldado por evidencia
documental, en uno o varios productos o servicios con valor comercial, en un país y
con un nivel de madurez tecnológica (TRL) declarado. Se redactaba en un formulario de
seis secciones —biomasa, proceso de transformación, escalabilidad, sostenibilidad,
mercado y regulaciones— cuyos campos cerrados remiten a catálogos traducidos a tres
idiomas. El mismo modelo aparece en tres formas en este acervo: las tablas de la base
de datos, la exportación JSON del portal y las páginas Markdown del corpus.

## Las seis secciones

Cada oportunidad trata **una sola biomasa principal y un solo proceso**; si
intervenían otras biomasas, se describían en el texto de la biomasa
([preguntas frecuentes](../md/phase-1/faqs-espanol.md),
[registro de campos](../md/phase-1/anexo-11-registro-de-campos.md)). El formulario
del portal nombraba las secciones como pestañas; algunos documentos usan otros
títulos para las tres últimas («Desarrollo sostenible», «Rentabilidad y análisis de
mercado», «Otras consideraciones»).

| Sección | Tabla | Campos principales |
|---|---|---|
| 1. Información básica de la biomasa | `BasicInformation` | Nombre científico de la especie productora, nombres comunes, material orgánico, clase de biomasa (N natural, R residual, P producida), tipo, clase y subclase de fuente, país, TRL, descripción breve, usos actuales e impacto negativo actual |
| 2. Proceso de transformación | `TransformationProcess` | Descripción breve, tecnologías, productos o servicios, aplicaciones industriales, contaminantes asociados; patentes, licencias y libre acceso (sí · no · no se sabe); evidencia documental (`DocumentaryEvidence`: enlace, referencia y año) |
| 3. Escalabilidad | `Scalability` | Escalabilidad técnica, logística y económica (sí · no · no se sabe) con sus retos; equipos, insumos y capacidades necesarios; volumen mínimo y máximo con su unidad; disponibilidad anual; bioma |
| 4. Sostenibilidad | `Sustainability` | Contribución a la preservación de la especie y a la economía circular; si cierra una brecha del ciclo productivo, sustituye materiales fósiles o reduce gases de efecto invernadero; ODS (`SustainabilityDevelopmentGoal`) |
| 5. Mercado | `Market` | Análisis de mercado y de estructura de costos, valor estimado de producción y valor económico con moneda y unidad, empresas referentes en la región, donantes e instituciones de financiamiento |
| 6. Regulaciones | `Regulations` | Papel de los pueblos indígenas, permisos de acceso al recurso, normativa, certificaciones, riesgos y estándares de calidad, gestión de residuos |

Los campos de lista (nombres comunes, tecnologías, productos…) son arreglos de texto.
Los cuantitativos son los que declaró quien contribuyó; la curación no los recalculaba
([Metodología de curación](curation-methodology.md)). El
[ejemplo del cacao](../md/phase-1/anexo-9-cacao-example.md) de la Fase 1 (cáscara de
cacao → nanocelulosa) muestra el formulario en su etapa de diseño, con observaciones
sobre cada campo.

### Disponibilidad anual

`Scalability.annual_availability` indica los meses del año en que hay biomasa. No es
un número de días sino un **campo de 12 bits**, uno por mes, con enero en el bit más
significativo: `4095` (todos los bits a 1) es todo el año y `1920`
(`011110000000` en binario) es de febrero a mayo. La interpretación procede de
`utils/bitfield.js` del frontend; las páginas del corpus la muestran como
«Meses de disponibilidad» desde la corrección registrada en la [bitácora](../log.md).

## Catálogos

Los campos cerrados apuntan a catálogos con **una fila por término y por idioma**
(1 inglés, 2 español, 3 portugués), que los administradores podían ampliar desde el
portal ([diccionario de datos](../data/data-dictionary.md)).

| Catálogo | Tabla | Términos | Contenido |
|---|---|---:|---|
| Tipo de fuente | `SourceType` | 12 | Cultivos agrícolas, residuos agrícolas, residuos animales, animales, cultivos forestales, residuos forestales, residuos industriales, marina, microorganismo, residuos sólidos urbanos, plantas, aguas residuales |
| Clase de fuente | `SourceClass` | 38 | Capítulos del Sistema Armonizado de designación y codificación de mercancías (p. ej. «Cacao y preparados de cacao») |
| Subclase de fuente | `SourceSubClass` | 124 | Parte o producto concreto (p. ej. «Cáscaras», «Hoja», «Hongos») |
| Madurez tecnológica | `TechnologyReadinessLevel` | 5 | TRL 5 a 9 de la escala de la Unión Europea; las etiquetas del portal escriben «TLR» |
| Bioma | `Climate` | 15 | Biomas terrestres (bosque tropical/subtropical, sabana, tierras de cultivo…) y «Desconocido» |
| Moneda | `Currency` | 36 | Nombre y código ISO 4217 |
| ODS | `SustainableDevelopmentGoal` | 17 | Los Objetivos de Desarrollo Sostenible de la Agenda 2030 |
| País | `Location` | 250 | Nombre y código ISO 3166-1 alfa-2 |
| Idioma | `Language` | 3 | Inglés (por defecto), español y portugués |

La clase de biomasa no es un catálogo sino un código de una letra en
`BasicInformation.biomass_class`.

## En la base de datos

`Transformation` tiene una fila por oportunidad publicada (19). Cada una de las seis
tablas de sección tiene **una fila por oportunidad y por idioma** (57 = 19 × 3), y
`TransformationLanguage` indica cuál de los tres idiomas es el original; los otros dos
son traducción automática del portal, sin revisión. La contribución de la que nace la
oportunidad se guarda en `UserTransformationOBJ` como un único JSON con las seis
secciones como claves, en su idioma original, junto con su estado editorial.

Quince vistas resuelven las claves a texto para la API. La principal,
`PublishedTransformation`, devuelve cada oportunidad publicada, por idioma, como un
JSON con sus seis secciones: es lo que servía el portal y la fuente de la exportación
([`data/README.md`](../data/README.md)). El respaldo íntegro de esa base, con datos
personales, no forma parte del repositorio; aquí está la versión anonimizada.

## En la exportación JSON

La instantánea de `raw/portal-export/2026-10-15/` es inmutable
([`raw/README.md`](../raw/README.md)). Contiene:

- `published-transformations.json`: 57 registros, uno por oportunidad e idioma, con
  `id_transformation`, `language`, `portal` (el JSON de la vista, tal cual) y
  `provenance` (idioma original, traducción `original` o `automatic`, contribución
  `human` o `ai`, rol de quien contribuyó, fecha de publicación tras la curación y
  número de rondas).
- `export-info.json`: fecha, origen y conteos de la instantánea
  ([ver](../raw/portal-export/2026-10-15/export-info.json)).
- `img/`: las imágenes que servía el dominio del portal, y `SHA256SUMS`.

## En el corpus Markdown

`opportunities/build.py` genera desde la instantánea una página por oportunidad y por
idioma en `opportunities/{en,es,pt}/`, con el nombre
`<id con tres dígitos>-<material>-<producto>.md`, igual en los tres idiomas
([`opportunities/README.md`](../opportunities/README.md)). Cada página empieza con un
front-matter YAML cuya especificación está en [`CLAUDE.md`](../CLAUDE.md): `id`,
`slug`, `title`, `language`, `original_language`, `translation`, `contribution`,
`contributor_role`, la biomasa (`species`, `common_names`, `organic_material`,
`biomass_class`, `source_type`, `source_class`, `source_sub_class`), la ubicación
(`country`, `country_code`), `trl_eu`, la transformación (`products_or_services`,
`developed_technologies`, `industrial_applications`), `sdgs`, `created_at`,
`curated_at`, `image`, `source` y `generated_by`. Los campos vacíos se omiten.

Siguen las seis secciones como tablas, la evidencia documental (con DOI y copia
archivada cuando existen), los enlaces a los otros idiomas y la procedencia. Las
versiones traducidas llevan `translation: "automatic"` y un aviso; los nombres
científicos, de empresas y de financiadores se toman siempre del original.
[`index.csv`](../opportunities/index.csv) resume una fila por oportunidad.

## Ejemplos

- [Cáscara de cacao → ácido fórmico y ácido acético](../opportunities/es/078-cocoa-husk-formic-acid.md):
  biomasa residual de Ecuador, TRL 7, original en inglés; curada en tres rondas.
- [*Mauritia flexuosa* → hilos y tejidos ecológicos](../opportunities/es/166-mauritia-flexuosa-ecological-yarns-and.md):
  biomasa natural de Perú, TRL 8, publicada en la primera ronda.
- [Biomasa fúngica → paquete de transferencia tecnológica](../opportunities/es/211-fungal-biomass-technology-transfer.md):
  una de las dos escritas originalmente en español (Colombia, TRL 6), con
  disponibilidad en enero, junio y diciembre.

## El corpus al cierre

Las 19 oportunidades se reparten entre 8 países (9 de Ecuador y 4 de Perú), 9 de
biomasa residual, 9 natural y 1 producida, y entre TRL 5 (4), 6 (4), 7 (6), 8 (3) y
9 (2). Los tipos de fuente más frecuentes son residuos agrícolas (8) y cultivos
agrícolas (5). Todas fueron contribuidas por personas.

A ellas se suman las 3 contribuciones con edición experta, no publicadas en el portal
([`opportunities/expert-edited/`](../opportunities/expert-edited/index.csv)): dos de Perú y
una de Ecuador, de TRL 5 (2) y 6 (1), también contribuidas por personas. Con ellas, el
catálogo del archivo reúne 22 oportunidades curadas, sin nuevos países.

## Fuentes

- [Preguntas frecuentes de la plataforma](../md/phase-1/faqs-espanol.md)
- [Anexo 11. Registro de campos](../md/phase-1/anexo-11-registro-de-campos.md) y [Anexo 9. Ejemplo del cacao](../md/phase-1/anexo-9-cacao-example.md)
- [Guía de calidad de datos](../md/phase-1/es-guia-de-calidad-de-datos-2503.md)
- [Plantilla de evaluación de la Fase 2](../md/phase-2/template-de-evaluacion.md)
- [Diccionario de datos](../data/data-dictionary.md), [respaldo anonimizado](../data/README.md) y [conteos](../data/row-counts.csv)
- [Fuentes originales](../raw/README.md) y [exportación del portal](../raw/portal-export/2026-10-15/export-info.json)
- [Corpus de oportunidades](../opportunities/README.md), [índice](../opportunities/index.csv) y [esquema del acervo](../CLAUDE.md)
- [Frontend del portal](../code/portal/README.md)
- [Bitácora del cierre](../log.md)

## Véase también

- [Metodología de curación](curation-methodology.md)
- [Arquitectura del portal](portal-architecture.md)
- [El pipeline de IA generativa](genai-pipeline.md)
- [Fase 1 · Construcción del portal](phase-1-portal.md)
- [Glosario](glossary.md)
