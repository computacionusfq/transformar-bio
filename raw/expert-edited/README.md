# raw/expert-edited/

Oportunidades **con edición experta, no publicadas en el portal**.

Al cerrar el portal quedaban contribuciones que la curación experta había devuelto
con cambios pedidos y que no se reenviaron corregidas antes del corte de curación
(15 de noviembre de 2026). No se publicaron, y por eso no están en
[`portal-export/`](../portal-export/). Para que el trabajo no se perdiera, se
conservan aquí con las correcciones que la revisión experta indicó en su última
ronda, y siempre **separadas de las publicadas**. La misma curación experta validó
después las ediciones (18 de noviembre de 2026): confirmó o corrigió cada campo
editado, respondió las preguntas abiertas y aportó referencias nuevas. Sobre las páginas
finales hizo una última revisión (21 de noviembre de 2026), cuyas correcciones están en
`2026-11-21/`, y una última revisión (30 de noviembre de 2026), con una corrección de terminología y
nuevas observaciones sobre lo que queda abierto, que entra en `2026-11-30/`, la carpeta
vigente.

| Carpeta | Contenido |
|---|---|
| `<fecha>/expert-edited-transformations.json` | Un registro por oportunidad e idioma, con la misma forma que los de `portal-export/` |
| `<fecha>/edit-info.json` | Qué es, de dónde sale y cuántos registros trae |
| `<fecha>/img/` | Las imágenes, que vivían en el dominio del portal |
| `<fecha>/SHA256SUMS` | Integridad: `shasum -a 256 -c SHA256SUMS` |

Como el resto de `raw/`, cada carpeta fechada es inmutable: una versión nueva entra
como carpeta nueva.

## Qué distingue a estos registros

En `provenance`:

| Campo | Significado |
|---|---|
| `status: "expert-edited"` | No se publicó en el portal |
| `portal_status` | Estado en que quedó en el portal (`CHANGES_REQUESTED`: devuelta con cambios pedidos) |
| `reviewed_at`, `reviewer_role` | Fecha de la revisión experta que se aplicó y rol de quien la hizo |
| `validated_at` | Fecha en que esa curación experta validó las ediciones (desde `2026-11-20/`) |
| `curation_rounds` | Rondas de curación que tuvo |
| `edited_fields` | Cada campo que difiere de lo que se envió al portal, con el tipo de edición |
| `review_notes` | Por sección, lo que la revisión dejó pendiente y solo puede completar quien contribuyó |
| `translation`, `translated_by` | `automatic` y `archive`: la traducción a los otros dos idiomas se hizo al preparar el archivo, no en el portal, y nadie la revisó |

Tipos de edición (`edited_fields[].kind`):

- `expert`: aplica una observación de la revisión experta;
- `editorial`: ortografía, marcadores como «n/a» o texto que el portal había partido por las comas, sin cambiar el contenido;
- `privacy`: se retiraron enlaces a archivos personales o parámetros de seguimiento.

Las evidencias que añadió la revisión llevan `added_by: "expert-review"`.

## Qué no son

No son oportunidades curadas y aprobadas en el portal: no pasaron allí la curación,
y quien las contribuyó no ha revisado las ediciones (la validación es de la curación
experta, no de la autoría). `2026-11-15/` es la versión anterior a esa validación; los
generadores usan siempre la carpeta más reciente. Las cifras del acervo (oportunidades
publicadas, países, evidencias) no las cuentan. Si alguna llega a publicarse, la
versión publicada sustituye a esta: los generadores descartan de aquí cualquier
oportunidad que figure en la instantánea del portal.

Las páginas generadas están en
[`opportunities/expert-edited/`](../../opportunities/README.md).
