# CLAUDE.md — Esquema del acervo Transformar.bio

Este archivo es el **esquema de la wiki** (patrón *LLM Wiki*): las convenciones
que permiten a una persona o a un agente ampliar el acervo sin romperlo. Se
publica con el repositorio.

---

## Capas

| Capa | Carpeta | Regla |
|---|---|---|
| Fuentes | `raw/` | Inmutables. Nunca se editan; si una fuente cambia, entra como archivo nuevo |
| Conversión | `md/` | Un `.md` por fuente publicable de `raw/`, con su procedencia en el front-matter |
| Conocimiento | `wiki/`, `opportunities/` | Páginas de entidad enlazadas, redactadas desde `md/` y desde los datos |
| Código | `code/` | Copia de los repositorios de origen, sin historial ni datos personales ni claves. `code/portal/` es el original sin cambios (se vuelve a importar, no se edita; `API.md` es generado); los cambios al pipeline se documentan en `code/README.md` |
| Navegación | `index.md`, `log.md` | Catálogo y bitácora; se actualizan con cada cambio |

## Reglas de publicación

- **Nada contractual ni financiero**: ni contratos, ni presupuestos, ni pagos,
  ni tarifas.
- **Sin datos personales**: ni correos, ni teléfonos, ni datos de usuarios del
  portal. Los nombres de autores solo con su consentimiento.
- **Sin claves ni credenciales**, tampoco en el historial de git. Pasar
  `gitleaks` antes de cada commit.
- **Archivos grandes** (videos, binarios de diseño) no se versionan: se enlazan.

## Convenciones

- **Directorios en inglés**; contenido en el idioma de la fuente.
- **Enlaces Markdown estándar** (`[texto](ruta.md)`), nunca `[[wikilinks]]`:
  GitHub no los resuelve.
- **Nombres de archivo** en minúsculas, con guiones, sin tildes ni espacios.
- **Índices como páginas estáticas generadas**, no consultas Dataview.

## Front-matter de una oportunidad

Las páginas de `opportunities/` las genera `opportunities/build.py` (`python3 opportunities/build.py`) desde
`raw/portal-export/`. El nombre de archivo es `<id con 3 dígitos>-<material>-<producto>.md`,
derivado de la versión en inglés e idéntico en los tres idiomas.

| Campo | Contenido |
|---|---|
| `id` | Identificador de la oportunidad en el portal |
| `slug`, `title` | Nombre de archivo y título (material → productos) |
| `language`, `original_language` | `en` · `es` · `pt` |
| `translation` | `original` \| `automatic` (traducción automática del portal, sin revisión) |
| `contribution` | `human` \| `ai` (pipeline de IA generativa de la Fase 2) |
| `contributor_role` | Rol de quien contribuyó: `expert`, `contributor`, `administrator` |
| `species`, `common_names`, `organic_material` | La biomasa |
| `biomass_class`, `source_type`, `source_class`, `source_sub_class` | Clasificación de la fuente |
| `country`, `country_code` | Ubicación |
| `trl_eu` | Madurez tecnológica |
| `products_or_services`, `developed_technologies`, `industrial_applications` | La transformación |
| `sdgs` | Objetivos de Desarrollo Sostenible |
| `created_at`, `curated_at` | Alta en el portal y publicación tras la curación |
| `image`, `source`, `generated_by` | Imagen, instantánea de origen y generador |
| `image_chosen` | `true` si la imagen se eligió en el cierre: el portal mostraba su imagen genérica y se tomó una de su propia biblioteca (`code/portal/webapp/public/static/img/transformations/`), según [`opportunities/pictures.csv`](opportunities/pictures.csv) |

**Oportunidades con edición experta.** Las de `opportunities/expert-edited/` no se
publicaron en el portal: salen de `raw/expert-edited/` y llevan además `status:
"expert-edited"`, `portal_status`, `reviewed_at` (la revisión experta en el portal) y `validated_at` (la
validación de las ediciones por la curación experta), y nunca `curated_at`. Las publicadas
no llevan `status`. No se mezclan: una oportunidad está en una carpeta o en la otra, y
si llega a publicarse manda la versión publicada.

Los campos vacíos se omiten. Sin identificadores de usuario ni datos personales.
Los nombres propios (especie, empresas, financiadores) se toman siempre de la versión
original: la traducción automática del portal los alteraba. `python3 opportunities/check.py`
verifica todo lo anterior.

## Páginas de la wiki

Una página por entidad o concepto, en español, al estilo de un artículo de
enciclopedia: se entiende sola, enlaza a las demás y cita sus fuentes.

```
wiki/
  project-history.md        Historia del proyecto (2019–2026): página central
  phase-1-portal.md         Fase 1 · Construcción del portal (2022–2023)
  phase-2-genai.md          Fase 2 · IA generativa (2024–2026)
  phase-3-closure.md        Fase 3 · Cierre y legado (2026)
  curation-methodology.md   Cómo se contribuía, curaba y traducía una oportunidad
  opportunity-model.md      Qué es una oportunidad: las seis secciones y sus campos
  genai-pipeline.md         El pipeline de IA generativa: arquitectura y resultados
  webinar-2026.md           Webinario BID–USFQ del 18 de marzo de 2026
  lessons-learned.md        Lecciones aprendidas de las tres fases
  portal-architecture.md    Arquitectura del portal y guía de despliegue
  glossary.md               Términos: TRL, ODS, clases de biomasa, curación…
```

