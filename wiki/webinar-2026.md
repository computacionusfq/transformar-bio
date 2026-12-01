---
title: "Webinario BID–USFQ (18 de marzo de 2026)"
type: event
summary: "Webinario en que el BID y la USFQ presentaron a 197 participantes los resultados del experimento de IA generativa de la Fase 2."
period: "2026"
sources:
  - site/history.py
  - md/phase-2/001-presentacion-genai-bid.md
  - md/phase-2/primerinforme-bid-fase02.md
  - md/phase-2/segundoinforme-bid-fase02.md
  - md/phase-2/tercerinforme-bid-fase02-3.md
updated: 2026-10-15
---

# Webinario BID–USFQ (18 de marzo de 2026)

El 18 de marzo de 2026 el BID y la Universidad San Francisco de Quito (USFQ)
celebraron el webinario *De la biodiversidad a la bioeconomía con IA generativa:
resultados de un experimento con modelos de lenguaje*, en el que se presentaron los
resultados de la [Fase 2](phase-2-genai.md) de Transformar.bio a 197 participantes
([historia del sitio](../site/history.py)). Fue el principal acto público de esa
fase y, en la cronología del proyecto, el punto a partir del cual el BID y la USFQ
empezaron a discutir el futuro del portal.

## Qué se presentó

El acervo no conserva el programa ni la grabación del webinario. Su contenido puede
reconstruirse, con cautela, a partir de dos fuentes.

**Los resultados disponibles en esa fecha.** El webinario se celebró entre el
[segundo informe](../md/phase-2/segundoinforme-bid-fase02.md) (12 de enero de
2026), que contiene las tres rondas de evaluación por especialistas, y el
[tercero](../md/phase-2/tercerinforme-bid-fase02-3.md) (25 de marzo de 2026), que
describe el [pipeline](genai-pipeline.md) ya conectado al portal. Los resultados de
esa etapa eran:

- calidad media de 27,3 sobre 36 (75,8 %) en 45 evaluaciones con una matriz de 13
  preguntas;
- buen desempeño en los criterios conceptuales (economía circular, valor comercial,
  ODS) y bajo en los verificables (veracidad, validez, actualidad), por las
  referencias inventadas;
- ningún modelo superior: OpenAI o3 y Perplexity Sonar quedaron prácticamente
  empatados, y el *few-shot* mejoró a uno y empeoró al otro;
- una variación entre evaluadores mayor que la variación entre modelos;
- la carga de lo generado como borradores identificados, para que lo curara una
  persona.

**La presentación del proyecto.** El repositorio guarda una presentación en inglés,
[*Extracting opportunities for biomass utilization using generative AI*](../md/phase-2/001-presentacion-genai-bid.md),
con el logotipo del BID. Explica qué son los modelos grandes de lenguaje y la
diferencia entre modelos abiertos y propietarios; muestra cómo se diseñaron los
*prompts* (datos de entrada, explicación de la salida esperada y formato JSON); y
describe la validación experta como un ciclo de aplicación de la rúbrica,
retroalimentación, sugerencias y un *prompt* mejorado, con la matriz de evaluación
por secciones. Incluye ejemplos de respuestas sobre camu-camu (*Myrciaria dubia*)
generadas por distintos modelos, con sus referencias, y cierra con el plan de
trabajo: diseño inicial, revisión experta, reevaluación, refinamiento iterativo y
validación final. Las fuentes no permiten afirmar que sea la presentación proyectada
en el webinario: por los resultados que muestra, parece de una etapa anterior a las
tres rondas de evaluación. La diapositiva del equipo se retiró del repositorio
porque muestra a personas.

## Relación con los talleres de la Fase 2

El [primer informe](../md/phase-2/primerinforme-bid-fase02.md) ya preveía una actividad de comunicación por *sprint*, entonces concebida como *podcast*, para difundir los objetivos, la evaluación y las conclusiones. En la práctica, la Fase 2 incluyó dos talleres con la contraparte técnica del Banco, en formato de
webinario de tipo *Request for Comments*, cuyas recomendaciones recogen el segundo
y el tercer informe. El segundo taller presentó el avance de los dos últimos
*sprints* y se centró en las alucinaciones en las referencias, el anclaje en
evidencia y una arquitectura agéntica. Las fuentes públicas no permiten establecer
si ese taller y el webinario abierto del 18 de marzo fueron el mismo acto.

## Después del webinario

Según la [historia del sitio](../site/history.py), en 2026 siguieron talleres con el
BID sobre el futuro de la plataforma en la era de la IA: perfiles de oportunidad más
simples, etiquetas explícitas para el contenido humano y sintético, y si tenía
sentido seguir operando un portal dinámico. Esa discusión llevó a la decisión de
cerrar el portal de forma ordenada en la [Fase 3](phase-3-closure.md).

## Fuentes

- [Historia del sitio de archivo](../site/history.py) — título, fecha y participantes
- [Presentación *Extracting opportunities for biomass utilization using generative AI*](../md/phase-2/001-presentacion-genai-bid.md)
- [Primer informe de la Fase 2](../md/phase-2/primerinforme-bid-fase02.md) — actividades de comunicación previstas
- [Segundo informe de la Fase 2](../md/phase-2/segundoinforme-bid-fase02.md)
- [Tercer informe de la Fase 2](../md/phase-2/tercerinforme-bid-fase02-3.md)

## Véase también

- [Fase 2 · IA generativa](phase-2-genai.md)
- [Pipeline de IA generativa](genai-pipeline.md)
- [Historia del proyecto](project-history.md)
- [Fase 3 · Cierre y legado](phase-3-closure.md)
