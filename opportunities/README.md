# opportunities/

Corpus de oportunidades de transformación de biomasa publicadas en el portal
transformar.bio: **una página por oportunidad y por idioma**, con los mismos
nombres de archivo en las tres carpetas.

| Carpeta | Idioma | Procedencia |
|---|---|---|
| [`en/`](en/) | Inglés | Original en 17 de las 19 oportunidades |
| [`es/`](es/) | Español | Original en 2; traducción automática en el resto |
| [`pt/`](pt/) | Portugués | Traducción automática en todas |

Al publicar una oportunidad, el portal la traducía automáticamente a los otros
dos idiomas. Esas páginas llevan `translation: "automatic"` en el front-matter y
un aviso al principio: **no fueron revisadas por especialistas**.

[`index.csv`](index.csv) resume una fila por oportunidad (especie, material,
productos, país, TRL, ODS, idioma original).

**Imágenes.** Cada página muestra la imagen que tenía en el portal. Nueve oportunidades
solo tenían la imagen genérica del portal; en el cierre se eligió para cada una otra de
la biblioteca del propio portal, relacionada con su biomasa o su producto. La elección
y su motivo están en [`pictures.csv`](pictures.csv); esas páginas llevan
`image_chosen: true` y lo dicen bajo la imagen.

## Oportunidades con edición experta, no publicadas

La carpeta `expert-edited/` (con sus `en/`, `es/`, `pt/` e `index.csv`) guarda
aparte las contribuciones que **no llegaron a publicarse**: la curación experta las
devolvió con cambios pedidos y no se reenviaron antes del cierre del portal. Se
conservan con las correcciones de esa revisión, que la misma curación experta validó
el 18 de noviembre de 2026 (`validated_at`), tomadas de
[`raw/expert-edited/`](../raw/expert-edited/README.md).

Cada página lo dice al principio, lleva `status: "expert-edited"` en el front-matter,
enumera los campos editados y recoge lo que la revisión dejó pendiente. Sus
traducciones se hicieron al preparar el archivo, no en el portal. **No cuentan entre
las oportunidades publicadas** ni en las cifras del acervo.

## Herramientas

| Script | Qué hace |
|---|---|
| [`build.py`](build.py) | Genera las páginas desde la instantánea más reciente de `raw/portal-export/` y, aparte, las de `expert-edited/` desde `raw/expert-edited/` |
| [`check.py`](check.py) | Verifica los criterios de aceptación del corpus: tres idiomas por oportunidad, front-matter válido, procedencia coherente, enlaces e imágenes, sin datos personales, `index.csv` y sumas de la instantánea. Lo ejecuta el workflow `corpus.yml` |
| [`evidence.py`](evidence.py) | Comprueba cada evidencia: estado del enlace, DOI (también el de los enlaces de ScienceDirect, vía CrossRef) y copia en el Internet Archive. Escribe [`evidence.json`](evidence.json), que `build.py` usa para añadir el DOI y la copia archivada a cada evidencia |

**Lo que no se traduce.** La traducción automática del portal alteró nombres propios
(«*Mauritia*» → «Mauricia», «Ecovative Design» → «Diseño ecovativo»). Las páginas
muestran en todos los idiomas, tal como figuran en la versión original, el nombre
científico, el material orgánico cuando es solo el nombre científico, las empresas
referentes y los financiadores.

> **Páginas generadas** por [`build.py`](build.py) (`python3 opportunities/build.py`,
> solo biblioteca estándar). Se rehacen enteras desde la instantánea más reciente de
> [`raw/portal-export/`](../raw/portal-export/); no se editan a mano. El
> conocimiento que se construya sobre ellas va en [`wiki/`](../wiki/). La
> especificación del front-matter está en [`CLAUDE.md`](../CLAUDE.md).
