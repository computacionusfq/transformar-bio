# Bitácora del cierre

Registro cronológico de la migración del acervo: qué se exportó, convirtió y
publicó, y cuándo. Solo se añaden entradas al final; las anteriores no se
editan.

---

## 2026-10-14 — Estructura inicial

Se crea la estructura del repositorio según el WP4 de la propuesta: `wiki/`,
`opportunities/{en,es,pt}/`, `md/`, `raw/`, `code/{portal,genai-pipeline}/`,
`data/` y `site/`. README sobre la plantilla oficial de EL-BID. Todavía no hay
contenido.

## 2026-10-15 — Corpus de oportunidades

Instantánea `raw/portal-export/2026-10-15/`: 19 oportunidades publicadas en el
portal, en inglés, español y portugués. Páginas regeneradas en
`opportunities/{en,es,pt}/` e `opportunities/index.csv`.

## 2026-10-15 — Respaldo anonimizado de la base de datos

`data/`: volcado de la base del portal (27 tablas, 15 vistas, 3 funciones) con
las 19 oportunidades publicadas y sus catálogos íntegros. Las 230 cuentas están
seudonimizadas; las 82 contribuciones nunca publicadas, excluidas; los
comentarios de curación y las motivaciones de las postulaciones, eliminados. Se
añaden el esquema, el diccionario de datos y los conteos. Verificado: ningún
valor personal original presente y restauración limpia.

## 2026-10-15 — Corrección de la disponibilidad anual

`annual_availability` es un campo de 12 bits, uno por mes, con enero en el bit
más significativo (según el frontend del portal), y no un número de días. Se
corrigen las páginas de `opportunities/` («Meses de disponibilidad») y el
diccionario de `data/`.

## 2026-10-15 — Sitio estático de archivo

`site/`: generador del sitio de GitHub Pages (`build.py`) con la identidad visual
del portal. Incluye portada, catálogo filtrable y una ficha por oportunidad en
tres idiomas (57 páginas), y redirige las direcciones del portal antiguo.
Workflow de publicación en `.github/workflows/pages.yml`. Sin datos personales;
sin cookies ni recursos de terceros.

## 2026-10-15 — Historia del proyecto en el sitio

`site/history.py` y `/{en,es,pt}/history.html`. Recoge el origen en las operaciones
del BID RG-T3439 y RG-T4005, las tres fases, el funcionamiento del portal, cifras
agregadas de la base y lecciones. Solo hechos públicos: sin contratos, montos ni
nombres de personas.

## 2026-10-15 — Metodología de curación en el sitio

`site/methodology.py` y `/{en,es,pt}/methodology.html`. Fuentes: la guía de calidad
de datos para curadores de la Fase 1, los formularios de contribución y curación
del portal (frontend recuperado) y los informes de evaluación de la Fase 2. Las
cifras de curación (rondas, tiempos, madurez tecnológica) se calculan del corpus en
cada construcción. Sin nombres de personas.

## 2026-10-15 — Páginas del pipeline de IA y guía del acervo

`/{en,es,pt}/pipeline.html`: el pipeline de IA generativa de la Fase 2, descrito
a partir de su código y de los informes, con sus limitaciones conocidas.
`/{en,es,pt}/archive.html`: cómo leer, buscar y reutilizar el repositorio y su
wiki. Se corrige en la portada, la historia y la metodología que los ejemplos de
few-shot procedían de la Fase 1: según el código, son ejemplos de camu camu
escritos para el pipeline.

## 2026-10-15 — Nombres científicos sin traducir

La traducción automática del portal alteró el nombre científico en 8 de las 19
oportunidades (por ejemplo, «Moringa oleifera Lam.» → «lámpara de moringa»,
«Mauritia» → «Mauricia», «Chenopodium» → «Quenopodium»). Las páginas de
`opportunities/` y del sitio muestran ahora en todos los idiomas el nombre de la
versión original, y también el material orgánico cuando es solo el nombre
científico (2 oportunidades). La instantánea de `raw/` no se modifica.

## 2026-10-15 — Conversor del corpus en el repositorio

El conversor de las instantáneas a páginas Markdown pasa a `opportunities/build.py`
(antes vivía fuera del repositorio). Las páginas regeneradas son idénticas salvo
el campo `generated_by`. Así, el corpus y el sitio se reconstruyen solo con el
contenido del repositorio.

