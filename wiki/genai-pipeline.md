---
title: "Pipeline de IA generativa"
type: concept
summary: "Arquitectura, ejecución y límites del pipeline de la Fase 2 que redactaba oportunidades con modelos de lenguaje y las cargaba como borradores."
period: "2024–2026"
sources:
  - code/README.md
  - code/genai-pipeline/README.md
  - code/genai-pipeline/claude_code_agents/README.md
  - md/phase-2/primerinforme-bid-fase02.md
  - md/phase-2/segundoinforme-bid-fase02.md
  - md/phase-2/tercerinforme-bid-fase02-3.md
  - md/phase-2/prompts-a-utilizar.md
  - raw/README.md
  - data/data-dictionary.md
  - site/guides.py
updated: 2026-11-20
---

# Pipeline de IA generativa

El pipeline de IA generativa (*TransformarBioAI*) es el software en Python que la
USFQ construyó en la [Fase 2](phase-2-genai.md) para que modelos de lenguaje
redactaran oportunidades de transformación de biomasa con la estructura del portal.
A partir de una lista de especies, hace 18 preguntas encadenadas por especie sobre
las seis secciones de una [oportunidad](opportunity-model.md), divide las
respuestas en una oportunidad por producto, las convierte al formato del portal y
las inserta en su base de datos como borradores, con una cuenta propia, para que
pasen por la [curación](curation-methodology.md) como cualquier otra contribución.
Funcionó de extremo a extremo, pero su salida no llegó a publicarse: incumplía el
formato del formulario del portal y sus referencias no eran verificables. El código
se conserva, sin credenciales ni historial, en
[`code/genai-pipeline/`](../code/genai-pipeline/README.md).

## Arquitectura

```
lista de especies → generación (18 prompts) → división por producto
                  → conversión al formato del portal → carga como borrador → curación
```

**Entrada.** Una hoja de cálculo
([`biomass_db.xlsx`](../code/genai-pipeline/data/input/biomass_db.xlsx)) con la
especie, su nombre común, el material orgánico, el país principal y, opcionalmente,
el TRL esperado (TRL 5 por defecto). El
[tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md) explica que la lista
inicial se compiló con apoyo del Instituto Nacional de Biodiversidad de Ecuador
(INABIO) y se amplió con especies de otros países de la región; la versión archivada
incluye especies amazónicas como camu-camu, cupuazú, aguaje, pejibaye, sacha inchi,
açaí, guaraná, cacao y dos peces, paiche y tambaqui.

**Generación.** Un controlador recorre seis etapas, una por sección del portal, con
18 *prompts* en total: información básica (3), proceso de transformación (3),
escalabilidad (5), desarrollo sostenible (2), potencial de mercado (3) y otras
consideraciones (2). Las respuestas se encadenan: el TRL, los productos resultantes,
las aplicaciones industriales y la descripción del proceso que devuelve una etapa se
inyectan en los *prompts* siguientes. Cada *prompt* pide un objeto JSON con campos
fijos y referencias en formato APA 7.ª edición. Una interfaz común y un patrón
*factory* permiten cambiar de proveedor con un argumento: OpenAI (GPT-3.5, GPT-4o,
o1, o3), Perplexity Sonar, Anthropic (Claude) y modelos locales mediante Ollama. Hay
hasta tres reintentos por llamada, detección de JSON truncado y continuación ante
fallos de una sección o especie.

**División.** Una especie puede dar varios productos; cada uno se convierte en un
registro independiente, que es como el portal modela las oportunidades.

**Conversión.** Las secciones se asignan a la estructura del portal
(`basic_information`, `transformation_process`, `scalability`, `sustainability`,
`market`, `regulations`) y el texto libre se empareja con sus catálogos cerrados
(clase de biomasa, fuente, TRL, país, ODS). Un modelo auxiliar, GPT-3.5, clasifica
los valores que no coinciden exactamente.

**Carga.** Cada oportunidad se inserta directamente en la base PostgreSQL del portal
con estado `DRAFT`, asociada a la cuenta `transformarai`, que el portal mostraba con
la insignia «Transformar.bio AI». Hay reversión por archivo y un modo `--dry-run`
que no escribe. El [diccionario de datos](../data/data-dictionary.md) documenta esa
cuenta y el campo `log_description`, donde quedaba la nota de importación.

**Informes PDF.** Una herramienta auxiliar convierte las respuestas en informes
legibles («TransformarBioAI – Biomass Analysis Report»). Son los que leyeron los
especialistas en la evaluación.

## Cómo se ejecuta

Las instrucciones están en el [README técnico](../code/genai-pipeline/README.md): un
entorno de Python 3, las dependencias de `requirements.txt`, claves de API en un
`.env` local y `run_pipeline.py` con las órdenes `generate`, `split`, `convert`,
`upload` o `all`. Como el portal ya no existe, la carga puede probarse contra la
copia anonimizada de [`data/`](../data/README.md), donde existe la cuenta de IA, y
con `upload --dry-run`. La procedencia de la copia y lo que se excluyó
(resultados generados, registros, documentos internos) se explican en
[`code/README.md`](../code/README.md).