**Front-matter obligatorio**, que `wiki/check.py` valida y `index.md` lee:

```yaml
---
title: "Fase 1 · Construcción del portal"
type: phase          # overview | phase | concept | process | event | lessons | guide | glossary
summary: "Una línea de hasta 160 caracteres, para el índice."
period: "2022–2023"  # opcional
sources:             # rutas desde la raíz del repositorio
  - md/phase-1/i-informe-rg-t3439-p004-usfq.md
updated: 2026-10-15
---
```

**Cuerpo.** Empieza con un párrafo que resume la página. Las afirmaciones se apoyan
en las fuentes de `md/`, `raw/`, `data/` u `opportunities/`, enlazadas en el texto o
en una sección final `## Fuentes`. Cada página enlaza al menos a otra página de la
wiki y termina con `## Véase también`.

**Enlaces que funcionan en GitHub y en Obsidian:** Markdown estándar, relativos y con
extensión (`[Fase 2](phase-2-genai.md)`, `[informe](../md/phase-2/primerinforme-bid-fase02.md)`).
Nunca `[[wikilinks]]` ni anclas a encabezados de otra página (GitHub y Obsidian las
resuelven distinto).

**Nada depende de dónde viva el repositorio.** Entre páginas del acervo, siempre rutas
relativas: nunca la dirección de GitHub del propio repositorio (`wiki/check.py` lo
rechaza). El sitio de archivo sí necesita esa dirección para enlazar a las fuentes, y
no la lleva escrita: `site/repo.py` la deduce al construir (el repositorio que ejecuta
la CI o el remoto `origin`) y enlaza con la referencia `HEAD`. Si el repositorio cambia
de organización o de nombre, no hay nada que editar.

**Privacidad y alcance (reglas del cierre).** Las personas se nombran por su rol
(«la especialista del BID a cargo», «el equipo de la USFQ»), nunca por su nombre.
Nada contractual ni financiero: ni montos, ni pagos, ni horas, ni tarifas, ni
términos de contratos. Ni correos ni teléfonos. Las instituciones sí se nombran.

**Verificación:** `python3 wiki/check.py` comprueba el front-matter, que ningún
enlace relativo de ninguna página del repositorio esté roto y que ninguna página de
`wiki/`, `opportunities/` o `md/` quede huérfana (sin enlaces entrantes).
`python3 wiki/build_index.py` regenera `index.md`. Los dos corren en la CI.

## Operaciones: añadir, cambiar o retirar fuentes

El acervo se reprocesa de forma **incremental**: cada generador rehace solo lo que
cambió y borra lo que ya no corresponde. Lo generado (`opportunities/{en,es,pt}/`,
`index.md`, `raw/MANIFEST.csv`, `data/`, el sitio) nunca se edita a mano; la wiki sí,
porque la escriben personas o agentes.

| Operación | Pasos |
|---|---|
| **Añadir un documento** | Original en `raw/phase-N/<slug>.<ext>` (sin autores en los metadatos) y su conversión en `md/phase-N/<slug>.md` con el front-matter de procedencia, más su fila en `raw/MANIFEST.csv`. Después, **ingesta**: resumirlo e integrarlo en las páginas de `wiki/` que correspondan, citándolo en `sources:` |
| **Retirar un documento** | Borrar su original, su conversión, sus imágenes y su fila del manifiesto. `wiki/impact.py` dice qué páginas lo citaban y `wiki/check.py` falla hasta que se corrijan |
| **Nuevas oportunidades** | Una instantánea nueva en `raw/portal-export/<fecha>/` (las anteriores no se tocan) → `python3 opportunities/evidence.py` (solo consulta las evidencias nuevas) → `python3 opportunities/build.py` (rehace las páginas; las que ya no están en la instantánea desaparecen) → `check.py` |
| **Ediciones expertas** | Una carpeta nueva en `raw/expert-edited/<fecha>/` (ver su README) → `python3 opportunities/evidence.py` → `python3 opportunities/build.py` → `check.py`. Para retirarlas, borrar la carpeta de `raw/expert-edited/` y regenerar |
| **Después de cualquier cambio** | `python3 wiki/build_index.py` → `python3 wiki/impact.py` → revisar las páginas que señala y las cifras viejas → `python3 wiki/impact.py --actualizar` → `python3 wiki/check.py` → `python3 site/build.py && python3 site/check.py` |

**`wiki/impact.py`** compara con el último commit (o con `--ref <commit>`) e informa:
- las fuentes añadidas, cambiadas o retiradas;
- las páginas de la wiki que las citan;
- los documentos nuevos que ninguna página cita todavía;
- las cifras del acervo que cambiaron respecto de `wiki/facts.json` (oportunidades, países, documentos, imágenes, cuentas…), con cada línea del README, la wiki o el sitio donde aparece aún el valor anterior.

`wiki/facts.json` se actualiza con `--actualizar` una vez corregido el texto.

En el cierre de 2026, estos pasos los encadenó un orquestador del taller de la USFQ
que además seleccionaba, convertía y redactaba los documentos desde las fuentes
privadas. El repositorio no depende de él: todo lo anterior funciona con lo que hay aquí.
