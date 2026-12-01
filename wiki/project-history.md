---
title: "Historia del proyecto Transformar.bio (2019–2026)"
type: overview
summary: "Origen, construcción, operación, experimento con IA generativa y cierre del portal de oportunidades de biomasa del BID y la USFQ."
period: "2019–2026"
sources:
  - md/phase-1/i-informe-rg-t3439-p004-usfq.md
  - md/phase-1/ii-informe-rg-t3439-p004-usfq.md
  - md/phase-1/white-paper-transformar.md
  - md/phase-2/primerinforme-bid-fase02.md
  - md/phase-2/segundoinforme-bid-fase02.md
  - md/phase-2/tercerinforme-bid-fase02-3.md
  - opportunities/index.csv
  - data/row-counts.csv
  - data/data-dictionary.md
  - site/history.py
  - README.md
  - log.md
updated: 2026-11-20
---

# Historia del proyecto Transformar.bio (2019–2026)

Transformar.bio fue un portal web que reunió, en inglés, español y portugués,
oportunidades de aprovechamiento y transformación de la biomasa de América Latina y
el Caribe: qué especie o residuo, mediante qué proceso, para obtener qué producto,
con qué madurez tecnológica, mercado y marco regulatorio. Lo diseñó y patrocinó el
Banco Interamericano de Desarrollo (BID) a partir de una cooperación técnica sobre
bioeconomía aprobada en 2019, y lo desarrolló y operó la Universidad San Francisco de
Quito (USFQ). El proyecto tuvo tres fases: la construcción del portal (2022–2023), un
experimento con inteligencia artificial generativa (2024–2026) y el cierre ordenado
de la plataforma (2026), que trasladó su contenido a un repositorio abierto. Esta
página resume la secuencia completa y remite a las páginas de cada fase.

## Origen: un repositorio abierto de oportunidades

