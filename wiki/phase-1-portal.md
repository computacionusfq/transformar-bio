---
title: "Fase 1 · Construcción del portal"
type: phase
summary: "Investigación de usuarios, marca, diseño y construcción del portal de crowdsourcing curado en tres idiomas, hasta su presentación en marzo de 2023."
period: "2022–2023"
sources:
  - md/phase-1/i-informe-rg-t3439-p004-usfq.md
  - md/phase-1/ii-informe-rg-t3439-p004-usfq.md
  - md/phase-1/white-paper-transformar.md
  - md/phase-1/anexo-6-guia-de-entrevistas-a-profundidad.md
  - md/phase-1/anexo-4-biomasa-plan-comunicacion.md
  - md/phase-1/anexo-7-priorizacion-de-requerimientos-funcionales.md
  - md/phase-1/landingpage.md
  - md/phase-1/landingpagev2.md
  - md/phase-1/transformar-manual-de-marca.md
  - md/phase-1/presentacion-bid-2-0.md
  - md/phase-1/es-guia-de-calidad-de-datos-2503.md
  - md/phase-1/diagrama-proceso-curacion-datos.md
  - opportunities/index.csv
updated: 2026-10-16
---

# Fase 1 · Construcción del portal

La Fase 1 (2022–2023) creó transformar.bio. En el marco de la cooperación técnica del
BID [RG-T3439](https://www.iadb.org/en/project/RG-T3439) sobre bioeconomía, y tras un
proceso de selección competitivo, un equipo multidisciplinar de la Universidad San
Francisco de Quito (USFQ) —de su Unidad de Investigación en Ingeniería de Procesos
(UIIP) y de su grupo ASPROMAL— investigó a los usuarios potenciales, diseñó la marca y
la interfaz, definió qué es una oportunidad y cómo se cura, y construyó una aplicación
web de *crowdsourcing* con revisión por especialistas en español, inglés y portugués.
El portal se presentó públicamente el 28 de marzo de 2023 con ocho oportunidades
publicadas. La fase quedó documentada en dos informes de resultados, de octubre de 2022
y febrero de 2023, y en sus anexos.

## Objetivo y método de trabajo

El objetivo fijado por el BID era construir el primer repositorio de oportunidades de
aprovechamiento y transformación de biomasa de América Latina y el Caribe, como punto
de referencia para el diseño de políticas. El encargo pedía diseñar un proceso de
captura de información basado en dos ejercicios consecutivos de *crowdsourcing* —uno
abierto, orientado a la cantidad, y otro restringido a personas invitadas por su
conocimiento, orientado a la calidad—, un proceso de diseminación y una herramienta
web para publicar los resultados ([I Informe](../md/phase-1/i-informe-rg-t3439-p004-usfq.md)).

La USFQ organizó el trabajo en tres paquetes simultáneos (articulación de un *hub* de
innovación, gestión del conocimiento sobre biomasa y diseño de la herramienta web) y en
tres *sprints* ágiles: diseño de la herramienta, desarrollo del aplicativo y
despliegue y evaluación. El método siguió las etapas del pensamiento de diseño:
empatizar, definir, idear, prototipar y probar. A lo largo de la fase el cronograma se
amplió para dar cabida a más iteraciones del desarrollo
([II Informe](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)).

## Investigación previa

**Mapa de actores.** A partir de entrevistas a informantes clave, el equipo identificó
nueve grupos de interés (organismos multilaterales, gobiernos, academia, gremios,
empresas, instituciones financieras, agencias de cooperación, sociedad civil y medios)
y priorizó tres por su impacto: gobierno, academia y empresa privada. De ahí surgieron
tres tipos de usuario: proveedores de información (la comunidad científica),
consumidores de información (gobiernos, empresas, agencias de cooperación) y
administradores. En el segundo periodo el mapeo se amplió a más de 266
organizaciones de la región, de las que se seleccionaron 39 por su interés e
influencia para entrevistas a profundidad.

**Entrevistas a profundidad.** En el primer *sprint* se hicieron cinco entrevistas a
especialistas en biomasa sobre qué investigan, qué entradas, procesos y salidas
tienen sus transformaciones, quién produce la materia prima y quién consume el
producto, y qué esperarían de una herramienta de consulta. Las respuestas
—búsquedas por biomasa y por proceso, alternativas a los procesos propios, visión de
economía circular— orientaron la estructura de datos. Para el sector público se
preparó una [guía de entrevistas](../md/phase-1/anexo-6-guia-de-entrevistas-a-profundidad.md)
sobre políticas, incentivos y procesos de identificación de oportunidades de
inversión, con perfiles de informante por nivel de decisión.

**Definición del problema.** Un mapa de empatía y un árbol de problemas señalaron como
causas del desaprovechamiento de la biomasa el difícil acceso a investigación de
mercado, la falta de financiamiento para I+D y la investigación incompleta en cada
nicho. Como condiciones para la solución se identificaron el acceso fácil a la
información, la indicación de que estaba validada, la clasificación por madurez
tecnológica y una comunidad que diera sentido de pertenencia a quienes aportaran
datos.

**Plan de comunicación.** El [plan de comunicación](../md/phase-1/anexo-4-biomasa-plan-comunicacion.md)
de octubre de 2022 se apoyó en tres pilares —gestión del conocimiento mediante
narrativas, contenidos principalmente gráficos y estrategias diferenciadas según la
madurez de la plataforma (lanzamiento, ampliación, consolidación)— y en cuatro
mensajes: el aprovechamiento de la biomasa promueve la inversión pública, la
sostenibilidad, el desarrollo y la integración regional. Definió tres audiencias:
técnicos y responsables de política pública, industria y comunidad científica.

## Diseño: marca, página de inicio e interfaz

Con apoyo del equipo de marketing de la USFQ y talleres con usuarios potenciales se
elaboraron tres propuestas de marca; el BID aprobó el nombre «Transformar». El
[manual de marca](../md/phase-1/transformar-manual-de-marca.md) la presenta como un
*hub* de *crowdsourcing* que articula a los sectores público, privado y académico,
con valores de sostenibilidad, colaboración y compromiso, y un símbolo triangular que
representa la conexión entre ciencia, industria y Estado. La
[presentación de la marca](../md/phase-1/presentacion-bid-2-0.md) caracteriza al
contribuidor tipo —investigador o docente de 35 a 45 años, con maestría o doctorado—
y a los beneficiarios públicos y privados. Los diseños de la página de inicio
([primera versión](../md/phase-1/landingpage.md), [segunda versión](../md/phase-1/landingpagev2.md))
fijaron el lema «Revaloriza la biomasa» y la invitación a consultar y colaborar.

La interfaz se prototipó con *wireframes* que se probaron con actores internos y
externos. Sus observaciones incluyeron permitir que un equipo editara sin compartir
credenciales, que el curador pudiera editar o solo comentar, reconocer el conocimiento
ancestral y la comunidad de origen, situar al principio la pregunta sobre permisos de
acceso a recursos genéticos (protocolo de Nagoya) e incluir curadores expertos en
regulación. Después, nueve evaluadores externos con más de diez años de experiencia
en biomasa navegaron el aplicativo durante 90 minutos y puntuaron 15 requerimientos
funcionales; siete resultaron prioritarios, entre ellos el *ranking* de usuarios, una
página de trabajos pendientes con barra de progreso, filtros de búsqueda aproximada y
distintos niveles de información para usuarios registrados y no registrados
([priorización de requerimientos](../md/phase-1/anexo-7-priorizacion-de-requerimientos-funcionales.md)).

## Construcción del portal

**El modelo de oportunidad.** Los atributos mínimos pedidos por el Banco se validaron
en una mesa de especialistas y en una simulación de contribución. La materia orgánica
se clasificó según la distribución de la biomasa de Bar-On y colaboradores (2018), los
procesos de transformación se estandarizaron en listas cerradas y el formulario quedó
en seis grupos: información básica, proceso de transformación, escalabilidad,
desarrollo sostenible, rentabilidad e investigación de mercado, y otras
consideraciones. Cada campo recibió un identificador, una descripción técnica y una
pista con ejemplos. Ver [modelo de oportunidad](opportunity-model.md).

**La curación.** Se definieron dos perfiles: un editor que comprueba que la
contribución es de una persona, que cumple los campos obligatorios y que es coherente,
y un curador que valida su idoneidad, consistencia, veracidad y pertinencia
([diagrama del proceso](../md/phase-1/diagrama-proceso-curacion-datos.md)). La
[guía de calidad de datos](../md/phase-1/es-guia-de-calidad-de-datos-2503.md) para
curadores fijó criterios de viabilidad técnica (proceso descrito en una publicación,
biomasa abundante en la región, nivel de madurez tecnológica igual o superior a 5),
de valor económico, ambiental y social (al menos dos Objetivos de Desarrollo
Sostenible). Ver [metodología de curación](curation-methodology.md).

**La arquitectura.** La propuesta inicial preveía una aplicación de tres capas:
*frontend* de página única en React con Semantic UI, API en Node.js y Express con
validación de esquemas, y base de datos PostgreSQL, alojadas en AWS. Durante el
desarrollo se adoptó una arquitectura *serverless* (AWS Lambda) con autenticación en
AWS Cognito. El portal se habilitó en español, inglés y portugués: al publicarse una
oportunidad, el sistema detectaba su idioma y la traducía automáticamente a los otros
dos con AWS Translate, una mejora que el encargo apenas mencionaba y que exigió un
esfuerzo importante del equipo técnico. Ver [arquitectura del portal](portal-architecture.md).

## Primer *crowdsourcing* y presentación pública

La primera convocatoria se dirigió a 16 contactos de la academia y de gremios
productivos, de 32 actores priorizados; solo dos contribuyeron, con casos de cacao y
teca. Su revisión campo por campo produjo 53 mejoras al aplicativo y una primera
validación del proceso de curación. El equipo amplió entonces la invitación a 45
colaboradores de investigación de los propios especialistas. Al 13 de febrero de 2023
el portal registraba 38 contribuciones ingresadas, 7 curadas (4 aprobadas y 3
devueltas con comentarios), 24 contribuidores, 7 curadores y 3 administradores, con
tiempos de verificación de una a cinco semanas
([II Informe](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)).

El portal se presentó públicamente el 28 de marzo de 2023, acompañado de un artículo
en el blog de innovación del BID que invitaba a la comunidad científica a construir el
repositorio. Según el corpus exportado ([`index.csv`](../opportunities/index.csv)),
al terminar la fase había ocho oportunidades publicadas, de Ecuador, Chile y Trinidad
y Tobago: las dos primeras se curaron en diciembre de 2022 y las demás entre enero y
abril de 2023. El [white paper](../md/phase-1/white-paper-transformar.md) del proyecto
describía entonces la comunidad en tres roles: contribuidores, verificadores y público
general.

## Lecciones reportadas

El II Informe recogió las lecciones de la fase. Diseñar una estructura flexible para
información innovadora sin renunciar a la estandarización que permite comparar fue el
mayor reto. Los requisitos funcionales maduraron junto con el aplicativo y no
bastaban, por sí solos, para generar la interacción que exige un *crowdsourcing*.
Personas con el mismo nivel de especialización tenían necesidades de navegación
distintas, y quienes se consideraban poco expertos en tecnología se guiaban por formas
y colores. La confianza y la credibilidad —dominio propio, respaldo institucional,
información validada— resultaron decisivas para contribuir, y el equipo recomendó
empezar por una red de contactos cercanos como primeros «campeones». Por último, el
alcance dependía de indicadores de población del catálogo y del multilingüismo. Estas
lecciones se retoman en [lecciones aprendidas](lessons-learned.md).

## Fuentes

- [I Informe: identificación de oportunidades](../md/phase-1/i-informe-rg-t3439-p004-usfq.md) (octubre de 2022; [original](../raw/phase-1/i-informe-rg-t3439-p004-usfq.pdf))
- [II Informe: reporte intermedio de resultados](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md) (febrero de 2023)
- [Guía de entrevistas a profundidad](../md/phase-1/anexo-6-guia-de-entrevistas-a-profundidad.md)
- [Plan de comunicación](../md/phase-1/anexo-4-biomasa-plan-comunicacion.md)
- [Priorización de requerimientos funcionales](../md/phase-1/anexo-7-priorizacion-de-requerimientos-funcionales.md)
- [Manual de marca](../md/phase-1/transformar-manual-de-marca.md) y [presentación de la marca](../md/phase-1/presentacion-bid-2-0.md)
- [Página de inicio, primera versión](../md/phase-1/landingpage.md) y [segunda versión](../md/phase-1/landingpagev2.md)
- [Guía de calidad de datos](../md/phase-1/es-guia-de-calidad-de-datos-2503.md) y [diagrama del proceso de curación](../md/phase-1/diagrama-proceso-curacion-datos.md)
- [White paper de la plataforma](../md/phase-1/white-paper-transformar.md)
- [Índice del corpus](../opportunities/index.csv)
- [Manifiesto de documentos publicados](../raw/MANIFEST.csv)

## Véase también

- [Historia del proyecto](project-history.md)
- [Fase 2 · IA generativa](phase-2-genai.md)
- [Fase 3 · Cierre y legado](phase-3-closure.md)
- [Metodología de curación](curation-methodology.md)
- [Modelo de oportunidad](opportunity-model.md)
- [Arquitectura del portal](portal-architecture.md)
- [Glosario](glossary.md)
