---
title: "Lecciones aprendidas"
type: lessons
summary: "Qué enseñaron las tres fases de Transformar.bio sobre curación, formularios, traducción, IA generativa, preservación y datos personales."
period: "2022–2026"
sources:
  - md/phase-1/i-informe-rg-t3439-p004-usfq.md
  - md/phase-1/ii-informe-rg-t3439-p004-usfq.md
  - md/phase-2/primerinforme-bid-fase02.md
  - md/phase-2/segundoinforme-bid-fase02.md
  - md/phase-2/tercerinforme-bid-fase02-3.md
  - log.md
  - README.md
  - code/README.md
  - code/portal/README.md
  - data/README.md
  - data/row-counts.csv
  - opportunities/README.md
  - opportunities/index.csv
  - site/history.py
updated: 2026-11-20
---

# Lecciones aprendidas

Transformar.bio se propuso reunir en un catálogo abierto y curado las
oportunidades de transformar la biomasa de América Latina y el Caribe en
productos de valor. En cuatro años de operación construyó una plataforma
completa, en tres idiomas, con un flujo editorial riguroso, pero publicó 19
oportunidades. Esta página reúne lo que las tres fases enseñaron, ordenado por
tema y no por fase. Cada lección se apoya en cifras de los informes y del propio
acervo, y termina con lo que convendría hacer distinto en una iniciativa
parecida. Es un balance autocrítico: buena parte de lo que se aprendió se aprendió
tarde. La cronología completa está en la [historia del proyecto](project-history.md).

## Comunidad y curación

**La curación experta fue lo que dio valor al catálogo y, a la vez, lo que frenó su
crecimiento.**

*Qué pasó.* El portal registró 230 cuentas y 101 contribuciones, de las que se
publicaron 19 tras 32 rondas de curación ([conteos de la base](../data/row-counts.csv),
[respaldo anonimizado](../data/README.md)). Las 24 postulaciones para ser
curador vinieron de 14 cuentas y se aceptaron 11. Todas menos una se presentaron
entre octubre de 2022 y marzo de 2023, en torno al lanzamiento. Ya en el primer
*crowdsourcing* la verificación de calidad tardaba entre una y cinco semanas por
registro, y de 38 registros ingresados solo 7 se habían curado
([II Informe, Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)). El
ritmo no cambió después: entre 2 y 6 oportunidades publicadas por año
([índice del corpus](../opportunities/index.csv)). El balance del cierre lo resume
así: construir una comunidad de contribuidores resultó más difícil que construir
la plataforma ([historia en el sitio](../site/history.py)).

*Qué haría distinto.* Dimensionar la curación antes que el software: cuántas
personas curadoras, con qué dedicación y con qué incentivo (reconocimiento,
autoría, vínculo institucional). Fijar indicadores de población del catálogo y
de tiempo de curación desde el primer día, como ya recomendaba la Fase 1, y
tratar una cola de borradores sin revisar como una alerta.

**Los primeros registros vienen de la red cercana, no de la convocatoria abierta.**

*Qué pasó.* De 16 contactos invitados a la primera convocatoria, solo dos
contribuyeron (los casos de cacao y teca). Los que declinaron dieron tres motivos:
desconocimiento del aplicativo, desconfianza sobre el uso de los datos y el bajo
número de registros existentes. Quienes sí contribuyeron dijeron que les dio
confianza el dominio `.bio`, la autoría USFQ–BID, la recomendación de un colega y
la garantía de la curación ([II Informe, Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)).
Nueve de las 19 oportunidades publicadas son de Ecuador, el país del equipo
([índice](../opportunities/index.csv)).

*Qué haría distinto.* Sembrar el catálogo con «campeones» de la red propia antes
del lanzamiento público, para que nadie llegue a un portal vacío, y planificar
desde el principio la salida de esa red hacia el resto de la región.

## Diseño del formulario

**Un formulario exhaustivo garantiza oportunidades comparables, pero deja fuera a
quien no tiene tiempo para completarlo.**

