---
title: "Fase 2 · IA generativa"
type: phase
summary: "Experimento del BID y la USFQ para redactar oportunidades con modelos de lenguaje, evaluadas por especialistas y cargadas al portal como borradores."
period: "2024–2026"
sources:
  - md/phase-2/primerinforme-bid-fase02.md
  - md/phase-2/segundoinforme-bid-fase02.md
  - md/phase-2/tercerinforme-bid-fase02-3.md
  - md/phase-2/template-de-evaluacion.md
  - md/phase-2/oportunidadesdemejora-bid-fase02.md
  - code/README.md
  - code/genai-pipeline/claude_code_agents/README.md
  - data/README.md
  - site/history.py
  - site/methodology.py
  - site/guides.py
updated: 2026-11-20
---

# Fase 2 · IA generativa

La Fase 2 de Transformar.bio fue un experimento para averiguar si los modelos
grandes de lenguaje podían identificar y redactar nuevas oportunidades de
transformación de biomasa con el formato del portal, de modo que la curación
partiera de un borrador y no de una página en blanco. Se ejecutó en el marco de la
operación del BID RG-T4005, *Ciencia, tecnología e innovación para proteger la
biodiversidad de la cuenca amazónica*, a cargo de un equipo de la Universidad San
Francisco de Quito (USFQ). Produjo una rúbrica de evaluación, tres rondas de
comparación de modelos evaluadas por especialistas, un
[pipeline de software](genai-pipeline.md) que carga sus resultados al portal como
borradores y tres informes. Su conclusión central es que los modelos redactan
oportunidades aceptables pero no publicables tal cual: inventan o atribuyen mal
las referencias, y la validación experta sigue siendo insustituible. Ninguna
oportunidad generada con IA llegó a publicarse.

## Contexto y pregunta de investigación

Tras la [Fase 1](phase-1-portal.md), el portal tenía un catálogo curado pero pocas
contribuciones. El
[primer informe](../md/phase-2/primerinforme-bid-fase02.md) formula el objetivo
como enriquecer la base de datos de Transformar.bio con IA generativa: identificar
oportunidades para transformar recursos biológicos en productos de valor,
validarlas mediante revisión manual por expertos e incorporarlas a la plataforma.
La pregunta práctica era doble: qué modelo y qué estrategia de *prompting* producen
la información más fiable para las seis secciones de una
[oportunidad](opportunity-model.md), y si ese contenido puede entrar al circuito de
[curación](curation-methodology.md) sin rebajar su exigencia.

El trabajo se organizó en tres *sprints*, cerrados con informes: el
[primero](../md/phase-2/primerinforme-bid-fase02.md) (26 de noviembre de 2024),
el [segundo](../md/phase-2/segundoinforme-bid-fase02.md) (12 de enero de 2026) y
el [tercero](../md/phase-2/tercerinforme-bid-fase02-3.md) (25 de marzo de 2026). El grueso de las generaciones y evaluaciones se hizo
en 2025.

## Primer *sprint*: modelos, *prompts* y rúbrica

El primer informe compara modelos propietarios y de código abierto y prueba los de
OpenAI (GPT), Perplexity y Anthropic (Claude), además de Mixtral, Llama 3.1 y Qwen
mediante Ollama. Diseña una secuencia de
*prompts* separados por sección del portal, que piden respuestas en JSON y
referencias en formato APA. Concluye que los modelos propietarios siguen mejor las
instrucciones de formato, que algunos modelos tienden a producir referencias
ficticias y que hace falta validar la sintaxis de las respuestas antes de que un
experto las lea.

El informe también fija la **matriz de evaluación**, publicada como
[plantilla](../md/phase-2/template-de-evaluacion.md): 13 preguntas, adaptadas de la
guía de calidad de los curadores de la Fase 1, aplicadas a las seis secciones
(legibilidad, validez, veracidad, actualidad, abundancia de la biomasa en América
Latina y el Caribe, disponibilidad del proceso, TRL, economía circular, valor
comercial, mercado, cuidado del planeta, contribución a al menos dos ODS y aporte a
la sociedad). Cada celda se puntúa de 0 a 1, en cuartos, con un máximo de 36.

