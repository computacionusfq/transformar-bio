---
title: "Fase 3 · Cierre y legado"
type: phase
summary: "Cierre ordenado del portal en 2026: qué se preserva, dónde, con qué criterios de publicación y cómo se curaron las últimas contribuciones."
period: "2026"
sources:
  - README.md
  - log.md
  - opportunities/README.md
  - raw/README.md
  - raw/MANIFEST.csv
  - md/README.md
  - code/README.md
  - code/portal/README.md
  - data/README.md
  - data/row-counts.csv
  - site/README.md
  - site/history.py
updated: 2026-11-20
---

# Fase 3 · Cierre y legado

La Fase 3 (2026) es el cierre ordenado de transformar.bio. Tras el experimento con
inteligencia artificial generativa de la [Fase 2](phase-2-genai.md) y una serie de
talleres sobre el futuro de la plataforma, el Banco Interamericano de Desarrollo (BID)
y la Universidad San Francisco de Quito (USFQ) decidieron dejar de operar el portal
dinámico y preservar su contenido en formatos abiertos. La fase cura las últimas
contribuciones pendientes, con corte el 15 de noviembre de 2026, y traslada a un
repositorio público —cuyo hogar permanente es la organización `EL-BID` de GitHub— el
catálogo de oportunidades en tres idiomas, la documentación pública de las Fases 1 y
2, el código que sobrevivió, un respaldo anonimizado de la base de datos y un sitio
estático de archivo que reemplaza al portal.

## Por qué se cierra

Después del webinario BID–USFQ del 18 de marzo de 2026, que presentó los resultados
de la Fase 2 ([webinario de 2026](webinar-2026.md)), el BID y la USFQ abrieron una
reflexión sobre el papel del portal en la era de la IA. En talleres celebrados durante
el primer semestre de 2026 se discutieron perfiles de oportunidad más simples, etiquetas
explícitas para el contenido humano y el sintético, qué resultados publicar y si tenía
sentido seguir operando un portal dinámico ([`site/history.py`](../site/history.py)).

El balance fue doble. Por un lado, en sus años de operación el portal había publicado
19 oportunidades a partir de 230 cuentas registradas: la curación por especialistas
garantizaba la calidad, pero el número de contribuciones no alcanzó la escala
esperada. Por otro, una plataforma dinámica depende de servidores, cuentas de
autenticación y un dominio que alguien debe mantener; los repositorios originales de
su código ya no estaban a la vista: se habían archivado como privados. La decisión, conjunta, fue
cerrar de forma ordenada: conservar todo lo publicable en Markdown, CSV y SQL, que se
leen sin la plataforma, y sustituir el portal por un archivo estático.

## Qué se preserva y dónde

| Componente | Carpeta | Contenido |
|---|---|---|
| Corpus de oportunidades | [`opportunities/`](../opportunities/README.md) | Las 19 oportunidades publicadas, una página Markdown por oportunidad e idioma (57 páginas), generadas desde una instantánea inmutable en [`raw/portal-export/`](../raw/README.md) |
| Ediciones expertas | [`opportunities/expert-edited/`](../opportunities/expert-edited/index.csv) | Tres contribuciones curadas con cambios pedidos y no reenviadas antes del cierre, con las correcciones de la curación validadas; no publicadas en el portal (9 páginas) |
| Documentos de las Fases 1 y 2 | [`raw/`](../raw/README.md) y [`md/`](../md/README.md) | 40 documentos públicos: 32 originales y 40 conversiones a Markdown con tablas e imágenes |
| Código | [`code/`](../code/README.md) | Los cuatro repositorios originales del portal (frontend, API, carga de catálogos y documentación) y el pipeline de IA generativa de la Fase 2 |
| Datos | [`data/`](../data/README.md) | Respaldo anonimizado de la base de datos, con esquema y diccionario |
| Sitio de archivo | [`site/`](../site/README.md) | Generador del sitio estático publicado en GitHub Pages |
| Conocimiento | `wiki/` | Estas páginas: historia, fases, metodología y lecciones |

