---
title: "Glosario"
type: glossary
summary: "Términos del acervo Transformar.bio: biomasa, fuentes, TRL, ODS, curación, roles, IA generativa y formatos del repositorio."
sources:
  - md/phase-1/faqs-espanol.md
  - md/phase-1/es-guia-de-calidad-de-datos-2503.md
  - md/phase-2/template-de-evaluacion.md
  - data/data-dictionary.md
  - data/README.md
  - raw/README.md
  - opportunities/README.md
  - code/portal/README.md
  - site/methodology.py
  - CLAUDE.md
  - README.md
  - log.md
updated: 2026-11-20
---

# Glosario

Este glosario reúne, en orden alfabético, los términos que se repiten en el acervo de
transformar.bio: los del modelo de oportunidad y sus catálogos, los del ciclo editorial
del portal, los del experimento con IA generativa de la Fase 2 y los de los formatos en
que se preservó el proyecto. Cada entrada remite a la página de la wiki que lo
desarrolla. Los nombres de tablas y campos de la base figuran en el
[diccionario de datos](../data/data-dictionary.md).

**Administrador** (`ADMINISTRATOR`). Rol del equipo del portal: mantenía los catálogos,
aceptaba o rechazaba las postulaciones a curador y también podía curar. Al cierre había
tres cuentas con este rol. → [Metodología de curación](curation-methodology.md)

**Alucinación.** Contenido que un modelo de lenguaje presenta como un hecho sin que lo
sea; en la Fase 2, sobre todo **referencias inventadas**: artículos inexistentes y DOI
que apuntaban a otra publicación. Disminuyeron con mejores prompts pero no
desaparecieron, y por eso los informes generados por modelos se conservan como
documentación del experimento, no como fuentes ([`raw/README.md`](../raw/README.md)).
→ [Fase 2](phase-2-genai.md)

**Bioma.** Catálogo de la sección de escalabilidad (`Climate`) con 15 términos: biomas
terrestres como el bosque tropical o subtropical, la sabana o las tierras de cultivo, y
«Desconocido». → [Modelo de oportunidad](opportunity-model.md)

**Biomasa.** Materia orgánica de origen vegetal, animal, fúngico o microbiano, o sus
residuos, que puede transformarse en productos de valor. Cada oportunidad trata una
sola biomasa principal, identificada por la especie productora y el material orgánico.
→ [Modelo de oportunidad](opportunity-model.md)

**Clase de biomasa.** Código de una letra de la sección de biomasa: **N** natural
(producida sin intervención humana), **R** residual (residuos orgánicos de actividades
humanas) y **P** producida (cultivos dedicados) ([preguntas frecuentes](../md/phase-1/faqs-espanol.md)).
→ [Modelo de oportunidad](opportunity-model.md)

**Contribución.** Oportunidad en el flujo editorial, antes o durante su curación: un
formulario de seis secciones guardado como JSON en su idioma original
(`UserTransformationOBJ`). Solo las publicadas forman parte del respaldo público.
→ [Metodología de curación](curation-methodology.md)

**Contribuidor** (`CONTRIBUTOR`). Rol de toda cuenta registrada: podía redactar
contribuciones, solicitar su curación, valorar oportunidades y postular para ser
curador. → [Metodología de curación](curation-methodology.md)

**Crowdsourcing.** Construcción colaborativa de un recurso con aportes de una
comunidad abierta. El portal se inspiró en ese modelo: cualquiera podía contribuir y
valorar, y la curación por especialistas aseguraba el rigor. → [Historia del proyecto](project-history.md)

**Curación.** Revisión experta de una contribución antes de publicarla, sección por
sección, con dos niveles —forma y fondo— y los criterios de la
[guía de calidad de datos](../md/phase-1/es-guia-de-calidad-de-datos-2503.md).
Termina en publicación o en una solicitud de cambios. → [Metodología de curación](curation-methodology.md)

**Curador o especialista** (`EXPERT`). Persona con experiencia, cuya postulación aceptó
un administrador, habilitada para curar. Al cierre había 11 cuentas con este rol.
→ [Metodología de curación](curation-methodology.md)

**Diccionario de datos.** Descripción de cada tabla, columna, vista y función de la base
del portal, generada desde los comentarios que viajan dentro del propio volcado SQL
([`data-dictionary.md`](../data/data-dictionary.md)). → [Arquitectura del portal](portal-architecture.md)