*Qué pasó.* La estructura pasó de nueve categorías a seis secciones (información
básica, proceso, escalabilidad, desarrollo sostenible, mercado y otras
consideraciones), con pistas, ejemplos y descripciones por campo. Solo los dos
casos de prueba produjeron 53 mejoras ([II Informe, Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)).
La Fase 1 ya reconocía como su mayor desafío equilibrar la flexibilidad para
acoger información innovadora con la estandarización. Sin embargo, el diseño
inicial pedía no superar cinco niveles de profundidad
([I Informe](../md/phase-1/i-informe-rg-t3439-p004-usfq.md)). En la Fase 2,
completar una oportunidad le llevaba a un especialista entre dos y tres horas,
con la información ya reunida ([primer informe, Fase 2](../md/phase-2/primerinforme-bid-fase02.md)).
Para generarla con IA hicieron falta 18 preguntas encadenadas por especie
([tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md)). En los talleres
de 2026 con el BID, la primera propuesta fue simplificar el perfil de
oportunidad ([historia en el sitio](../site/history.py)). El modelo completo está
en [Modelo de oportunidad](opportunity-model.md).

*Qué haría distinto.* Empezar con un perfil mínimo publicable (biomasa, proceso,
producto, madurez, evidencia) y dejar las secciones de mercado, escalabilidad y
regulación como ampliaciones opcionales que la curación o la comunidad pueden
completar después. Medir el tiempo de llenado con usuarios reales antes de
fijar el esquema.

## Traducción e idiomas

**La traducción automática sin revisión no puede tocar los nombres propios, y debe
quedar marcada como tal.**

*Qué pasó.* Al publicar, el portal traducía cada oportunidad con un servicio
automático. Esas traducciones nunca las revisaron especialistas. Alteró el nombre
científico en 8 de las 19 oportunidades («*Mauritia*» → «Mauricia»,
«*Moringa oleifera* Lam.» → «lámpara de moringa») y los nombres de empresas y
financiadores en 30 versiones («Ecovative Design» → «Diseño ecovativo»)
([bitácora](../log.md), [corpus](../opportunities/README.md)). El cierre tuvo que
restituir esos nombres desde la versión original en todas las páginas.

*Qué haría distinto.* Proteger del traductor los nombres científicos, las
organizaciones y las referencias. Etiquetar cada versión como original o
automática, visible para quien lee. Si hay revisión humana, empezar por los
campos que más se citan.

**Tres idiomas amplían el alcance, pero cuestan más de lo previsto y no garantizan
contribuciones en esos idiomas.**

*Qué pasó.* La Fase 1 consideró el multilingüismo condición para escalar, pero
reconoció que exigió una inversión importante del equipo técnico para traducir
etiquetas, pistas y mensajes ([II Informe, Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)).
El resultado: 17 de las 19 oportunidades se escribieron en inglés, 2 en español y
ninguna en portugués ([corpus](../opportunities/README.md)).

*Qué haría distinto.* Decidir el idioma de trabajo de la comunidad y traducir la
interfaz primero. Ofrecer el contenido en otros idiomas solo con la etiqueta de
traducción automática y con un circuito de revisión para lo más consultado.

## IA generativa

**La IA propone y los especialistas deciden; ninguna mejora de los *prompts*
eliminó las referencias inventadas.**

*Qué pasó.* En la Fase 2, 45 evaluaciones de especialistas sobre tres biomasas
por ronda dieron una calidad media aceptable (75,8 %). Refinar los *prompts*
mejoró la calidad un 4,8 %. El *few-shot* ayudó a un modelo (+4,4 puntos) y
perjudicó al otro (−6,8). La diferencia entre evaluadores (33,3 %) superó con
creces la diferencia entre modelos (0,9 %). Las referencias alucinadas
persistieron en todas las rondas ([segundo informe](../md/phase-2/segundoinforme-bid-fase02.md)).
El cierre lo comprobó de forma automática. Las 41 oportunidades generadas en
septiembre de 2025 incumplen el contrato de datos del portal. En una muestra de 30
referencias con DOI no se pudo verificar ninguna: 19 DOI eran de otros artículos
y 11 no existían ([código](../code/README.md)). Ninguna de las 19 oportunidades
publicadas procede del pipeline ([índice](../opportunities/index.csv)).