La región concentra una de las mayores reservas de biomasa del planeta y una parte
importante de su biodiversidad. La investigación sobre cómo convertir plantas,
residuos, hongos y microorganismos en productos de valor existe, pero se publica en
revistas especializadas, tesis y patentes, en formatos que no permiten compararla ni
llevarla a la toma de decisiones. El BID planteó como respuesta un repositorio abierto,
inspirado en la ciencia abierta y en plataformas de contenido generado por sus
usuarios, escrito por quienes investigan la biodiversidad y revisado por especialistas
para asegurar su rigor ([blog de innovación del BID, marzo de 2023, copia
archivada](https://web.archive.org/web/20231001154243/https://blogs.iadb.org/innovacion/es/biomasa-en-que-se-puede-transformar-y-quien-sabe-como/)).

La iniciativa se enmarcó en la cooperación técnica regional
[RG-T3439](https://www.iadb.org/en/project/RG-T3439), *Bioeconomía: explorando el
potencial de las biotecnologías emergentes para impulsar un crecimiento económico
sostenible*, aprobada en 2019 y conducida por la división de Competitividad,
Tecnología e Innovación del Banco. Su objetivo declarado era construir el primer
repositorio de oportunidades de aprovechamiento de biomasa de la región, como punto
de referencia para el diseño de políticas
([I Informe](../md/phase-1/i-informe-rg-t3439-p004-usfq.md)).

## Línea de tiempo

| Fecha | Hito |
|---|---|
| 2019 | El BID aprueba la cooperación técnica RG-T3439 sobre bioeconomía |
| 2022 | Tras un proceso de selección competitivo, la USFQ es elegida para diseñar y construir el portal |
| Octubre de 2022 | I Informe: mapa de actores, entrevistas a especialistas, *wireframes* y arquitectura inicial |
| Octubre de 2022 | Plan de comunicación y manual de marca: el nombre «Transformar» queda aprobado |
| Diciembre de 2022 | Se publican las dos primeras oportunidades curadas |
| Febrero de 2023 | II Informe: primer *crowdsourcing*, proceso de curación en dos niveles, portal en tres idiomas |
| 28 de marzo de 2023 | Presentación pública del portal |
| Abril de 2023 | Ocho oportunidades publicadas al terminar la Fase 1 |
| Noviembre de 2024 | Primer informe de la Fase 2; se reanudan las publicaciones tras un año y medio sin oportunidades nuevas |
| 2025 | El pipeline de IA generativa propone oportunidades que se cargan como borradores para su curación |
| 18 de marzo de 2026 | Webinario BID–USFQ sobre los resultados de la Fase 2, con 197 participantes |
| Primer semestre de 2026 | Talleres con el BID sobre el futuro del portal en la era de la IA |
| 2026 | Fase 3: el BID y la USFQ deciden cerrar el portal de forma ordenada |
| 15 de noviembre de 2026 | Corte de la curación final de contribuciones pendientes |

## Fase 1 · Construcción del portal (2022–2023)

La USFQ abordó el encargo con un equipo multidisciplinar de su Unidad de Investigación
en Ingeniería de Procesos (UIIP, Ingeniería Química) y de su grupo ASPROMAL
(*Applied Signal Processing and Machine Learning*). El trabajo se organizó en tres
*sprints* ágiles: investigación de usuarios (mapa de actores, entrevistas a
profundidad, mapa de empatía), diseño (marca, *wireframes*, plan de comunicación,
priorización de requerimientos con evaluadores externos) y construcción de una
aplicación web sobre AWS. La estructura de una oportunidad se fijó en seis grupos de
información y la curación en dos niveles: un editor que revisa forma y completitud y
un curador que valida contenido. El primer *crowdsourcing*, con invitaciones a
contactos de la academia y de gremios productivos, obtuvo menos respuestas de las
esperadas y llevó a reorientar la convocatoria hacia las redes de colaboración de los
propios investigadores. El portal se presentó el 28 de marzo de 2023 con ocho
oportunidades publicadas. Detalle en [Fase 1 · Construcción del
portal](phase-1-portal.md).

## Operación: un catálogo abierto y curado (2023–2025)

Tras la presentación, cualquier persona podía registrarse, describir una oportunidad
en el formulario de seis secciones y enviarla a curación. Cada contribución pasaba
por una o más rondas de revisión por especialistas antes de publicarse, y al
publicarse el portal la traducía automáticamente a los otros dos idiomas; esas
traducciones nunca se revisaron. La comunidad podía guardar oportunidades y valorarlas
como viables técnica, económica, ambiental o socialmente, y los usuarios con
experiencia podían postular para ser curadores. El funcionamiento se describe en
[metodología de curación](curation-methodology.md) y el formato de una oportunidad
en [modelo de oportunidad](opportunity-model.md).

El ritmo de publicación fue irregular. Según el corpus exportado
([`index.csv`](../opportunities/index.csv)), ocho oportunidades se publicaron entre
diciembre de 2022 y abril de 2023; no hubo nuevas publicaciones hasta noviembre de
2024, y las once restantes se curaron entre ese mes y abril de 2026. La captación de
contribuidores, más que la tecnología, fue el factor limitante, como ya anticipaban
las lecciones del [II Informe](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md).

## Fase 2 · IA generativa (2024–2026)

En el marco de la operación del BID
[RG-T4005](https://www.iadb.org/en/project/RG-T4005), *Ciencia, tecnología e
innovación para proteger la biodiversidad de la cuenca amazónica*, la USFQ estudió si
los modelos de lenguaje podían identificar nuevas oportunidades y poblar el portal.
El [primer informe](../md/phase-2/primerinforme-bid-fase02.md) de la fase data de
noviembre de 2024 y el [tercero y último](../md/phase-2/tercerinforme-bid-fase02-3.md)
de marzo de 2026. Se construyó un pipeline basado en modelos de OpenAI y Perplexity
que encadena preguntas por especie sobre las seis secciones de una oportunidad,
convierte las respuestas al formato del portal y las carga como borradores con una
cuenta propia, para que pasen por la curación como cualquier otra contribución.
Especialistas evaluaron los resultados con plantillas estructuradas sobre biomasas de
prueba como el camu camu, el arroz y la caña de azúcar. La conclusión principal fue
que la ingeniería de *prompts* reduce, pero no elimina, las referencias
bibliográficas inexistentes, por lo que la revisión humana sigue siendo obligatoria.
Ninguna de las 19 oportunidades publicadas procede del pipeline. Los resultados se
presentaron el 18 de marzo de 2026 en el webinario *De la biodiversidad a la
bioeconomía con IA generativa*. Detalle en [Fase 2 · IA generativa](phase-2-genai.md),
[pipeline de IA generativa](genai-pipeline.md) y [webinario de 2026](webinar-2026.md).

## Repensar el portal (2026)

Tras el webinario, el BID y la USFQ abrieron una reflexión sobre el futuro de la
plataforma en la era de la IA. En talleres celebrados durante el primer semestre de
2026 se discutieron perfiles de oportunidad más simples para reducir la barrera de
contribución, etiquetas explícitas que distinguieran el contenido humano del
sintético y el curado del pendiente, qué resultados publicar y si tenía sentido
seguir operando un portal dinámico. El balance fue que, después de varios años de
operación, el portal no había alcanzado la escala de contribuciones esperada y que
mantener una plataforma con servidores, cuentas y dominio propios no se justificaba
frente a un archivo abierto y estático.

## Fase 3 · Cierre y legado (2026)

El BID y la USFQ decidieron cerrar el portal de forma ordenada. La fase de cierre
cura las últimas contribuciones pendientes, con corte el 15 de noviembre de 2026, y
traslada a este repositorio, cuyo hogar permanente es la organización `EL-BID` de
GitHub, el catálogo en tres idiomas, la documentación pública de las Fases 1 y 2, el
código (los cuatro repositorios originales del portal, que el BID conservaba
archivados, y el pipeline de IA), un respaldo anonimizado de la base de datos y
un sitio estático de archivo en GitHub Pages que reemplaza al portal dinámico. Detalle
en [Fase 3 · Cierre y legado](phase-3-closure.md).

## El portal en cifras al cierre

Conteos de la base de datos del portal en su respaldo anonimizado
([`row-counts.csv`](../data/row-counts.csv), [diccionario de
datos](../data/data-dictionary.md)) y del corpus exportado:

| Indicador | Valor |
|---|---|
| Oportunidades publicadas tras su curación | 19 (57 versiones en tres idiomas) |
| Oportunidades curadas en el archivo | 22: las 19 publicadas y 3 con edición experta, no publicadas en el portal |
| Países representados | 8 (Ecuador 9, Perú 4; Bolivia, Chile, Colombia, Trinidad y Tobago, Estados Unidos y Etiopía, 1 cada uno) |
| Cuentas registradas | 230 |
| Postulaciones para ser curador | 24 |
| Valoraciones de la comunidad | 84 |
| Rondas de curación de las oportunidades publicadas | 32 |
| Contribuciones nunca publicadas (excluidas del respaldo público) | 82 |

Diecisiete de las 19 oportunidades se escribieron originalmente en inglés y dos en
español; todas las versiones en portugués son traducciones automáticas
([corpus](../opportunities/README.md)).

## Lo que deja

Tres conclusiones recorren las fases. La curación por especialistas dio confianza al
catálogo y a la vez limitó su crecimiento: construir una comunidad de contribuidores
resultó más difícil que construir la plataforma. Los modelos de lenguaje producen
borradores plausibles con rapidez, pero su validación experta sigue siendo
indispensable. Y las plataformas dinámicas son frágiles —los repositorios originales
del código dejaron de estar disponibles en 2024 sin que ningún archivo de software
conservara copia—, mientras que los formatos abiertos y sencillos (Markdown, CSV, SQL)
se leen sin la plataforma original. Desarrollo en [lecciones
aprendidas](lessons-learned.md).

## Fuentes

- [I Informe de la Fase 1](../md/phase-1/i-informe-rg-t3439-p004-usfq.md) (octubre de 2022)
- [II Informe de la Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md) (febrero de 2023)
- [White paper de la plataforma Transformar](../md/phase-1/white-paper-transformar.md)
- [Primer informe de la Fase 2](../md/phase-2/primerinforme-bid-fase02.md), [segundo informe](../md/phase-2/segundoinforme-bid-fase02.md) y [tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md)
- [Índice del corpus de oportunidades](../opportunities/index.csv)
- [Conteos de filas](../data/row-counts.csv) y [diccionario de datos](../data/data-dictionary.md) del respaldo anonimizado
- [Manifiesto de documentos publicados](../raw/MANIFEST.csv)
- [Bitácora del cierre](../log.md) y [README del repositorio](../README.md)

## Véase también

- [Fase 1 · Construcción del portal](phase-1-portal.md)
- [Fase 2 · IA generativa](phase-2-genai.md)
- [Fase 3 · Cierre y legado](phase-3-closure.md)
- [Metodología de curación](curation-methodology.md)
- [Modelo de oportunidad](opportunity-model.md)
- [Arquitectura del portal](portal-architecture.md)
- [Lecciones aprendidas](lessons-learned.md)
- [Glosario](glossary.md)