En paralelo, especialistas del equipo redactaron y curaron de forma cruzada cuatro
oportunidades nuevas, hoy en el catálogo:
[cáscara de banano como sustituto de soya en balanceados](../opportunities/es/160-banana-peels-feed-substitute.md),
[aceite de semilla de fruta milagrosa](../opportunities/es/159-miracle-fruit-berry-seed-miracle-fruit-seed-oil.md),
[extractos de hoja de eucalipto contra biopelículas en camaroneras](../opportunities/es/162-eucalyptus-leaves-antibacterial-extracts.md)
y [microcelulosa fibrilada de mazorca de cacao](../opportunities/es/161-cocoa-pod-husks-microfibrillated.md).
Debían servir de referencia para juzgar lo generado por los modelos.

## Segundo *sprint*: tres rondas de evaluación

El experimento central, descrito en el
[segundo informe](../md/phase-2/segundoinforme-bid-fase02.md), usó tres biomasas
de prueba elegidas por su distinto nivel de documentación científica: caña de
azúcar (*Saccharum officinarum*, alta), arroz (*Oryza sativa*, media-alta) y
camu-camu (*Myrciaria dubia*, especie amazónica con literatura más escasa). Para
cada una, el modelo respondía 18 *prompts* encadenados que cubren las seis
secciones. Tres especialistas con doctorado evaluaron cada resultado de forma
independiente, sin conocer las puntuaciones de los demás, con unos sesenta minutos
por evaluación y comentarios escritos.

| Ronda | Estrategia | Modelos | Media sobre 36 |
|---|---|---|---|
| 1 | *Zero-shot* estructurado (línea base) | GPT-4o | 26,6 (73,8 %) |
| 2 | *Prompts* refinados | OpenAI o3 · Perplexity Sonar | 27,7 · 28,0 |
| 3 | *Few-shot* (ejemplos resueltos) | OpenAI o3 · Perplexity Sonar | 28,9 · 26,1 |

En total se hicieron 45 evaluaciones, con una media de 27,3 sobre 36 (75,8 %). Los
resultados principales, que recoge también la página de
[metodología del sitio](../site/methodology.py):

- **Buenos en conceptos, flojos en hechos.** En la primera ronda los modelos
  rozaron el máximo en economía circular, valor comercial y ODS, pero obtuvieron
  37 % en veracidad, 59 % en validez y 64 % en actualidad. La causa principal
  fueron referencias inventadas y DOI que apuntaban a otros artículos.
- **No hay un modelo superior.** En la segunda ronda o3 y Perplexity quedaron
  prácticamente empatados; Perplexity fue mejor en actualidad, pero citó con más
  frecuencia fuentes débiles, como blogs o enciclopedias.
- **La misma técnica mueve a dos modelos en direcciones opuestas.** Los ejemplos
  del *few-shot* mejoraron a o3 y empeoraron a Perplexity, que pareció buscar menos
  información actualizada.
- **Las personas pesan más que los modelos.** La diferencia entre el evaluador más
  generoso y el más estricto (33 %) fue mucho mayor que la diferencia entre modelos
  (menos de 1 %).
- **Las alucinaciones se reducen, no desaparecen.** Ninguna mejora de los *prompts*
  eliminó las referencias falsas.

Sus límites: tres biomasas por ronda, tres evaluadores y modelos que cambiaron de
versión durante el experimento. Los informes generados por los modelos se publican en
[`md/phase-2/`](../md/phase-2/biomass-report-myrciaria-dubia-gpt.md) con un aviso:
contienen referencias inventadas y documentan el experimento, no son fuentes.

## Tercer *sprint*: del experimento a la carga en el portal

El [tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md) describe el
pipeline definitivo: una base de especies de la región, compilada con apoyo inicial
del Instituto Nacional de Biodiversidad de Ecuador (INABIO); generación con los 18
*prompts*; división por producto; conversión al formato del portal, y carga en su
base de datos como **borradores** (estado `DRAFT`), con una cuenta propia,
`transformarai`, que el portal mostraba con la insignia «Transformar.bio AI». Los
borradores entraban en la cola de curación como cualquier otra contribución. El
detalle técnico está en [Pipeline de IA generativa](genai-pipeline.md).

El informe recomienda Perplexity Sonar para producción por su equilibrio entre
calidad y costo, y o3 con *few-shot* cuando se busca la máxima calidad. La corrida
de producción de septiembre de 2025, sin embargo, usó OpenAI o3: procesó 11
especies y produjo 41 oportunidades, entre ellas de paiche, cacao, sacha inchi y
açaí, según la [guía del pipeline del sitio](../site/guides.py).

## Qué pasó con las 41 oportunidades generadas