*Qué haría distinto.* Construir la verificación antes que la generación.
Primero, validar contra el esquema de destino. Después, comprobar cada
referencia en CrossRef o equivalentes. Por último, filtrar antes de que el
contenido llegue a la cola de curación. Calibrar a los evaluadores con ejemplos
por nivel de la rúbrica. El detalle está en [Pipeline de IA generativa](genai-pipeline.md).

**Mantener una estructura fija frente a modelos que cambian cada pocos meses
cuesta tanto como generar.**

*Qué pasó.* Los modelos producían caracteres inválidos en JSON y no respetaban
la estructura de campos. Hubo que exigir esquemas estrictos y validar cada
respuesta ([primer informe, Fase 2](../md/phase-2/primerinforme-bid-fase02.md)).
Los modelos se actualizaron durante el proyecto, así que los resultados solo
valen para las versiones vigentes hasta octubre de 2025
([segundo informe](../md/phase-2/segundoinforme-bid-fase02.md),
[tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md)). Un error de
conversión guardaba la disponibilidad anual como 365 «días» por defecto. En
realidad, el portal esperaba un campo de 12 bits de meses ([código](../code/README.md)).

*Qué haría distinto.* Tratar el esquema de destino como un contrato versionado
con pruebas automáticas. Aislar al proveedor del modelo detrás de una interfaz
(como hizo el pipeline). Fechar cada resultado con el modelo y la versión que lo
produjo.

**El contenido sintético debe distinguirse del humano en cada registro.**

*Qué pasó.* El pipeline cargaba sus borradores con una cuenta propia y en estado
de borrador, de modo que pasaran por la curación ([tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md)).
Pero el lector final no veía ninguna etiqueta. Los talleres de 2026 plantearon
etiquetas explícitas de contenido humano y sintético ([historia en el sitio](../site/history.py)).
El corpus del cierre lo resuelve con los campos `contribution` (`human` o `ai`) y
`translation` (`original` o `automatic`) ([esquema](../CLAUDE.md)).

*Qué haría distinto.* Hacer que la procedencia (humana, IA, traducción
automática; curada o pendiente) sea un campo obligatorio del modelo de datos y
visible en la interfaz desde el primer día.

## Preservación

**Las plataformas son frágiles: lo que no se archiva en formatos abiertos y bajo
custodia institucional se pierde.**

*Qué pasó.* Los cuatro repositorios del portal en la organización `EL-BID`
(frontend, backend, cargador de catálogos y documentación) fueron públicos hasta
al menos mayo de 2023. Desde 2024 devolvían «no encontrado», y ni Software Heritage
ni el Internet Archive guardaban copia. La Fase 1 los había creado con integración
continua ([I Informe](../md/phase-1/i-informe-rg-t3439-p004-usfq.md)), pero nadie del
equipo que operaba el portal sabía dónde estaban. Durante meses se trabajó como si se
hubieran perdido: el frontend se reconstruyó de los *source maps* que el portal seguía
publicando, el contrato de la API se dedujo de él (49 de sus 70 rutas), el
significado de los campos de la base se infirió ([datos](../data/README.md)) y se
preparó un rescate del backend desde la cuenta de AWS. En noviembre de 2026 el BID
confirmó que los conservaba archivados como privados y facilitó una copia completa
([portal](../code/portal/README.md)). Un repositorio privado y uno borrado se ven
igual desde fuera.
El artículo del blog del BID que presentó el portal sobrevive solo en el Internet
Archive ([README](../README.md)). Del portal mismo, el archivo web conservó la
portada pero ninguna oportunidad, porque se cargaban desde una API autenticada. El
dominio `.bio`, que los contribuidores citaban como señal de confianza, vence el
13 de diciembre de 2026 ([datos](../data/README.md)).

*Qué haría distinto.* Depositar el código en un repositorio bajo custodia
institucional, con una política explícita de visibilidad y archivo, y registrarlo
en Software Heritage desde el primer *commit*. Cuando un repositorio se archiva o
se hace privado, dejarlo anotado donde lo encuentre quien opere el sistema después
(su documentación, el propio sitio) y preguntar primero a quien lo custodia antes
de dar algo por perdido. Publicar periódicamente una
exportación del contenido en formatos abiertos (Markdown, CSV, SQL), legible sin
la plataforma. Servir el contenido público también como páginas estáticas, que
los archivos web sí capturan. Es lo que hizo el cierre, al final; la
[Fase 3](phase-3-closure.md) y la [arquitectura del portal](portal-architecture.md)
lo detallan.

