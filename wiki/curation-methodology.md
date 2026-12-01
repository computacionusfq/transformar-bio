---
title: "Metodología de curación"
type: process
summary: "Cómo se registraba, contribuía, curaba por rondas, traducía y valoraba una oportunidad en transformar.bio, con las cifras del cierre."
period: "2022–2026"
sources:
  - md/phase-1/es-guia-de-calidad-de-datos-2503.md
  - md/phase-1/en-guia-de-calidad-de-datos-2503.md
  - md/phase-1/pr-guia-de-calidad-de-datos-1005.md
  - md/phase-1/diagrama-proceso-curacion-datos.md
  - md/phase-1/faqs-espanol.md
  - md/phase-1/ii-informe-rg-t3439-p004-usfq.md
  - md/phase-2/template-de-evaluacion.md
  - data/data-dictionary.md
  - data/README.md
  - data/row-counts.csv
  - code/portal/README.md
  - code/portal/API.md
  - raw/portal-export/2026-10-15/export-info.json
  - opportunities/README.md
  - opportunities/index.csv
  - site/methodology.py
  - site/history.py
  - log.md
updated: 2026-11-20
---

# Metodología de curación

En transformar.bio ninguna oportunidad llegaba al catálogo sin que una persona
especialista la revisara antes. Una persona registrada redactaba la oportunidad en un
formulario de seis secciones con evidencia documental; una persona curadora la
revisaba sección por sección, en una o varias rondas, y la publicaba o pedía cambios;
al publicarse, el portal la traducía automáticamente a los otros dos idiomas, y la
comunidad podía valorarla. Este ciclo editorial, definido en la Fase 1 y aplicado
hasta el cierre, produjo las 19 oportunidades publicadas en el portal, en 32 rondas de
curación. Otras 3 contribuciones pasaron por la curación en 2026 y volvieron con cambios
pedidos que no llegaron antes del cierre; se conservan con esas correcciones como
[edición experta](phase-3-closure.md), de modo que el catálogo del archivo reúne 22.
Esta página describe los roles, los estados de una contribución, los criterios de
calidad y las cifras que conserva la base de datos.

## Roles

El portal distinguía cuatro roles. La autenticación se hacía con Amazon Cognito y el
rol de cada cuenta decidía qué pantallas y rutas de la API podía usar
([`code/portal/README.md`](../code/portal/README.md), [contrato de la API](../code/portal/API.md)).

| Rol | Quién | Qué podía hacer |
|---|---|---|
| `GUEST` | Visitante sin sesión | Consultar y buscar oportunidades publicadas. No es un rol almacenado: el frontend enviaba `Bearer GUEST` en lugar de un token |
| `CONTRIBUTOR` | Cuenta registrada | Redactar contribuciones, solicitar su curación, valorar oportunidades y postular para ser curador |
| `EXPERT` | Especialista aceptado | Curar contribuciones, además de todo lo anterior |
| `ADMINISTRATOR` | Equipo del portal | Mantener los catálogos, resolver las postulaciones a curador y también curar |

Al cierre, la tabla `User` del [respaldo anonimizado](../data/README.md) tenía 230
cuentas: 216 con rol `CONTRIBUTOR`, 11 `EXPERT` y 3 `ADMINISTRATOR`. Una de ellas no
es una persona sino la cuenta del pipeline de IA generativa de la
[Fase 2](phase-2-genai.md). El [diagrama del proceso de curación](../md/phase-1/diagrama-proceso-curacion-datos.md)
de febrero de 2023 nombra a los mismos actores como contribuidor, curador y editor.

## Registro y postulación a curador

Cualquiera podía registrarse y contribuir. Para curar había que postular desde el
perfil explicando la motivación; un administrador aceptaba o rechazaba la postulación
(tabla `CuratorApplication`). El portal recibió **24 postulaciones**: 11 aceptadas y
13 rechazadas. Todas salvo una se presentaron entre octubre de 2022 y marzo de 2023,
durante la construcción y el lanzamiento del portal. El respaldo público conserva el
resultado y el mes, no la motivación ([diccionario de datos](../data/data-dictionary.md)).

## La contribución