**Disponibilidad anual.** Meses del año en que hay biomasa, guardados como un campo de
12 bits con enero en el bit más significativo (4095 = todo el año). → [Modelo de oportunidad](opportunity-model.md)

**DOI** (*Digital Object Identifier*). Identificador persistente de una publicación,
resoluble en `doi.org`. El corpus añade a cada evidencia su DOI cuando existe, también
el obtenido de CrossRef para enlaces de ScienceDirect ([`opportunities/README.md`](../opportunities/README.md)).
→ [Modelo de oportunidad](opportunity-model.md)

**Economía circular.** Modelo productivo que reaprovecha residuos y cierra ciclos de
materiales. La contribución a la economía circular es un campo de la sección de
sostenibilidad y una pregunta del cuestionario del curador. → [Metodología de curación](curation-methodology.md)

**Estado editorial.** Situación de una contribución en el flujo: `DRAFT`,
`AWAITING_CURATION`, `IN_CURATION`, `CHANGES_REQUESTED` o `PUBLISHED`.
→ [Metodología de curación](curation-methodology.md)

**Evidencia documental.** Publicación que respalda el proceso de transformación
—artículo revisado por pares, patente, informe o tesis— con enlace, referencia y año.
Se pedían fuentes de los últimos diez años. → [Metodología de curación](curation-methodology.md)

**Few-shot.** Técnica de *prompting* que incluye en la instrucción uno o más ejemplos
resueltos. En la Fase 2 mejoró a un modelo y empeoró a otro
([metodología del sitio](../site/methodology.py)). → [Pipeline de IA generativa](genai-pipeline.md)

**Front-matter.** Bloque YAML entre dos líneas `---` al inicio de un archivo Markdown,
con metadatos legibles por máquina. Las páginas del corpus y de esta wiki lo llevan;
su especificación está en [`CLAUDE.md`](../CLAUDE.md). → [Modelo de oportunidad](opportunity-model.md)

**Fuente (tipo, clase y subclase).** Clasificación jerárquica del origen de la biomasa
con tres catálogos: el **tipo** (12 términos, como residuos agrícolas o plantas), la
**clase** (38, capítulos del Sistema Armonizado de mercancías, como «Cacao y
preparados de cacao») y la **subclase** (124, la parte concreta, como «Cáscaras»).
→ [Modelo de oportunidad](opportunity-model.md)

**Instantánea** (*snapshot*). Copia fechada e inmutable de un conjunto de datos. La de
`raw/portal-export/2026-10-15/` guarda las oportunidades publicadas tal como las servía
el portal; si cambian, entra una instantánea nueva y la anterior no se edita
([`raw/README.md`](../raw/README.md)). → [Fase 3](phase-3-closure.md)

**LLM** (*Large Language Model*, modelo de lenguaje de gran tamaño). Modelo de IA
entrenado con grandes volúmenes de texto que genera texto a partir de una instrucción.
La Fase 2 usó modelos de OpenAI y Perplexity. → [Fase 2](phase-2-genai.md)

**LLM Wiki.** Patrón de organización de conocimiento en el que fuentes inmutables,
páginas de conocimiento enlazadas y un archivo de esquema permiten que personas y
agentes de IA amplíen el acervo sin romperlo. Este repositorio lo sigue; su esquema es
[`CLAUDE.md`](../CLAUDE.md). → [Fase 3](phase-3-closure.md)

**Material orgánico.** Parte de la especie que se transforma: cáscara, semilla, hoja,
fibra… → [Modelo de oportunidad](opportunity-model.md)

**ODS** (Objetivos de Desarrollo Sostenible). Los 17 objetivos de la Agenda 2030 de
las Naciones Unidas, catálogo de la sección de sostenibilidad. La guía pedía que cada
oportunidad contribuyera al menos a dos. → [Metodología de curación](curation-methodology.md)

**Oportunidad.** Unidad de contenido del portal: cómo una biomasa se transforma,
mediante un proceso documentado, en productos o servicios con valor comercial, en seis
secciones. El portal cerró con 19 publicadas; el catálogo del archivo reúne 22, con las 3
de edición experta no publicadas en el portal. → [Modelo de oportunidad](opportunity-model.md)

**Pipeline.** Cadena de etapas automatizadas en la que la salida de una alimenta a la
siguiente. El de la Fase 2 iba de una lista de especies a borradores con el formato del
portal. → [Pipeline de IA generativa](genai-pipeline.md)

