# wiki/

Páginas de entidad del acervo de Transformar.bio: una por tema, enlazadas entre sí y
con sus fuentes en [`md/`](../md/), [`raw/`](../raw/) y [`data/`](../data/). Se leen
en GitHub o abriendo el repositorio como vault de [Obsidian](https://obsidian.md/),
que muestra además el grafo de relaciones y los enlaces entrantes.

**Para empezar:** [Historia del proyecto](project-history.md).

| Página | Tema |
|---|---|
| [Historia del proyecto](project-history.md) | De la cooperación técnica de 2019 al cierre de 2026 |
| [Fase 1 · Construcción del portal](phase-1-portal.md) | Investigación, diseño y lanzamiento (2022–2023) |
| [Fase 2 · IA generativa](phase-2-genai.md) | El experimento con modelos de lenguaje (2024–2026) |
| [Fase 3 · Cierre y legado](phase-3-closure.md) | Qué se preservó, cómo y dónde (2026) |
| [Metodología de curación](curation-methodology.md) | Contribuir, curar, traducir y valorar una oportunidad |
| [Qué es una oportunidad](opportunity-model.md) | Las seis secciones y sus campos |
| [Pipeline de IA generativa](genai-pipeline.md) | Arquitectura, ejecución y resultados |
| [Webinario BID–USFQ 2026](webinar-2026.md) | La presentación pública de los resultados de la Fase 2 |
| [Lecciones aprendidas](lessons-learned.md) | Lo que deja el proyecto a quien emprenda algo parecido |
| [Arquitectura del portal y guía de despliegue](portal-architecture.md) | Cómo estaba construido y cómo restaurar su base |
| [Glosario](glossary.md) | Términos del proyecto |

El catálogo completo del acervo, con índices del corpus por especie, país, TRL y
ODS, está en [`index.md`](../index.md). Las convenciones para escribir o ampliar estas
páginas, en [`CLAUDE.md`](../CLAUDE.md).

## Herramientas

| Script | Qué hace |
|---|---|
| [`build_index.py`](build_index.py) | Regenera [`index.md`](../index.md) desde el front-matter de las páginas |
| [`check.py`](check.py) | Revisión final: front-matter, enlaces rotos en todo el repositorio y páginas huérfanas |
| [`impact.py`](impact.py) | Tras añadir, cambiar o retirar fuentes: qué páginas revisar, qué documentos falta integrar y qué cifras del texto quedaron viejas (contra [`facts.json`](facts.json)) |

Usan solo la biblioteca estándar de Python; `build_index.py` y `check.py` corren en el workflow
[`docs.yml`](../.github/workflows/docs.yml).