**El corpus.** Cada oportunidad se publica en inglés, español y portugués con un
front-matter que recoge especie, material, productos, país, madurez tecnológica,
Objetivos de Desarrollo Sostenible y procedencia. Diecisiete se escribieron en inglés
y dos en español; las demás versiones son traducciones automáticas del portal que
ningún especialista revisó, y se marcan explícitamente como tales. Durante el cierre se
detectó que esa traducción había alterado nombres científicos en 8 de las 19
oportunidades y nombres de empresas y financiadores en 30 versiones; las páginas
muestran ahora en todos los idiomas el nombre de la versión original. Las 44
evidencias documentales de las versiones originales se comprobaron una por una: 20
tienen DOI y 5 copia en el Internet Archive ([corpus](../opportunities/README.md),
[bitácora](../log.md)).

**La documentación.** De los 2.384 archivos originales de las dos fases se
seleccionaron 40 documentos públicos: informes, guías de curación, diseños,
presentaciones y los informes generados por los modelos de lenguaje en la Fase 2. De
32 se publica el original, limpio de autores en los metadatos y de comentarios de
revisión; de 8 solo la conversión, porque el original nombra a personas o trae datos
de contacto. Las imágenes se revisaron una a una: se publicaron 384 y se retiraron 45
que mostraban personas o datos personales ([`MANIFEST.csv`](../raw/MANIFEST.csv),
[`md/`](../md/README.md)).

**El código.** Los cuatro repositorios originales del portal (frontend, backend,
cargador de catálogos y documentación) dejaron de estar disponibles en 2024 y ningún
archivo de software conservaba copia. Mientras se averiguaba su paradero, el frontend se
recuperó en julio de 2026 de los *source maps* que el portal en producción seguía
publicando: un *source map* lleva embebido el código fuente original, de modo que se
obtuvieron sus archivos con su estructura de carpetas, no una descompilación, y de él
se dedujeron 49 rutas de la API. El backend parecía perdido, y su rescate desde la
cuenta de AWS se planificó antes del apagado. No hizo falta: el BID conservaba los
cuatro repositorios archivados como privados y facilitó una copia en noviembre de
2026. Entra completa, sin historial de git; coincide con lo que estaba en producción
(el frontend reconstruido, archivo por archivo, y el esquema de la base, objeto por
objeto) e incluye la infraestructura declarada como código y la documentación de
despliegue. El repositorio entrega ese material, no un portal desplegado: el código es
de 2022–2023 y volver a ponerlo en línea exige actualizar sus entornos de ejecución.
El pipeline de IA de la Fase 2 entra completo pero sin su historial de
git, que podía arrastrar claves de versiones anteriores
([`code/`](../code/README.md), [`code/portal/`](../code/portal/README.md),
[arquitectura del portal](portal-architecture.md), [pipeline de IA](genai-pipeline.md)).

**Los datos.** El respaldo público conserva la estructura completa de la base
(27 tablas, 15 vistas, 3 funciones), las oportunidades publicadas con sus catálogos y
el flujo editorial. Las 230 cuentas están seudonimizadas, con solo rol, idioma y año de
alta; las 82 contribuciones que nunca se publicaron se excluyen por ser trabajo
no publicado de sus autores; las 32 rondas de curación se conservan sin los
comentarios de quienes curaron, y las 24 postulaciones a curador sin su motivación. Un
verificador comprueba que no quede ningún valor personal original y que el volcado se
restaura sin errores. El respaldo íntegro, con datos personales, no se publica: se
entrega cifrado al BID por un canal aparte ([`data/`](../data/README.md)).

**El sitio de archivo.** Un generador en Python, sin dependencias externas, produce un
sitio estático con la identidad visual del portal: portada, historia, metodología,
pipeline de IA, guía del acervo y un catálogo filtrable con una ficha por oportunidad
en tres idiomas. Redirige las direcciones del portal antiguo a sus equivalentes, no
usa cookies ni recursos de terceros y, al alojarse en GitHub Pages, no requiere servidores
propios y sigue en línea aunque expire el dominio `transformar.bio`, cuyo registro
vence el 13 de diciembre de 2026 ([`site/`](../site/README.md)).

## Criterios de publicación

El repositorio aplica las reglas del cierre y la Guía de publicación de herramientas
digitales del BID:

- **Solo contenido público.** Se publican informes finales, productos aprobados,
  metodología y presentaciones; nunca documentos
  contractuales ni financieros.
