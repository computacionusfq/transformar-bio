# md/

Conversiones a Markdown de los documentos publicables de las Fases 1 y 2, una por
documento, en [`phase-1/`](phase-1/) y [`phase-2/`](phase-2/). Son la capa que la
wiki lee y cita.

Se convirtieron con [docling](https://github.com/docling-project/docling), que
conserva títulos, listas, **tablas** (TableFormer) e **imágenes**; el texto de las
páginas escaneadas se reconoce por OCR. Las imágenes están en `phase-N/img/<documento>/`
(WebP, enlaces relativos que funcionan en GitHub y en Obsidian). En los documentos
visuales —presentaciones, diseños de la web, manual de marca, diagramas— cada página
también se publica como imagen, al final, en «Páginas del documento».

**Imágenes retiradas.** Antes de publicar, cada imagen se revisó en local con el
framework Vision de macOS: se retiraron las que muestran personas, las que contienen
nombres, correos o teléfonos y los códigos QR que llevan a perfiles personales. En su
lugar queda una nota («*[Imagen retirada: muestra a personas.]*»).

Cada archivo empieza con su procedencia en el front-matter:

| Campo | Contenido |
|---|---|
| `title`, `phase`, `type`, `date` | Documento, fase (1 o 2), formato y fecha del original |
| `original` | Ruta del original en `raw/`, o «no publicado» si nombra a personas o trae datos de contacto |
| `conversion` | Herramienta y versión (docling) |
| `images`, `images_withheld` | Imágenes publicadas y retiradas |
| `redactions` | Cuántos datos personales se sustituyeron |
| `selection` | Por qué se publica |

**Redacción.** Los correos, teléfonos y números de identificación se sustituyen por
marcas («[correo redactado]»), los nombres de las personas del proyecto por su rol
(«[evaluador experto]», «[persona entrevistada]») y las secciones de contactos se
retiran enteras. Los autores de la literatura citada no se tocan.

*Generado; no editar a mano: los cambios se hacen en el proceso de selección y se regenera.*