## Capa de Claude Code (octubre de 2026)

En marzo de 2026 se había probado una capa de agentes de Claude Code en la que cada
agente reimplementaba en lenguaje natural una etapa del pipeline. Nunca se versionó,
duplicaba el código y no era reproducible. Durante el cierre se rehízo
([README de la capa](../code/genai-pipeline/claude_code_agents/README.md)):

- las etapas ejecutan el código Python probado, orquestadas por una *skill*
  (`/biomass-pipeline`) en la conversación principal, que pide confirmación antes de
  cargar;
- un agente revisor de calidad valida cada oportunidad contra el contrato del
  formulario del portal, reconstruido a partir del frontend del portal y de los
  catálogos de la base;
- un agente verificador de referencias consulta cada DOI en CrossRef y compara los
  autores declarados con los registrados;
- un *hook* impide cargas sin confirmación y órdenes que expondrían claves.

Aplicada a las 41 oportunidades de la corrida de producción de septiembre de 2025
(OpenAI o3), encontró que **las 41 incumplen el contrato del portal** (tipos de
campo, longitudes) y que, **en una muestra de 30 referencias con DOI, ninguna se
pudo verificar**: 19 DOI existían pero eran de otros artículos y 11 no existían.
Como control, las referencias curadas por personas del catálogo publicado nunca
dieron discrepancia. El conversor recibió una corrección (la disponibilidad anual,
que se guardaba siempre como «365 días», es ahora el campo de doce meses del
portal); los demás errores de tipo se documentan, no se corrigen.

## Limitaciones documentadas

- **Referencias.** Los modelos inventan citas o las cuelgan de DOI reales de otros
  artículos. Los *prompts* refinados redujeron el problema, pero no lo eliminaron
  ([segundo informe](../md/phase-2/segundoinforme-bid-fase02.md)). El pipeline
  original no verificaba referencias.
- **Formato.** El esquema estricto de respuesta solo se impone en algunas secciones y
  modelos; el resto depende de extraer el JSON del texto. Antes de la carga solo se
  comprueba que existan las seis secciones.
- **Valores por defecto.** Cuando un campo no se puede clasificar, el conversor lo
  rellena con un valor por defecto (bioma, ODS 12 y 13, ubicación) que parece un
  dato.
- **Sesgo del *few-shot*.** Los ejemplos están hechos con camu-camu, una de las tres
  especies de la evaluación.
- **Modelos cambiantes.** Las versiones de los modelos cambiaron durante el
  proyecto, y con ellas la forma de sus respuestas.

## Evolución de los *prompts*

El documento
[*Prompts para consulta de información sobre biomasa*](../md/phase-2/prompts-a-utilizar.md)
fija la secuencia que pasó al código: un *prompt* por grupo de campos, cada uno con
los atributos JSON que debe devolver. Después vinieron los *prompts* refinados de la
segunda ronda y los ejemplos del *few-shot* de la tercera.

## Informes generados por los modelos

Los informes que el pipeline produjo para las tres especies de prueba (camu-camu,
arroz y caña de azúcar) se conservan en [`raw/phase-2/`](../raw/README.md) y
convertidos en `md/phase-2/`: los `biomasses-report-*`, los de GPT y Perplexity de
julio de 2025 (por ejemplo,
[camu-camu con GPT](../md/phase-2/biomass-report-myrciaria-dubia-gpt.md)) y los de
OpenAI o3 y Perplexity de octubre de 2025 (por ejemplo,
[arroz con o3](../md/phase-2/biomass-report-oryza-sativa-openai-o3-20251011-162245.md)).
**Contienen referencias inventadas o mal atribuidas**: documentan el experimento,
no son fuentes, y no deben citarse.

## Fuentes

- [`code/README.md`](../code/README.md) — procedencia, limpieza y hallazgos
- [README técnico del pipeline](../code/genai-pipeline/README.md)
- [README de la capa de Claude Code](../code/genai-pipeline/claude_code_agents/README.md)
- [Primer](../md/phase-2/primerinforme-bid-fase02.md), [segundo](../md/phase-2/segundoinforme-bid-fase02.md) y [tercer informe](../md/phase-2/tercerinforme-bid-fase02-3.md) de la Fase 2
- [*Prompts para consulta de información sobre biomasa*](../md/phase-2/prompts-a-utilizar.md)
- [`raw/README.md`](../raw/README.md) y [diccionario de datos](../data/data-dictionary.md)
- Guía del pipeline del sitio de archivo: [`guides.py`](../site/guides.py)

## Véase también

- [Fase 2 · IA generativa](phase-2-genai.md)
- [Modelo de oportunidad](opportunity-model.md)
- [Metodología de curación](curation-methodology.md)
- [Arquitectura del portal](portal-architecture.md)
- [Lecciones aprendidas](lessons-learned.md)
- [Glosario](glossary.md)