Quien contribuía completaba un formulario de seis secciones —biomasa, proceso de
transformación, escalabilidad, sostenibilidad, mercado y regulaciones—, descrito en
[Modelo de oportunidad](opportunity-model.md). Cada contribución trata una sola
biomasa principal y un solo proceso; si intervenían otras, se describían en el texto
de la biomasa ([preguntas frecuentes](../md/phase-1/faqs-espanol.md)).

La **evidencia documental** era el eje de la revisión: el proceso debía estar
descrito en una publicación —artículo revisado por pares, patente, informe o tesis—
con un enlace válido, preferiblemente de los últimos diez años. Para un libro sin
texto en línea bastaba el enlace a una biblioteca. El formulario guardaba la
contribución completa como un JSON en su idioma original (`UserTransformationOBJ`).

## Estados de una contribución

| Estado | Significado |
|---|---|
| `DRAFT` | Borrador privado de quien contribuye |
| `AWAITING_CURATION` | Enviado a la cola de curación (`request-curation`) |
| `IN_CURATION` | Una persona curadora lo tomó y abrió una ronda; nadie más puede revisarlo a la vez |
| `CHANGES_REQUESTED` | La ronda se cerró pidiendo cambios; vuelve a quien lo escribió |
| `PUBLISHED` | La ronda se cerró con decisión de publicar; pasa al catálogo |

Cada ronda es una fila de `TransformationOBJCuration` con un comentario por sección
(`comment_basic_information`, `comment_transformation_process`… hasta
`comment_regulations`) y una decisión (`publish`). Mientras la ronda está abierta,
`committed` vale falso. Las rondas abiertas que superaban un tiempo máximo las
liberaba la función `delete_expired_ongoing_curations(max_age_seconds)`: borraba la
ronda y devolvía la contribución a `AWAITING_CURATION`, para que una revisión
abandonada no bloqueara la cola. Si se pedían cambios, había que dejar al menos un
comentario; quien contribuyó lo veía en la sección correspondiente, corregía y
volvía a enviar, lo que abría una ronda nueva. Una vez publicada la oportunidad, los
comentarios quedaban privados.

## Criterios de calidad

Los criterios están en la [guía de calidad de datos](../md/phase-1/es-guia-de-calidad-de-datos-2503.md),
con versiones en [inglés](../md/phase-1/en-guia-de-calidad-de-datos-2503.md) y
[portugués](../md/phase-1/pr-guia-de-calidad-de-datos-1005.md). La revisión tenía dos
niveles:

- **Nivel I (forma):** gramática, ortografía e idioma; datos legibles, comprensibles,
  válidos y en el campo que corresponde.
- **Nivel II (fondo):** clasificar la contribución como «califica», «debe editarse»
  o «no califica», con criterios generales (veracidad y fuentes de los últimos diez
  años), técnicos (proceso publicado, biomasa abundante en América Latina y el Caribe,
  aplicación industrial, TRL 5 o superior), económicos (valor comercial, mercado poco
  explorado o potencial), ambientales (cuidado del planeta) y sociales (al menos dos
  ODS, proceso seguro y ético). Unos criterios son obligatorios y otros opcionales.

La guía cierra con un **cuestionario de 14 preguntas**: una contribución se publicaba
sin pedir cambios solo si todas se respondían con «sí». Una de ellas pregunta por
TRL 3 o superior, para reconocer trabajos prometedores aún no publicables; el umbral
aplicado fue TRL 5, y las 19 publicadas están entre TRL 5 y TRL 9. La guía advierte
que el curador no verifica la exactitud de los artículos citados, que corresponde a
la revisión por pares de cada revista. Los criterios se aplicaron con juicio y no de
forma mecánica: tres oportunidades publicadas declaran un solo ODS
([`index.csv`](../opportunities/index.csv)).

En la [Fase 2](phase-2-genai.md) el mismo cuestionario, reducido a 13 preguntas y
aplicado a cada una de las seis secciones, sirvió de
[plantilla para evaluar oportunidades generadas con IA](../md/phase-2/template-de-evaluacion.md).
Esos borradores entraban al portal con una cuenta propia, para curarse como cualquier
otra contribución; ninguno estaba publicado al cierre ([pipeline](genai-pipeline.md)).

## Traducción automática