## 2026-10-15 — Código del pipeline de IA generativa

`code/genai-pipeline/`: el pipeline de la Fase 2 (último commit `e83b4d1`,
17-mar-2026), sin historial de git, sin resultados generados ni la variante
experimental de agentes. Se sustituyeron el usuario de la base y el correo de la
cuenta de IA; no había claves ni contraseñas. Se completan las dependencias. El
detalle está en `code/README.md`.

## 2026-10-15 — Primer pase de gitleaks

`gitleaks dir .` (8.30.1) sobre todo el árbol: dos falsos positivos en
`code/genai-pipeline/docs/MIGRATION_GUIDE.md` (claves de ejemplo de 17 caracteres
en una guía histórica), sustituidos por `<your-openai-key>`. Resultado: sin hallazgos.

## 2026-10-15 — Capa de Claude Code del pipeline y corrección de meses

`code/genai-pipeline/claude_code_agents/`: rehecha a partir del experimento de
mar-2026. Las etapas ejecutan el código Python; dos agentes revisores con
herramientas deterministas (contrato del portal, verificación de referencias en
CrossRef) y un hook de seguridad. Probados con la salida real de la Fase 2: 41 de 41
oportunidades incumplen el contrato del portal y ninguna de 30 referencias con DOI se
pudo verificar. `format_converter.py` guarda ahora la disponibilidad anual como campo
de 12 bits de meses, no como días.

## 2026-10-15 — Verificación y evidencias del corpus

`opportunities/check.py` verifica los criterios de aceptación del corpus y corre en el
workflow `corpus.yml`. `opportunities/evidence.py` comprobó las 44 evidencias de las
versiones originales: ninguna rota (26 bloquean el acceso automatizado), 20 con DOI
—9 obtenidos de CrossRef a partir del identificador de ScienceDirect— y 5 con copia en
el Internet Archive; las páginas muestran ahora el DOI y la copia archivada. Los
nombres de empresas y financiadores, que la traducción automática había alterado en
30 versiones, se muestran como en el original.

## 2026-10-15 — Documentación de las Fases 1 y 2

Selección de los 2.384 originales con los criterios del cierre (solo contenido
público; nada contractual, financiero ni personal) y las decisiones del líder del
proyecto: nombres de personas sustituidos por roles, términos de referencia fuera
salvo autorización del BID, activos de diseño fuera, presentaciones dentro. Se
publican 42 documentos: 33 originales en `raw/phase-{1,2}/`, limpios de autores en
metadatos y de comentarios (texto idéntico al original), y 42 conversiones en
`md/phase-{1,2}/`, redactadas (98 sustituciones en 7 documentos y la lista de
contactos del II Informe retirada). `raw/MANIFEST.csv` lista lo publicado.

## 2026-10-15 — Documentación reconvertida con docling

Las 42 conversiones de `md/` se rehicieron con docling 2.139 desde los originales,
con tablas e imágenes. Las imágenes se revisaron en local (Vision de macOS): 398
publicadas en `md/phase-*/img/` y 45 retiradas por mostrar personas, contener datos
personales o ser códigos QR a perfiles personales. En los documentos visuales cada
página se publica también como imagen. Redacción y verificación como antes.

## 2026-10-15 — Repositorio conforme a la guía del BID

README completo según la plantilla oficial de `EL-BID`, con los reconocimientos y
exenciones de la licencia del BID, incluida la de servicios de IA. Se añaden
`LICENSE.md` (Licencia de Software de Código Abierto del BID; contenidos y datos bajo
CC BY 4.0, pendiente de confirmación del BID), `CODE_OF_CONDUCT.md`,
`CONTRIBUTING.md`, `sonar-project.properties` y los workflows de SonarQube y
Scorecard. `THIRD-PARTY-LICENSES.md` inventaría 173 dependencias de terceros, todas
de código abierto. El frontend del portal, recuperado de sus *source maps*, entra en
`code/portal/webapp/src/` (307 archivos propios, sin las copias de bibliotecas de
terceros) con el contrato de su API en `code/portal/API.md`. `gitleaks` limpio.

## 2026-10-15 — Respaldo anonimizado: diccionario completo y verificador público