## Datos personales

**Lo que no se recoge no hay que anonimizarlo después.**

*Qué pasó.* El portal guardaba de cada cuenta el correo, el nombre, la
institución, el teléfono, las redes y una foto de Gravatar derivada del correo
([II Informe, Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md)). Publicar
la base exigió seudonimizar las 230 cuentas y conservar solo el rol, el idioma y el
año de alta (el país y el mes, combinados con el rol, todavía identificaban a muchas
personas). También hubo que excluir las 82 contribuciones nunca
publicadas y borrar los comentarios de curación y las motivaciones de las
postulaciones ([datos](../data/README.md)). La documentación pasó por 98
sustituciones de nombres por roles, la retirada de una lista de contactos y de 45
imágenes con personas o datos personales ([bitácora](../log.md)). El código del
pipeline entró sin historial de git ([código](../code/README.md)).

*Qué haría distinto.* Pedir solo los datos que el servicio necesita. Separar
desde el diseño el perfil público del privado. Registrar el consentimiento para
atribuir la autoría. Prever una exportación pública seudonimizada como parte del
producto, no como tarea del cierre.

## Para quien retome el acervo

- Leer primero el [esquema del acervo](../CLAUDE.md) y la
  [guía de contribución](../CONTRIBUTING.md): explican las capas, el front-matter
  y las reglas de publicación.
- No editar a mano las páginas de `opportunities/`. Se regeneran desde
  `raw/portal-export/` con `opportunities/build.py` y se verifican con
  `opportunities/check.py` ([corpus](../opportunities/README.md)).
- Marcar siempre la procedencia de lo nuevo (`contribution`, `translation`) y
  conservar los nombres propios de la versión original.
- Antes de reutilizar el pipeline, pasar sus salidas por los revisores de
  contrato y de referencias ([código](../code/README.md)) y por la
  [metodología de curación](curation-methodology.md).
- Para volver a desplegar el portal, partir de su [código original](../code/portal/README.md),
  de la [guía de despliegue](portal-architecture.md) y del [respaldo anonimizado](../data/README.md). Y antes de escribir código,
  asegurar la red de curadores y un perfil de oportunidad más simple.
- Los términos del dominio están en el [glosario](glossary.md).

## Fuentes

- [I Informe de la Fase 1](../md/phase-1/i-informe-rg-t3439-p004-usfq.md) y
  [II Informe de la Fase 1](../md/phase-1/ii-informe-rg-t3439-p004-usfq.md) (lecciones aprendidas, §4).
- [Primer informe](../md/phase-2/primerinforme-bid-fase02.md),
  [segundo informe](../md/phase-2/segundoinforme-bid-fase02.md) y
  [tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md) de la Fase 2.
- [Bitácora del cierre](../log.md), [README del repositorio](../README.md).
- [`code/README.md`](../code/README.md), [`code/portal/README.md`](../code/portal/README.md).
- [`data/README.md`](../data/README.md), [`data/row-counts.csv`](../data/row-counts.csv).
- [`opportunities/README.md`](../opportunities/README.md), [`opportunities/index.csv`](../opportunities/index.csv).
- [`site/history.py`](../site/history.py) (sección «Lo que deja»).

## Véase también

- [Historia del proyecto](project-history.md)
- [Fase 1 · Construcción del portal](phase-1-portal.md)
- [Fase 2 · IA generativa](phase-2-genai.md)
- [Fase 3 · Cierre y legado](phase-3-closure.md)
- [Metodología de curación](curation-methodology.md)
- [Modelo de oportunidad](opportunity-model.md)
- [Pipeline de IA generativa](genai-pipeline.md)
- [Webinario BID–USFQ 2026](webinar-2026.md)
- [Arquitectura del portal](portal-architecture.md)
- [Glosario](glossary.md)