Al publicarse una oportunidad, el portal la traducía a los otros dos idiomas con
servicios de AWS, en la base de datos y en tiempo real
([II Informe](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)). Esas versiones
**nunca las revisaron especialistas**. La tabla `TransformationLanguage` marca con
`original` el idioma en que se escribió cada una: 17 en inglés y 2 en español. La
traducción alteró nombres propios —nombres científicos en 8 de las 19, empresas y
financiadores—, por lo que el corpus muestra esos nombres como en el original
([`opportunities/README.md`](../opportunities/README.md), [bitácora](../log.md)).

## Valoraciones de la comunidad

Las personas registradas podían guardar una oportunidad (`bookmark`) y valorarla como
viable técnica, económica, ambiental o socialmente (catálogo `CrowdSourcingLike`). La
base conserva **84 valoraciones** de 19 cuentas: 25 marcadores, 25 de viabilidad
técnica, 17 ambiental, 9 económica y 8 social. Las valoraciones no intervenían en la
curación; eran una señal pública de interés.

## La curación en cifras

Calculado de la base y de la [exportación](../raw/portal-export/2026-10-15/export-info.json),
como en la [página de metodología del sitio](../site/methodology.py):

| Indicador | Valor |
|---|---|
| Oportunidades publicadas | 19 |
| Rondas de curación | 32 (19 con decisión de publicar, 13 con cambios pedidos) |
| Publicadas en la primera ronda | 9 |
| Con al menos una ronda de cambios | 10 (8 con dos rondas, 1 con tres, 1 con cuatro) |
| Cuentas distintas que curaron | 8 |
| Días desde el alta hasta la publicación | mediana de 19; entre 9 y 203 |
| Publicadas por año | 2022: 2 · 2023: 6 · 2024: 4 · 2025: 4 · 2026: 3 |
| Rol de quien contribuyó | 10 contribuidores, 8 especialistas, 1 administrador |

El respaldo público solo incluye las contribuciones publicadas: las 82 que nunca se
publicaron son trabajo no publicado de sus autores y se excluyeron, igual que los
comentarios de las rondas ([`data/README.md`](../data/README.md)).

## La curación final de 2026

Al decidirse el cierre ([Fase 3](phase-3-closure.md)), el método se aplicó una última
vez a las contribuciones pendientes: tres que ya estaban en el flujo editorial y una
cuarta anunciada, con fecha de corte el **15 de noviembre de 2026**. Se curan con los
mismos estados, criterios y rondas descritos aquí. Las que se publiquen antes del
cierre entran en una nueva instantánea de `raw/portal-export/`, desde la cual se
regeneran el corpus y el sitio; la instantánea del 15 de octubre no se modifica.

## Límites

La curación revisaba coherencia, completitud y evidencia; no reproducía experimentos.
Los campos cuantitativos (volúmenes, valores, costos) son los que declararon quienes
contribuyeron. Las versiones traducidas nunca se revisaron.

## Fuentes

- [Guía de calidad de datos (español)](../md/phase-1/es-guia-de-calidad-de-datos-2503.md), [inglés](../md/phase-1/en-guia-de-calidad-de-datos-2503.md) y [portugués](../md/phase-1/pr-guia-de-calidad-de-datos-1005.md)
- [Diagrama del proceso de curación de datos](../md/phase-1/diagrama-proceso-curacion-datos.md)
- [Preguntas frecuentes de la plataforma](../md/phase-1/faqs-espanol.md)
- [II Informe de la Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)
- [Plantilla de evaluación de la Fase 2](../md/phase-2/template-de-evaluacion.md)
- [Diccionario de datos](../data/data-dictionary.md), [respaldo anonimizado](../data/README.md) y [conteos por tabla](../data/row-counts.csv)
- [Código del portal](../code/portal/README.md) y [contrato de la API](../code/portal/API.md)
- [Corpus de oportunidades](../opportunities/README.md) e [índice](../opportunities/index.csv)
- [Bitácora del cierre](../log.md)

## Véase también

- [Modelo de oportunidad](opportunity-model.md)
- [Fase 1 · Construcción del portal](phase-1-portal.md)
- [Fase 2 · IA generativa](phase-2-genai.md)
- [Fase 3 · Cierre y legado](phase-3-closure.md)
- [Arquitectura del portal](portal-architecture.md)
- [Lecciones aprendidas](lessons-learned.md)
- [Glosario](glossary.md)