`data/` se regeneró desde el respaldo íntegro más reciente. El diccionario describe
ahora también las columnas de las 15 vistas (315 columnas en total): las calculadas,
con texto propio; las que repiten una columna de su tabla, con la descripción de esa
columna. `data/verify.sh` comprueba sumas, restauración limpia, conteos, diccionario
completo y ausencia de correos reales, y el workflow `data.yml` lo ejecuta sobre un
PostgreSQL 14 limpio en cada cambio de `data/`.

## 2026-10-15 — Revisión de privacidad de la documentación publicada

La redacción de los documentos de las Fases 1 y 2 se amplió con dos reglas, a partir
de la revisión hecha al escribir la wiki: enumeraciones de nombres de pila sin
apellido («nombre, nombre y nombre») y enlaces a espacios personales en la nube, cuya
ruta lleva el usuario institucional de una persona. Se redactaron 5 enlaces en los
informes I y II de la Fase 1 y dos listas de nombres en documentos de la Fase 2; en el
original publicado del I Informe, el destino de esos hipervínculos se vació. La
presentación de la Fase 2 se publica ahora solo como conversión redactada. Quedan 32
originales y 42 conversiones; 397 imágenes publicadas y 46 retiradas. La verificación
comprueba ambas reglas.

## 2026-10-15 — Wiki y guía de despliegue

Se escribieron las 11 páginas de `wiki/`: historia del proyecto, las tres fases,
metodología de curación, modelo de una oportunidad, pipeline de IA, webinario de 2026,
lecciones aprendidas, arquitectura del portal y guía de despliegue, y glosario. El
catálogo `index.md` se genera con `wiki/build_index.py` e incluye índices del corpus
por clase de biomasa, tipo de fuente, país, TRL y ODS. `wiki/check.py` revisa el
front-matter, los enlaces de todo el repositorio y las páginas huérfanas; ambos corren
en el workflow `docs.yml`. Al contrastar fuentes se corrigieron el periodo de la
Fase 2 (2024–2026: la propuesta es de junio de 2024 y el primer informe de noviembre)
y la descripción de `Transformation.created_at` en el diccionario (es la fecha de alta
de la contribución, no la de publicación).

## 2026-10-15 — Sitio de archivo verificado para GitHub Pages

`site/check.py` verifica el sitio generado antes de cada publicación: 77 páginas y
2.080 enlaces y recursos internos resueltos, sin rutas absolutas (funciona en la raíz
de un dominio y bajo `/transformar-bio/`), sin recursos de terceros, las 19
oportunidades en tres idiomas y 12 redirecciones de direcciones del portal antiguo
probadas para los dos dominios. Corre en el workflow `pages.yml`. Se probó además
sirviendo el sitio bajo `/transformar-bio/`: 95 recursos sin errores.
`site/README.md` documenta las dos formas de llevar `transformar.bio` al archivo y
qué hacer antes de que el dominio venza.

## 2026-10-15 — Reprocesamiento incremental

Los generadores se ajustaron para reprocesar solo lo que cambia y retirar lo que deja de
corresponder:
- **Evidencias:** `opportunities/evidence.py` reutiliza lo ya comprobado y solo consulta las URL nuevas (`--refrescar` las revisa todas).
- **Wiki:** `wiki/impact.py` informa qué páginas citan fuentes añadidas, cambiadas o retiradas, qué documentos falta integrar en la wiki y qué cifras del texto quedaron desactualizadas respecto de `wiki/facts.json`.
- **Limpieza de los originales:** ahora es reproducible. Las hojas de cálculo conservan las fechas del original, de modo que reprocesar sin cambios deja el repositorio idéntico.

## 2026-10-16 — Versiones entregadas al BID de dos informes

El BID facilitó los informes de las Fases 1 y 2 tal como los recibió. Se comparó cada uno
con las copias del equipo: cinco eran idénticos y dos se sustituyeron.
- **I Informe de la Fase 1:** se publica la versión entregada (16 de octubre de 2022) en lugar
  del borrador de julio de 2022. El original pasa de `.docx` a `.pdf` y la conversión incluye la tabla de actores.
- **Informe final de la Fase 2:** se publica la conversión de la versión entregada, que es más completa e incluye el
  diagrama del pipeline. Sigue publicándose solo la conversión redactada.

Del informe inicial de la Fase 2 se mantiene la versión con conclusiones; del intermedio, la copia
del equipo, porque la entregada lleva un error en la fecha de la portada. La wiki fecha el I Informe en octubre de 2022.

## 2026-11-15 — Corte de curación: sin publicaciones nuevas y tres ediciones expertas