Las 41 oportunidades quedaron en el portal como borradores para su curación y
ninguna se publicó: las 22 oportunidades del catálogo final (19 publicadas en el portal
y 3 con edición experta) las contribuyeron personas, y el [respaldo anonimizado](../data/README.md) solo conserva las
publicadas. En octubre de 2026, durante el cierre, se revisó esa salida con los
verificadores de la nueva [capa de Claude Code](../code/genai-pipeline/claude_code_agents/README.md):

- **Las 41 incumplen el contrato del formulario del portal**: campos con el tipo
  equivocado (texto en lugar de listas y al revés, objetos donde se esperaba texto)
  y descripciones más largas de lo que el formulario admitía. Un curador no habría
  podido editarlas sin corregirlas antes.
- **Ninguna referencia resultó verificable.** En una muestra de 30 referencias con
  DOI, 19 DOI existían pero correspondían a otros artículos de otros autores y 11 no
  existían ([`code/README.md`](../code/README.md)).

Esto confirma, con una muestra independiente, lo que habían señalado los
especialistas.

## Talleres y difusión

Cada informe recoge un taller con la contraparte técnica del Banco, en formato de
webinario de tipo *Request for Comments*. El **primero** recomendó complementar la
validación manual con evaluación automática (el propio modelo como evaluador
guiado por rúbricas), consolidar la arquitectura en torno a un modelo base,
probar *few-shot*, y trazar una ruta de especialización con ajuste fino y
generación aumentada por recuperación (RAG). El **segundo** identificó las
alucinaciones en las referencias como problema central y propuso capas de
verificación posteriores a la generación, anclaje en evidencia mediante RAG o
búsqueda externa restringida a fuentes confiables, una arquitectura agéntica
(generar, buscar evidencia, verificar, refinar), salidas estructuradas y un modelo
como juez. Varias quedaron como líneas futuras.

Los resultados se presentaron en público en el
[webinario BID–USFQ del 18 de marzo de 2026](webinar-2026.md), con 197
participantes.

## Oportunidades de mejora del portal

El anexo [*Oportunidades de mejora del portal con GenAI*](../md/phase-2/oportunidadesdemejora-bid-fase02.md),
fechado el 5 de diciembre de 2024, se conserva solo como estructura: su lista de
mejoras quedó con texto de relleno. Las propuestas de mejora que sí constan están
en los informes y en la [historia del sitio](../site/history.py):

- verificar automáticamente cada referencia (CrossRef, DOI.org, PubMed) y
  comprobar rangos y coherencia, por ejemplo entre el TRL y el proceso descrito;
- un modelo como primer filtro con la misma matriz de 13 preguntas, antes de la
  revisión humana;
- una guía semiautomática para quien llena el formulario, en lugar de generar
  oportunidades completas;
- y, en los talleres de 2026 que siguieron al webinario, perfiles de oportunidad más
  simples, etiquetas explícitas para el contenido humano y sintético, y la pregunta
  de si tenía sentido seguir operando un portal dinámico. Esa discusión desembocó en
  la [Fase 3](phase-3-closure.md).

## Fuentes

- [Primer informe de la Fase 2](../md/phase-2/primerinforme-bid-fase02.md) (nov. 2024)
- [Segundo informe de la Fase 2](../md/phase-2/segundoinforme-bid-fase02.md) (ene. 2026)
- [Tercer informe de la Fase 2](../md/phase-2/tercerinforme-bid-fase02-3.md) (mar. 2026)
- [Plantilla de evaluación](../md/phase-2/template-de-evaluacion.md)
- [Oportunidades de mejora del portal con GenAI](../md/phase-2/oportunidadesdemejora-bid-fase02.md)
- [`code/README.md`](../code/README.md) y [capa de Claude Code](../code/genai-pipeline/claude_code_agents/README.md)
- [Respaldo anonimizado de la base de datos](../data/README.md)
- Textos del sitio de archivo: [`history.py`](../site/history.py), [`methodology.py`](../site/methodology.py), [`guides.py`](../site/guides.py)

## Véase también

- [Pipeline de IA generativa](genai-pipeline.md)
- [Webinario BID–USFQ 2026](webinar-2026.md)
- [Historia del proyecto](project-history.md)
- [Fase 1 · Construcción del portal](phase-1-portal.md)
- [Fase 3 · Cierre y legado](phase-3-closure.md)
- [Metodología de curación](curation-methodology.md)
- [Lecciones aprendidas](lessons-learned.md)