- **Roles en lugar de nombres.** Las personas del proyecto, las entrevistadas y las
  evaluadoras se identifican por su rol («evaluador experto», «persona
  entrevistada»); los autores de la literatura citada no se tocan
  ([`md/`](../md/README.md)).
- **Sin datos personales.** Correos, teléfonos y números de identificación se
  sustituyen por marcas de redacción; las listas de contactos se retiran enteras; las
  imágenes con personas o códigos QR a perfiles personales se retiran.
- **Sin claves.** El código entra sin historial de git y todo el árbol pasa `gitleaks`
  sin hallazgos ([bitácora](../log.md)).
- **Licencias abiertas.** El código, bajo la Licencia de Software de Código Abierto
  del BID; los contenidos y los datos, bajo CC BY 4.0 ([README](../README.md)).

## Curación final

El portal siguió recibiendo contribuciones hasta 2026: tres de las 19 oportunidades
publicadas se curaron ese año. Para que el corpus reflejara el estado final del
catálogo, la Fase 3 incluyó la curación de las contribuciones que quedaban en espera,
a cargo de una especialista de la USFQ, con un corte el 15 de noviembre de 2026.

Las tres contribuciones en espera se curaron el 20 de octubre y las tres recibieron
**cambios pedidos**: la curación encontró campos invertidos o incompletos, evidencias
que no respaldaban lo afirmado, contribuciones a la economía circular que no lo eran y
riesgos o residuos sin analizar. Ninguna se reenvió corregida antes del corte, y una
cuarta contribución anunciada no llegó a registrarse. **El portal cerró con 19
oportunidades publicadas.**

Para que ese trabajo no se perdiera, y con la conformidad del BID, las tres se
conservan aparte como **«edición experta, no publicada en el portal»**: el texto de la
contribución con las correcciones de la curación aplicadas, una nota con lo que quedó
pendiente y las referencias que la revisión añadió. La especialista validó campo por
campo cada edición el 18 de noviembre y completó para cada una el cuestionario de
evaluación del portal. Están en
[`opportunities/expert-edited/`](../opportunities/expert-edited/index.csv), salen de
[`raw/expert-edited/`](../raw/expert-edited/README.md) y no se cuentan entre las
publicadas: cada página lo advierte, su front-matter lleva `status: "expert-edited"` y
el sitio de archivo las muestra en una sección propia. El procedimiento de curación es
el descrito en [metodología de curación](curation-methodology.md).

## El hogar permanente

El repositorio se entrega en la organización `EL-BID` de GitHub, la misma que alojó
los repositorios originales del portal, con un espejo en la USFQ. Sigue la plantilla
oficial de README de la iniciativa Código para el Desarrollo del BID, incluye código de
conducta, guía de contribución e inventario de licencias de terceros, y se somete al
análisis de calidad y de secretos que exige la guía antes de hacerse público. Su
estructura sigue el patrón *LLM Wiki*: fuentes inmutables en `raw/`, conversiones en
`md/`, conocimiento en `wiki/` y `opportunities/`, y una [bitácora](../log.md) que
registra cada paso del cierre. Todo es Markdown, CSV y SQL estándar, legible sin
herramientas especiales y reutilizable por personas o por asistentes de IA.

## Fuentes

- [README del repositorio](../README.md) y [bitácora del cierre](../log.md)
- [Corpus de oportunidades](../opportunities/README.md) e [índice](../opportunities/index.csv)
- [Fuentes originales](../raw/README.md) y [manifiesto de documentos](../raw/MANIFEST.csv)
- [Conversiones a Markdown](../md/README.md)
- [Código](../code/README.md) y [código del portal](../code/portal/README.md)
- [Respaldo anonimizado](../data/README.md) y [conteos de filas](../data/row-counts.csv)
- [Sitio de archivo](../site/README.md)

## Véase también

- [Historia del proyecto](project-history.md)
- [Fase 1 · Construcción del portal](phase-1-portal.md)
- [Fase 2 · IA generativa](phase-2-genai.md)
- [Arquitectura del portal](portal-architecture.md)
- [Metodología de curación](curation-methodology.md)
- [Lecciones aprendidas](lessons-learned.md)