Al corte de curación el portal sigue con **19 oportunidades publicadas**: la instantánea
`raw/portal-export/2026-10-15/` continúa vigente. Desde entonces el único cambio en la base
fueron tres rondas de curación del 20 de octubre, que devolvieron con cambios pedidos las
tres contribuciones que esperaban revisión. Ninguna se reenvió corregida.

- **`data/`** se regeneró desde el respaldo de hoy. Como las contribuciones no publicadas y
  sus rondas no entran en la versión anonimizada, solo cambian la fecha del diccionario, el
  valor de una secuencia y el orden de unas filas; los conteos son los mismos.
- **Ediciones expertas (`raw/expert-edited/2026-11-15/`, `opportunities/expert-edited/`):**
  esas tres contribuciones se conservan con las correcciones que indicó la revisión experta,
  en tres idiomas y **separadas de las publicadas**. Cada página dice que no se publicó en el
  portal, qué campos se editaron y qué quedó pendiente. No cuentan en las cifras del acervo.
- `opportunities/build.py`, `check.py` y `evidence.py`, `wiki/build_index.py`, `wiki/impact.py`
  y el sitio (`site/build.py`, `site/check.py`) reconocen la carpeta nueva. Las 57 páginas
  publicadas no cambian.

**Enlaces independientes de la dirección del repositorio.** El sitio de archivo ya no lleva
escrita la dirección del repositorio: `site/repo.py` la deduce al construir (variable
`TRANSFORMAR_REPO_URL`, repositorio que ejecuta la CI, remoto `origin` y, en último caso, el
hogar permanente) y enlaza con la referencia `HEAD` en lugar del nombre de la rama.
`site/check.py` comprueba que los 606 enlaces del sitio al repositorio vayan a una sola
dirección y a rutas que existen; `wiki/check.py`, que ningún Markdown enlace al propio
repositorio con su dirección absoluta. El workflow del sitio construye y verifica siempre, y
publica solo cuando el repositorio es público.

El workflow de Scorecard (plantilla del BID) se omite mientras el repositorio sea privado y
vuelve a correr solo cuando sea público.

## 2026-11-20 — Código original del portal

El BID facilitó una copia de los cuatro repositorios originales del portal, que
conservaba archivados como privados en `EL-BID`: `transformar-webapp` y
`transformar-backend` (rama `develop`), `transformar-resource-uploader` y
`transformar-docs` (rama `master`). Entran completos en
`code/portal/{webapp,backend,resource-uploader,docs}/`, sin historial de git, y
sustituyen al frontend reconstruido desde los *source maps*.

Comprobado antes de importarlos: los 284 archivos de código de la reconstrucción
coinciden byte a byte con el original, y el esquema de `backend/src/db/sql/` define
los mismos 45 objetos que la base de producción, de modo que es el código que estaba
desplegado. `gitleaks` limpio; sin correos personales ni nombres de la lista de
personas. Se dejan fuera los seis retratos del equipo de 2022
(`webapp/src/assets/avatars/`), que solo usaba un componente no importado.

`code/portal/API.md` se genera ahora desde `backend/serverless.yml`: 70 rutas (el
frontend reconstruido permitía deducir 49) y 10 funciones sin ruta (disparadores de
Cognito, tareas programadas e invocación manual). `THIRD-PARTY-LICENSES.md` toma las
dependencias de los `package.json` y *lockfiles* originales (182 paquetes, sin
licencias que revisar). Actualizados el README, `code/`, la guía de despliegue, las
páginas de la Fase 3, lecciones aprendidas, historia y glosario, el sitio y el
índice, que incluye ahora una sección de código.

## 2026-11-20 — Ediciones expertas validadas

La especialista a cargo de la curación validó campo por campo las ediciones de las
tres contribuciones no publicadas en el portal (169, 213 y 228) y completó su
cuestionario de evaluación; el BID dio su conformidad a conservarlas como «edición
experta, no publicada en el portal». Sus correcciones y respuestas entran en una
carpeta nueva, `raw/expert-edited/2026-11-20/` (la del 15-nov se conserva), con las
referencias que aportó, verificadas en CrossRef. Las páginas de
`opportunities/expert-edited/` llevan ahora `validated_at` y el aviso de la
validación; la página de la Fase 3 de la wiki explica la curación final.

## 2026-11-20 — Respaldo final de la base de datos