**Postulación a curador.** Solicitud de una cuenta registrada para obtener el rol de
especialista, con su motivación; la resolvía un administrador. Hubo 24.
→ [Metodología de curación](curation-methodology.md)

**Prompt.** Instrucción en lenguaje natural que se da a un modelo de lenguaje. El
pipeline de la Fase 2 encadenaba 18 por especie, agrupados por sección.
→ [Pipeline de IA generativa](genai-pipeline.md)

**Ronda de curación.** Cada revisión completa de una contribución por una persona
curadora, con un comentario por sección y una decisión (publicar o pedir cambios). Las
19 publicadas sumaron 32 rondas. → [Metodología de curación](curation-methodology.md)

**Seudonimización.** Sustitución de los identificadores de una persona por un
seudónimo coherente en todas las tablas (`user-001`…), sin tabla de correspondencia.
Así se trataron las cuentas en el respaldo público ([`data/README.md`](../data/README.md)).
→ [Fase 3](phase-3-closure.md)

**Sistema Armonizado.** Nomenclatura internacional de mercancías de la Organización
Mundial de Aduanas; sus capítulos dan los términos del catálogo de clase de fuente.
→ [Modelo de oportunidad](opportunity-model.md)

**Source map.** Archivo que acompaña al código JavaScript minificado de una web y
lleva embebido el código fuente original. Con los que el portal seguía publicando se
reconstruyó su frontend mientras los repositorios originales no aparecían; la
reconstrucción resultó idéntica al original
([`code/portal/README.md`](../code/portal/README.md)). → [Arquitectura del portal](portal-architecture.md)

**Traducción automática.** Versión en otro idioma que el portal generaba al publicar
una oportunidad, sin revisión humana. En el corpus lleva `translation: "automatic"` y
un aviso. → [Metodología de curación](curation-methodology.md)

**TRL** (*Technology Readiness Level*, nivel de madurez tecnológica). Escala de nueve
niveles de la Unión Europea, desde los principios básicos hasta el sistema probado en
entorno real. El portal solo admitía TRL 5 a 9 (catálogo `TechnologyReadinessLevel`,
cuyas etiquetas escriben «TLR»); la guía del curador pregunta además por TRL 3 para
reconocer trabajos en curso. → [Modelo de oportunidad](opportunity-model.md)

| Nivel | Definición | En el portal |
|---:|---|---|
| 1 | Principios básicos observados | — |
| 2 | Concepto tecnológico formulado | — |
| 3 | Prueba de concepto experimental | Solo en el cuestionario |
| 4 | Tecnología validada en laboratorio | — |
| 5 | Tecnología validada en el entorno relevante | 4 oportunidades |
| 6 | Tecnología demostrada en el entorno relevante | 4 |
| 7 | Modelo de sistema o demostración de prototipo en el entorno operativo | 6 |
| 8 | Sistema/modelo producido y calificado | 3 |
| 9 | Sistema real probado en entorno operativo | 2 |

**Valoración.** Señal pública de una cuenta registrada sobre una oportunidad: marcador
(`bookmark`) o viabilidad técnica, económica, ambiental o social. Hubo 84.
→ [Metodología de curación](curation-methodology.md)

**Visitante** (`GUEST`). Persona sin sesión que consultaba el catálogo. No es un rol
guardado en la base: el frontend llamaba a la API con `Bearer GUEST`.
→ [Arquitectura del portal](portal-architecture.md)

## Fuentes

- [Preguntas frecuentes de la plataforma](../md/phase-1/faqs-espanol.md)
- [Guía de calidad de datos](../md/phase-1/es-guia-de-calidad-de-datos-2503.md)
- [Plantilla de evaluación de la Fase 2](../md/phase-2/template-de-evaluacion.md)
- [Diccionario de datos](../data/data-dictionary.md) y [respaldo anonimizado](../data/README.md)
- [Fuentes originales](../raw/README.md) y [corpus de oportunidades](../opportunities/README.md)
- [Frontend del portal](../code/portal/README.md)
- [Texto de la metodología del sitio](../site/methodology.py)
- [Esquema del acervo](../CLAUDE.md), [README](../README.md) y [bitácora](../log.md)

## Véase también

- [Historia del proyecto](project-history.md)
- [Modelo de oportunidad](opportunity-model.md)
- [Metodología de curación](curation-methodology.md)
- [Pipeline de IA generativa](genai-pipeline.md)
- [Arquitectura del portal](portal-architecture.md)
- [Lecciones aprendidas](lessons-learned.md)