Respaldo íntegro final de la base del portal, tomado después del corte de curación y
verificado por restauración (27 tablas con sus conteos). `data/` se regeneró a partir
de él y pasa `data/verify.sh`; el volcado anonimizado no cambia respecto del 15-nov:
la única diferencia en la base es un borrador nunca enviado a curación, que su autor
eliminó y que no formaba parte del respaldo público. El respaldo íntegro, cifrado, se
entrega al BID con el cierre del proyecto.

## 2026-11-20 — Dos documentos de la Fase 2 retirados

Antes de pedir al BID su conformidad con el contenido a publicar, se retiran dos
conversiones de la Fase 2: la presentación de seguimiento del proyecto y las notas de
trabajo sobre el uso de modelos de lenguaje («historia de los *prompts*»). Se borran sus
conversiones, sus imágenes y sus filas del manifiesto; las páginas de la wiki que las
citaban (Fase 2 y pipeline de IA generativa) ya no se apoyan en ellas. Quedan 40
documentos públicos: 32 con su original y 8 solo como conversión.

## 2026-11-21 — Sitio: catálogo de 22, enlaces e imágenes

La portada del sitio cuenta las 22 oportunidades curadas (19 publicadas en el portal y 3
con edición experta) y las lista junto a las demás; el README y la wiki distinguen entre
lo publicado en el portal y el catálogo del archivo. Las direcciones web escritas dentro
de los textos son enlaces. Las nueve oportunidades que solo tenían la imagen genérica del
portal muestran otra de la biblioteca del propio portal, elegida en el cierre
([`opportunities/pictures.csv`](opportunities/pictures.csv)); el sitio y las páginas
Markdown lo declaran. Un cotejo valor por valor con el portal en producción (sin cambios
desde la instantánea del 15-oct) mostró dos fallos en los valores de mercado, corregidos en
el sitio y en las páginas Markdown: los montos grandes salían en notación científica
(`3.4e+06`) y faltaba la barra de «por unidad» (`91.75 USD / 25 kg`).

## 2026-11-21 — Revisión final de la curación experta

La especialista a cargo de la curación revisó las páginas finales de las tres
contribuciones con edición experta y pidió correcciones, que entran en una carpeta
nueva, `raw/expert-edited/2026-11-21/` (las anteriores se conservan). En la 169:
«shiringa» en los retos logísticos, los equipos sin extrusora (el proceso usa bandejas
para formar las láminas), «valoriza» en lugar de «revaloriza» y la concordancia en el
análisis de mercado y la estructura de costos. En la 213, la corteza también como
materia prima en la descripción. En la 228, el material pasa a ser la fibra del
pseudotallo de banano (cambia el nombre de sus páginas), la descripción recoge la
secuencia del proceso y la limpieza va antes de la extracción. Como regla general, los
nombres científicos se muestran en el sitio en cursiva, con el género en mayúscula y el
epíteto en minúscula, en todas las oportunidades.

## 2026-11-30 — Terminología del proceso de la 228

A pedido de la especialista a cargo de la curación, en la descripción y en las
tecnologías de la 228 (fibra del pseudotallo de banano → geomanta) «extraction» pasa a
«isolation» (en español, «aislamiento»; en portugués, «isolamento»): la extracción es una
operación unitaria con solventes, y aquí las fibras se obtienen con un tratamiento
químico con NaOH al 15 %. Entra en una carpeta nueva, `raw/expert-edited/2026-11-30/`
(las anteriores se conservan); la 169 y la 213 no cambian, salvo la carpeta de la que
salen sus páginas.

## 2026-11-30 — Observaciones de la revisión experta en la 213 y la 169

La especialista a cargo de la curación precisó que sus observaciones sobre la 213 y la
169 se publican tal cual, como comentario de la revisión experta, sin información
nueva. Entran en «lo que queda abierto»: en la 213, el análisis de mercado no dice nada
sobre *Quassia amara*, los quasinoides ni otros tipos de insecticidas, y la contribución
no indica si el trabajo tiene alguna certificación concreta ni si el insecticida cumple
algún certificado de calidad; en la 169, falta un estudio de mercado de las láminas para
fundas o empaques. El texto de los autores no cambia. Como ambas revisiones son del
mismo día, `raw/expert-edited/2026-11-30/` se rehízo con las dos; la versión anterior de
esa carpeta queda en el historial.
