---
title: "Tercer Reporte de Resultados: Adopción de GenAI para el Aprovechamiento de Biomasa"
phase: "2"
type: "pdf"
date: "2026-04-09"
original: "no publicado: nombra a personas o trae datos de contacto"
conversion: "docling 2.139.0 (tablas e imágenes)"
redactions: 1
images: 5
images_withheld: 0
selection: "Decisión manual: Informe final de la Fase 2 en la versión entregada al BID, recibida el 16-oct-2026 como «Fase 2 - Informe 3.pdf»: más completa que el .docx (incluye el texto del diagrama del pipeline). Trae un correo institucional: se publica la conversión redactada"
generated_by: "scripts/antecedentes/publicar_wp3.py"
---

# Tercer Reporte de Resultados: Adopción de GenAI para el Aprovechamiento de Biomasa
## TERCER REPORTE DE RESULTADOS

Adopción de GenAI en la Identificación de oportunidades para el aprovechamiento de biomasa en productos de valor

Proceso de selección # RG-T4005-P014

![Figura 1: fotografía](img/tercerinforme-bid-fase02-3/fig-01.webp)

MARZO 25, 2026

UNIVERSIDAD SAN FRANCISCO DE QUITO USFQ

Quito, Ecuador REPORTE RESULTADOS Proceso de selección # RG-T4005-P014 | Página 1

![Figura 2: logotipo](img/tercerinforme-bid-fase02-3/fig-02.webp)

## Tabla de contenidos

| TABLA DE CONTENIDOS .......................................................................................................................... 2   | TABLA DE CONTENIDOS .......................................................................................................................... 2                                                                                    |
|----------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| PRESENTACIÓN 1.                                                                                                                                    | ....................................................................................................................................... 3 RECOMENDACIONES Y OBSERVACIONES SEGUNDA TALLER DE DIFUSIÓN DEL PROYECTO ............... 5 |
| 2.                                                                                                                                                 | BASE DE DATOS INICIAL ................................................................................................................... 8                                                                                         |
| 3.                                                                                                                                                 | GENERACIÓN POR LLMS ................................................................................................................ 10                                                                                             |
| 4.                                                                                                                                                 | DIVISIÓN POR PRODUCTOS ........................................................................................................... 15                                                                                               |
| 5.                                                                                                                                                 | CONVERSIÓN DE FORMATO .......................................................................................................... 18                                                                                                 |
| 6.                                                                                                                                                 | CARGA A BASE DE DATOS .............................................................................................................. 20                                                                                             |
| 7.                                                                                                                                                 | RESULTADO: PORTAL TRANSFORMAR.BIO ..................................................................................... 23                                                                                                          |
| 8.                                                                                                                                                 | CONCLUSIONES ............................................................................................................................. 25                                                                                       |

## Presentación

El proyecto RG-T4005. Adopción de inteligencia artificial generativa para la identificación de oportunidades para el aprovechamiento y transformación de biomasa en productos de valor liderado por el Banco Interamericano de Desarrollo (BID), a través de la iniciativa Ciencias, Tecnología e Innovación para proteger la biodiversidad de la cuenca amazónica, tiene como objetivo el estudiar el uso de modelos largos de lenguaje (inteligencia artificial generativa) para la extracción de información de utilidad para alimentar el portal Transformar.bio, proyecto previamente impulsado por el Banco en el proyecto (RG-T3439).

En junio de 2024, la Universidad San Francisco de Quito (USFQ) presentó una propuesta técnica y económica para ejecutar este proyecto, que, tras un proceso de evaluación por parte del Banco, fue aprobada para su implementación a partir de agosto de 2024. Ambas partes suscribieron un contrato de prestación de servicios el 29 de agosto de 2024.

El equipo consultor de la Universidad San Francisco de Quito (USFQ) pone a consideración del Banco el segundo reporte de resultados que refleja las siguientes actividades clave, contenidas en los términos de referencia que se anexan al contrato en curso:

1. Recopilación de Recomendaciones y Observaciones del Primer Taller/Podcast de difusión del Proyecto.
2. Proceso de Prompt Engineering para la extracción de Oportunidades Generadas por Inteligencia Artificial Generativa.
3. Resultados Generados.

Este documento es el tercer y último entregable, de acuerdo con la propuesta técnica aprobada por el Banco, y se centra en el tercer paquete de trabajo: Sprint 3: Validación de nuevas oportunidades y Mantenimiento. Este sprint articula las actividades (d y e) de los términos de referencia, así como el cierre del proyecto:

- ∞ d) Validación Manual de Registros a ser subidos en la plataforma: Incorporar mejoras basadas en la retroalimentación de expertos y en los resultados del esquema de validación. Generar nuevos registros y someterlos a revisión manual para garantizar su calidad antes de integrarlos en la plataforma. Integrar los registros validados en la plataforma, priorizando los de mayor impacto en la bioeconomía de la Cuenca Amazónica.
- ∞ e) Mantenimiento y operatividad: Monitoreo continuo de la infraestructura técnica, garantizando la estabilidad y disponibilidad de la plataforma. Asignación de fondos para cubrir costos de servicios en la nube y resolución de incidencias técnicas.

La Figura 1 resume las actividades clave de este paquete de trabajo.

Figura 1. Actividades clave del segundo paquete de trabajo del proyecto.

![Figura 3: diagrama de flujo](img/tercerinforme-bid-fase02-3/fig-03.webp)

## 1. Recomendaciones y Observaciones Segunda Taller de Difusión del Proyecto

Como parte de las actividades de difusión y co-diseño metodológico del proyecto, se realizó un segundo taller de trabajo en formato webinar tipo Request for Comments con la contraparte técnica del Banco. En este espacio se presentó el avance del proyecto correspondiente a los Sprints 2 y 3, centrado en la generación automatizada de oportunidades de aprovechamiento de biomasa con modelos de lenguaje optimizados, la incorporación de grounding mediante búsqueda web y los resultados de la validación manual por parte de expertos.

El objetivo del taller fue recoger retroalimentación experta sobre las mejoras implementadas desde el primer taller (documentado en la Sección 1 del Segundo Reporte de Resultados), así como explorar direcciones técnicas para fortalecer la calidad, verificabilidad y escalabilidad del sistema.

## 1.1 Recomendaciones técnicas principales

## Problema crítico: alucinaciones en referencias y citas

Se identificó como problema central la tendencia de los modelos de lenguaje a generar referencias bibliográficas y citas inexistentes o incorrectas. Este hallazgo es consistente con las observaciones del primer taller, en el que ya se habían detectado problemas de calidad en las referencias. Sin embargo, en este segundo taller se profundizó en el diagnóstico: el problema no se resuelve únicamente con mejoras en prompting, sino que requiere mecanismos adicionales de verificación.

La recomendación clave fue incorporar capas de post-procesamiento posteriores a la generación, que incluyan:

- ∞ Verificación automática de la existencia de las referencias citadas.
- ∞ Validación del contenido generado contra fuentes externas confiables.
- ∞ Filtrado de outputs que no superen los umbrales de verificación.

## Grounding: RAG y búsqueda externa

Se recomendó integrar mecanismos de grounding (anclaje a la evidencia) para reducir las alucinaciones y mejorar la calidad factual de las respuestas. La propuesta combina dos enfoques complementarios:

- ∞ Retrieval-Augmented Generation (RAG): utilizar literatura científica del dominio de especies como base de conocimiento, de modo que el modelo genere respuestas ancladas en documentos reales. Esta recomendación extiende la sugerencia del primer taller sobre incorporar RAG para mejorar la pertinencia de las respuestas.
- ∞ Búsqueda web externa (herramientas tipo Serper AI): integrar herramientas de búsqueda que permitan verificar en tiempo real si una cita existe, validar la información generada y reducir la tasa de alucinaciones.

El principio rector es que no basta con que el modelo "suene correcto"; las respuestas deben estar ancladas en evidencia verificable.

## Enfoque agéntico (Agentic AI)

Se propuso evolucionar la arquitectura del sistema desde un pipeline basado exclusivamente en prompts hacia un sistema de tipo agente con múltiples etapas de razonamiento. El flujo propuesto consiste en:

1. Generar la respuesta inicial con el LLM.
2. Buscar evidencia en fuentes externas (web, papers).
3. Verificar la consistencia entre la respuesta generada y la evidencia encontrada.
4. Refinar la respuesta, eliminando o corrigiendo los elementos no verificados. Este enfoque convierte al sistema en algo más robusto y autónomo, reduciendo la dependencia de la calidad intrínseca de una única llamada al modelo.

## Alternativas de arquitectura: CAG vs. RAG

Se planteó evaluar las diferencias y trade-offs entre dos enfoques de aumento de contexto:

- ∞ RAG (Retrieval-Augmented Generation): recuperación dinámica de información externa. Es más flexible y escalable, pero introduce complejidad en la infraestructura de recuperación.
- ∞ CAG (Context-Augmented Generation): la incorporación directa de toda la base de conocimiento en el contexto del modelo. Es más sencillo de implementar, pero está limitado por la ventana de contexto del modelo. Este enfoque puede ser útil en escenarios donde el volumen de información es manejable, permitiendo reducir la complejidad del sistema en comparación con arquitecturas basadas en recuperación (RAG).

La recomendación fue evaluar qué enfoque se ajusta mejor al volumen y la naturaleza de los datos del dominio de oportunidades de aprovechamiento de especies, considerando que los modelos actuales ofrecen ventanas de contexto cada vez más amplias.

## Optimización de costos: prompt caching

Se señaló la importancia de implementar el prompt caching (reutilización de porciones del prompt entre llamadas) como estrategia para reducir los costos de inferencia. Esta recomendación es especialmente relevante si el sistema escala a un uso continuo o se convierte en un asistente conversacional especializado en la extracción de oportunidades de aprovechamiento de especies.

## Salidas estructuradas (Structured Outputs)

Se recomendó el uso de salidas estructuradas con esquemas JSON definidos, lo cual aporta múltiples beneficios:

- ∞ Facilita la evaluación automática de las respuestas.
- ∞ Permite construir pipelines más robustos mediante la validación programática.
- ∞ Reduce la ambigüedad en la interpretación de los resultados.

Esta recomendación refuerza y valida la decisión de diseño adoptada desde el Sprint 2, en el que se implementaron esquemas JSON para generar oportunidades.

## Evaluación automática: LLM como juez

Se reforzó la recomendación del primer taller sobre el uso de un LLM como evaluador automático (LLM as a judge) de las respuestas generadas. Los criterios de evaluación propuestos incluyen la calidad técnica, la consistencia interna y la presencia de evidencia verificable.

Esta línea se conecta directamente con la recomendación del primer taller sobre el uso de Distilabel como framework para construir pipelines de evaluación escalables. La combinación de ambas herramientas permitiría automatizar la evaluación de calidad a escala, sin depender exclusivamente de la validación manual de expertos.

## Control de fuentes con búsqueda externa

Se destacó que herramientas de búsqueda como Serper AI permiten restringir los dominios de búsqueda a fuentes confiables, por ejemplo:

- ∞ Revistas científicas indexadas (journals).
- ∞ Instituciones técnicas y de investigación.
- ∞ Exclusión explícita de blogs, foros y contenido no verificado.

Este control de calidad de las fuentes externas es fundamental para garantizar la rigurosidad técnica de la información generada sobre los procesos de aprovechamiento de especies.

## Adaptación del modelo al dominio: mid-training

Se mencionó la posibilidad de emplear técnicas de mid-training (un paso intermedio entre el preentrenamiento completo y el fine-tuning) para adaptar el modelo base al dominio de la especie. Esta estrategia permite incorporar conocimiento especializado sin partir de cero y complementa la ruta de especialización progresiva recomendada en el primer taller.

## 1.2 Ajustes al plan original del Sprint 3

Las recomendaciones del segundo taller no alteraron el objetivo central del Sprint 3 - consolidar el pipeline de generación automatizada con modelos optimizados y validar los resultados mediante evaluación experta-, pero sí confirmaron y reforzaron decisiones técnicas clave tomadas durante su ejecución. A continuación, se describen las principales conexiones entre las recomendaciones recibidas y el enfoque adoptado.

## Grounding mediante Perplexity Sonar:

La recomendación central sobre grounding con RAG y búsqueda externa se abordó mediante la selección de Perplexity Sonar como uno de los modelos del pipeline. Este modelo integra de forma nativa capacidades de búsqueda web y de grounding, lo que permite generar respuestas ancladas en información actualizada y verificable sin requerir la implementación de una infraestructura RAG independiente.

La elección de Perplexity Sonar responde directamente a la necesidad de reducir alucinaciones en citas y referencias, ya que el modelo accede a fuentes reales durante la generación.

## Salidas estructuradas con esquemas JSON:

La recomendación sobre structured outputs ya había sido implementada y validada desde el Sprint 2. Durante el Sprint 3 se mantuvo y se consolidó el uso de esquemas JSON estrictos para la generación de oportunidades, lo que facilitó tanto la validación programática como la evaluación por parte de expertos.

## Few-shot prompting con ejemplos validados:

La estrategia de calibración de calidad se abordó mediante few-shot prompting con ejemplos previamente validados por expertos. Esta técnica, ya anticipada en los ajustes del primer taller, permite al modelo recibir señales concretas sobre el nivel de detalle, el formato y la rigurosidad esperados en las respuestas.

## Enfoque agéntico como dirección futura:

La propuesta de evolucionar hacia un sistema de tipo agente, con ciclos de generación, búsqueda, verificación y refinamiento, fue reconocida como una dirección estratégica relevante. Si bien su implementación completa excede el alcance del Sprint 3, esta línea se documenta en las conclusiones del proyecto como parte de la hoja de ruta para futuras iteraciones del sistema.

## LLM como juez para escalamiento de la evaluación:

La recomendación de utilizar LLMs como jueces se considera una vía prometedora para escalar el proceso de evaluación de la calidad. Durante el Sprint 3, la evaluación se realizó mediante un panel de expertos y rúbricas estructuradas. La incorporación de un LLM evaluador, junto con los frameworks sugeridos en el primer taller (Distilabel), constituye una vía concreta para complementar y asistir la evaluación experta, permitiendo pre-filtrar resultados, estandarizar criterios y optimizar el uso del tiempo de los especialistas en las fases futuras del proyecto.

En resumen, el segundo taller de difusión cumplió un rol de validación y proyección: confirmó la pertinencia de las decisiones técnicas adoptadas en el Sprint 3 (selección de Perplexity Sonar, structured outputs, few-shot prompting) y señaló direcciones claras para la evolución del sistema hacia una arquitectura más autónoma y verificable. Las recomendaciones que exceden el alcance actual del proyecto -en particular el enfoque agéntico y la evaluación automática a escala- quedan documentadas como insumos estratégicos para futuras iteraciones.

## 2. Base de Datos Inicial

## 2.1 Descripción general

El punto de partida del pipeline automatizado de generación de oportunidades es una base de datos maestra de especies de la biodiversidad, almacenada en el archivo Excel biomass\_db.xlsx, ubicado en el directorio data/input/ del repositorio del proyecto. Esta base de datos constituye el insumo fundamental que alimenta todas las etapas posteriores del sistema: desde la generación de análisis mediante modelos de lenguaje (LLMs) hasta la publicación final en el portal Transformar.bio.

Como estrategia para la construcción de esta base de datos, contactamos al INABIO (Instituto Nacional de Biodiversidad de Ecuador), que nos ayudó con la validación y la sugerencia de algunas especies que fueron compiladas en una base de datos inicial. Posteriormente, esta base de datos se amplió con especies adicionales provenientes de países de América Latina y el Caribe, con el propósito de incrementar la cobertura geográfica y taxonómica del portal. Esta expansión responde al objetivo del proyecto de identificar nuevas oportunidades de aprovechamiento y transformación de especies en la región. Cabe recalcar que este archivo sirve para configurar cualquier conjunto de especies para el cual se quiera extraer información sobre su aprovechamiento bioeconómico.

## 2.2 Estructura y contenido

La base de datos está organizada como una hoja de cálculo con las siguientes columnas obligatorias, según lo definido en el módulo pipeline/biomass\_generator.py:

| Columna              | Descripción                                                                                                           |
|----------------------|-----------------------------------------------------------------------------------------------------------------------|
| species              | Nombre científico de la especie (género y especie). Actúa como identificador único tras la eliminación de duplicados. |
| common_name          | Nombre(s) común(es) de la especie, utilizados para contextualizar la consulta al LLM.                                 |
| raw_organic_material | Tipo de materia orgánica cruda o residuo de biomasa asociado a la especie (por ejemplo, bagazo, cáscara, hojas).      |
| main_country         | País principal de producción o presencia de la especie en América Latina y el Caribe.                                 |

Adicionalmente, el sistema contempla una columna opcional trl\_eu\_0 que indica el nivel de madurez tecnológica (TRL, por sus siglas en inglés) de los procesos desarrollados vinculados a una especie. Cuando esta columna no está presente en el archivo de entrada, el sistema asigna un valor por defecto de TRL-5 para enfocar la búsqueda en procesos de transformación con evidencia de validación en entornos reales.

El módulo de carga implementa un mecanismo robusto para la validación y el mapeo de columnas. Si los nombres de las columnas no coinciden exactamente con los esperados, el sistema intenta resolver nombres alternativos comunes (por ejemplo, common\_names en lugar de common\_name, o country en lugar de main\_country). Asimismo, se eliminan filas con valores nulos en las columnas requeridas y se descartan registros duplicados con base en el nombre científico de la especie.

## 2.3 Rol en el pipeline de generación

La base de datos define el alcance completo de las especies que serán procesadas por el pipeline de LLMs. El flujo de ejecución opera de la siguiente manera:

- ∞ Carga y validación: La clase BiomassGenerator lee el archivo Excel mediante la biblioteca pandas, valida la presencia de las columnas requeridas y aplica las transformaciones de limpieza descritas anteriormente.
- ∞ Conversión a formato de entrada: Cada fila del archivo se convierte a un diccionario estructurado con el formato interno del sistema (Biomass), que incluye los campos species, common\_name, raw\_organic\_material, main\_country y trl\_eu\_0.
- ∞ Procesamiento por lotes: Las especies se procesan en lotes configurables (por defecto, 5 especies por lote). Para cada especie, el sistema invoca al controlador de análisis (ImprovedBiomassController), que ejecuta las seis etapas de consulta al LLM: información básica, proceso de transformación, escalabilidad, desarrollo sostenible, potencial de mercado y otras consideraciones.

- ∞ Control de ejecución: El sistema permite limitar el número máximo de especies a procesar mediante el parámetro --max-species, lo cual resulta útil tanto para pruebas de desarrollo como para ejecuciones incrementales. Por ejemplo, en el Segundo Reporte se evaluaron tres especies representativas -Saccharum officinarum, Oryza sativa y Myrciaria dubia- seleccionadas de esta misma base de datos.

## 2.4 Consideraciones sobre el conjunto de datos

Es importante destacar que la base de datos no pretende ser un catálogo exhaustivo de todas las especies de la biodiversidad de la región, sino un conjunto representativo y curado que demuestra la capacidad del sistema automatizado. La selección de especies toma en cuenta aquellas con relevancia para la bioeconomía de América Latina y el Caribe, considerando factores como el volumen de producción, la disponibilidad de residuos de biomasa y el potencial de transformación en productos de valor agregado.

El archivo biomass\_db.xlsx está versionado en el repositorio del proyecto, en la ruta data/input/, lo que permite su trazabilidad y reproducibilidad. Cualquier modificación o ampliación del conjunto de especies se refleja directamente en las ejecuciones posteriores del pipeline, sin necesidad de modificar el código fuente. Esta separación entre datos y lógica de procesamiento constituye una decisión de diseño deliberada que facilita la escalabilidad y el mantenimiento del sistema a largo plazo.

## 3. Generación por LLMs

## 3.1 Arquitectura de la capa LLM

El sistema TransformarBioAI implementa una arquitectura desacoplada para la interacción con modelos de lenguaje de gran escala (LLMs), basada en el patrón de diseño Factory y en una interfaz abstracta común. Este diseño permite intercambiar proveedores de LLM sin modificar la lógica del pipeline de análisis.

## Interfaz abstracta (LLMInterface)

La clase abstracta base LLMInterface (módulo llm/LLMInterface.py) define el contrato que toda implementación de un proveedor debe cumplir. Sus métodos abstractos principales son:

- ∞ \_send\_request(prompt, max\_tokens, temperature, response\_format, timeout): comunicación específica con la API del proveedor.
- ∞ get\_response(prompt, max\_tokens, temperature, response\_format, timeout): extrae un texto limpio a partir de la respuesta cruda de la API.

Además, LLMInterface provee funcionalidad común heredada por todos los proveedores:

- ∞ get\_json\_response(): método central para obtener respuestas en formato JSON. Incluye lógica de reintentos (hasta 3 intentos, con 5 segundos de espera) y la detección de respuestas JSON truncadas.
- ∞ Extracción robusta de JSON: implementada en \_extract\_json\_from\_text(), aplica cuatro estrategias secuenciales: (1) análisis sintáctico de bloques Markdown

- json , (2) expresiones regulares recursivas para JSON anidado, (3) conteo de llaves como mecanismo de respaldo y (4) análisis sintáctico del texto completo como última instancia.
- ∞ Normalización de la estructura JSON: \_normalize\_json\_structure() homogeneiza las variaciones de formato entre proveedores, asegurando que la estructura resultante sea consistente con el formato esperado por el pipeline (nodo raíz Biomass).
- ∞ Validación de parámetros y manejo estandarizado de errores con categorización (NetworkError, JSONParseError, ValidationError, UnexpectedError).

## Patrón Factory (LLMFactory)

La clase LLMFactory (módulo llm/llm\_factory.py) centraliza la creación de instancias LLM. Su método principal, create\_llm(provider, model), recibe el nombre del proveedor y, opcionalmente, el modelo específico, y retorna una instancia configurada y lista para uso. La configuración (claves de API, URLs de endpoints) se obtiene automáticamente a partir de variables de entorno mediante el módulo config.py.

## Proveedores soportados

El sistema soporta los siguientes proveedores y modelos:

| Proveedor   | Modelos disponibles                         | Clase de implementación   |
|-------------|---------------------------------------------|---------------------------|
| OpenAI      | GPT-3.5 Turbo, GPT-4o, O1, O3               | LLMOpenAIGPT              |
| Perplexity  | Sonar (con acceso web)                      | LLMPerplexity             |
| Anthropic   | Claude 3.5 Sonnet                           | LLMClaude                 |
| Ollama      | Llama 3.1, Mixtral 8x7B, Qwen 32B (locales) | LLMOllama                 |

Cada implementación sigue la misma estructura: valida parámetros, construye la petición según la API del proveedor y expone get\_response() con lógica de reintentos. Cabe destacar que los modelos de razonamiento de OpenAI (O1, O3) reciben un tratamiento especial: utilizan max\_completion\_tokens en lugar de max\_tokens, no soportan el parámetro temperature (fijo en 1), y requieren un límite de tokens más alto (16 384 frente a 4 096 para los demás modelos). Además, se les asigna un timeout extendido de 120 segundos (en lugar de 30) debido a la sobrecarga del proceso de razonamiento. Todas las implementaciones incluyen un system prompt que contextualiza al modelo como profesional en biología e industria de transformación de especies, orientado a responder en formato JSON.

## Gestión de configuración

El módulo config.py centraliza la gestión de credenciales y parámetros mediante variables de entorno cargadas desde un archivo .env. La clase Config expone propiedades para cada proveedor (openai\_config, perplexity\_config, claude\_config, ollama\_config) y para la configuración de logging. El sistema valida la presencia de claves de API al inicializarse y ofrece funciones de compatibilidad retroactiva (get\_openai\_gpt3\_5(), get\_perplexity(), etc.) para el código legado.

## 3.2 Framework de análisis en 6 etapas

El controlador principal ImprovedBiomassController (módulo controllers/improved\_main\_controller.py) implementa un framework de análisis estructurado en seis categorías de evaluación, cada una subdividida en secciones. El análisis completo de una especie requiere 18 prompts organizados de la siguiente manera:

|   N. | Categoría               | Secciones   | Contenido principal                                                                                                    |
|------|-------------------------|-------------|------------------------------------------------------------------------------------------------------------------------|
|    1 | Basic Information       | 2+1         | Identificación de especies, taxonomía, descripción, TRL inicial                                                        |
|    2 | Transformation Process  | 3           | Proceso de transformación, productos resultantes, propiedad intelectual y patentes                                     |
|    3 | Scalability             | 5           | Escalabilidad técnica, niveles de producción, viabilidad logística, viabilidad económica, disponibilidad anual y bioma |
|    4 | Sustainable Development | 2           | Contribución a preservación/economía circular, ODS y gases de efecto invernadero                                       |
|    5 | Market Potential        | 3           | Costos de producción y valor económico, análisis de costos y mercado, empresas lideres y donantes potenciales          |
|    6 | Other Considerations    | 2           | Comunidades indígenas y permisos, regulaciones y certificaciones                                                       |
|      | Total                   | 17+1        | 18 prompts por especie (incluyendo Sección1 de Basic Information)                                                      |

## Encadenamiento de contexto entre etapas

Un aspecto fundamental del framework es el encadenamiento de contexto (context chaining) entre prompts. Los resultados de etapas anteriores alimentan los prompts de etapas posteriores. El diccionario req\_prompt en Prompts.py define, para cada sección, los campos requeridos de las respuestas previas. Por ejemplo:

- ∞ TransformationProcess.Sección1 requiere ["species", "trl\_eu", "species"] -utiliza el nombre de la especie y el nivel TRL extraídos de BasicInformation.
- ∞ Scalability.Sección2 requiere ["species", "resulting\_products", "description\_trans\_process", "species"] -incorpora los productos resultantes y la descripción del proceso de transformación obtenidos en la etapa anterior.
- ∞ MarketPotential.Sección2 requiere ["resulting\_products", "species", "species"] -referencia los productos derivados para solicitar un análisis de costos y mercado.

El método \_build\_prompt\_arguments() del controlador recupera dinámicamente estos valores de self.req\_responses y los inyecta en las plantillas de prompt mediante formateo de cadenas (%s). Cuando un campo no está disponible, se utiliza el valor por defecto "Not available" para no interrumpir el procesamiento.

El método \_extract\_required\_info() analiza las respuestas del LLM después de cada etapa de BasicInformation y de TransformationProcess para extraer los datos necesarios para los prompts subsiguientes: trl\_eu, resulting\_products, industrial\_app y description\_trans\_process.

## 3.3 Estrategia de prompting

## Evolución del enfoque de prompting

La estrategia de prompting evolucionó a lo largo del desarrollo del proyecto:

- ∞ Sprint 1 (zero-shot): los prompts base, definidos en prompts/Prompts.py, contienen instrucciones detalladas sobre la estructura JSON esperada, los campos requeridos y el formato de referencias (APA 7.a edición), pero no incluyen ejemplos de respuesta. Este enfoque se documenta en el Segundo Reporte (Tabla 4).
- ∞ Sprint 3 (few-shot): el módulo prompts/Prompts\_fewshot.py incorpora ejemplos concretos de respuesta dentro de cada prompt. Por ejemplo, para BasicInformation.Sección1 se incluye un ejemplo completo de un objeto JSON con la especie Myrciaria dubia (camu-camu), mostrando la estructura exacta de campos (species, common\_name, raw\_organic\_material, main\_country, trl\_eu\_0). Para BasicInformation.Sección2 se provee ejemplos detallados con description, known\_use, negative\_impact, source\_class y source\_subclass.

El diccionario few\_shot\_examples almacena los ejemplos por separado para evitar interferencias con el formateo de cadenas %s. En las plantillas de prompt\_obj del módulo few-shot, los ejemplos se concatenan directamente al final de la instrucción.

## Formato de salida JSON estructurado

Todos los prompts solicitan al LLM que devuelva su respuesta como un objeto JSON con un nodo principal nombrado (tipicamente el nombre de la especie o "Biomass"). Cada prompt específica explícitamente los atributos de datos esperados. Por ejemplo, el prompt de TransformationProcess.Sección1 solicita los atributos description\_trans\_process, evidence\_references, resulting\_products y references\_section.

Además del control por instrucción, las implementaciones de OpenAI soportan el parámetro response\_format para forzar salida JSON a nivel de API. Perplexity soporta esquemas JSON específicos mediante json\_schema. El módulo prompts/Responses\_Prompts.py define modelos Pydantic (por ejemplo, BISección1) que se utilizan como esquemas de validación cuando el proveedor lo soporta.

## Datos categóricos

El módulo Prompts.py incluye un diccionario categorical\_data que define las taxonomías y clasificaciones utilizadas por el portal Transformar.bio: clases de biomasa, tipos de fuente, niveles TRL-EU, ODS, países y biomasType. Estos datos categóricos se emplean tanto para orientar las respuestas del LLM como para la etapa posterior de conversión de formato (documentada en la sección correspondiente del pipeline).

Para mayor detalle sobre el contenido de cada prompt, consúltese la Tabla 4 del Segundo Reporte, donde se documenta el texto completo de las 18 plantillas.

## 3.4 Proceso de generación

## Orquestación mediante biomass\_generator.py

El módulo pipeline/biomass\_generator.py es el punto de entrada principal para la generación masiva de análisis. La clase BiomassGenerator orquesta el proceso completo:

- ∞ Carga de la base de datos: lee el archivo Excel (data/input/biomass\_db.xlsx) con las especies a analizar usando pandas. Valida las columnas requeridas (species, common\_name, raw\_organic\_material, main\_country) e implementa el mapeo automático de los nombres alternativos de dichas columnas. Si no existe la columna TRL, se asigna el valor por defecto TRL-5.
- ∞ Conversión de formato: cada fila de Excel se transforma en el formato de entrada esperado por ImprovedBiomassController: un diccionario con la estructura {"Biomass": [{"species": ..., "common\_name": ..., ...}]}.
- ∞ Procesamiento por lotes: las especies se procesan en lotes configurables (por defecto, 5 especies por lote). Para cada especie, se instancia un ImprovedBiomassController con el modelo seleccionado y un directorio de salida específico para esa especie. El método run\_analysis() del controlador ejecuta los 18 prompts del framework de análisis.
- ∞ Seguimiento del progreso y reanudación: el generador mantiene listas las especies procesadas con éxito, las fallidas y las omitidas. Las especies ya procesadas se detectan y saltan automáticamente, lo que permite reanudar las ejecuciones interrumpidas.
- ∞ Salida: cada especie genera un archivo JSONL (JSON Lines) con las respuestas de todas las etapas de análisis, almacenado en output/analyses/species\_{nombre}/. Al finalizar, se genera un archivo JSON de resumen con estadísticas de la ejecución (total procesado, exitosos, fallidos y duración).

## Manejo de errores y reintentos

La estrategia de manejo de errores opera en múltiples niveles:

- ∞ Nivel de API (LLMInterface): cada llamada a get\_json\_response() incluye hasta 3 reintentos, con una espera de 5 segundos entre ellos. Se detectan respuestas JSON truncadas (mediante el análisis del balance de llaves y de patrones de error) para reintentarlas automáticamente.
- ∞ Nivel de proveedor (get\_response() en cada implementación): reintentos específicos ante respuestas vacías, contenido None o la ausencia de opciones en la respuesta de la API.
- ∞ Nivel de sección (\_process\_section()): si una sección falla, se registra el error y se continúa con las secciones restantes de la misma especie.

- ∞ Nivel de especie (\_process\_species\_analysis()): si una especie completa falla, se continúa con las demás especies del lote.
- ∞ Nivel de lote (process\_batch()): los resultados se clasifican en exitosos, fallidos u omitidos y se acumulan para el reporte final.

## Interfaz de línea de comandos

El generador se invoca desde la línea de comandos con parámetros configurables:

python biomass\_generator.py --model Perplexity --max-species 10 - -batch-size 5 --output output/analyses

Los modelos disponibles son: ChatGPT35, ChatGPT4, OpenAI\_O3, Perplexity y Claude. El modelo por default es Perplexity.

## 3.5 Recomendación de modelo

Con base en los resultados experimentales documentados en el Segundo Reporte, la selección de modelo para producción sigue las siguientes directrices:

- ∞ Perplexity Sonar (recomendado para producción): ofrece la mejor relación calidadcosto para la generación masiva de análisis. Su principal ventaja diferenciadora es el acceso a información web en tiempo real, lo que permite ofrecer respuestas con datos actualizados y referencias verificables. El costo por especie es significativamente menor que el de los modelos de razonamiento de OpenAI.
- ∞ OpenAI O3 con few-shot (de mayor calidad): produce análisis más profundos y coherentes, especialmente en las categorías de escalabilidad y potencial de mercado. Sin embargo, su costo es considerablemente mayor y los tiempos de respuesta son más largos debido a la sobrecarga del modelo de razonamiento. Se recomienda para casos en los que la calidad máxima justifique el costo adicional.
- ∞ Flexibilidad de configuración: el diseño basado en el patrón Factory permite cambiar de modelo mediante un argumento de línea de comandos (--model), sin necesidad de modificar el código. Esto facilita la comparación experimental entre proveedores y la adaptación a cambios en la disponibilidad o los precios de las APIs.

Para una discusión detallada de las métricas de evaluación comparativa entre modelos (completitud, exactitud del formato JSON, calidad de las referencias y coherencia entre secciones), consúltese la sección de resultados experimentales del Segundo Reporte.

## 4. División por productos

## 4.1 Propósito de esta etapa

La Etapa 3 del pipeline (split) tiene como función dividir los archivos JSONL consolidados que genera la Etapa 2 en archivos individuales, uno por cada producto o transformación identificada. En la etapa anterior, el LLM produce un único archivo JSONL por especie de biomasa que contiene todas las oportunidades de transformación encontradas para esa especie. Sin embargo, cada oportunidad de transformación en el portal Transformar.bio constituye un registro independiente, por lo que es necesario separar la información antes de continuar con las etapas posteriores del pipeline.

## 4.2 Justificación

El modelo de datos del portal Transformar.bio trata cada producto derivado de una especie como una entidad independiente, con sus propias secciones de información básica, proceso de transformación, escalabilidad, sostenibilidad, potencial de mercado y otras consideraciones. La división por productos garantiza que cada archivo resultante represente exactamente un registro listo para ser convertido al formato del portal y cargado en la base de datos de Transformar.bio.

## 4.3 Funcionamiento

El script split\_biomass\_by\_product.py implementa la siguiente lógica:

- ∞ Carga del archivo JSONL: lee el archivo de entrada línea por línea y analiza sintácticamente cada objeto JSON. Las entradas con errores (tanto a nivel superior como en el campo response) son descartadas con una advertencia.
- ∞ Detección del formato de origen: El script identifica automáticamente si los datos fueron generados por OpenAI, Perplexity o Claude, ya sea a partir del nombre del archivo o mediante un análisis heurístico del contenido. Esto es relevante porque cada proveedor de LLM produce estructuras JSON ligeramente distintas.
- ∞ Extracción de información por especie: Para cada entrada, el script normaliza el nombre de la especie (resolviendo variantes como nombres comunes o claves derivadas de procesos) y agrupa toda la información bajo un identificador canónico de especie. Si el módulo LLMFactory está disponible, se utiliza un LLM auxiliar para la normalización inteligente de nombres; de lo contrario, se recurre a la correspondencia básica mediante patrones.
- ∞ Identificación de productos: A partir de las claves presentes en secciones como industrial\_app, technical\_scalability, economic\_scalability y otras, el script determina la lista de productos de transformación contenidos en los datos.
- ∞ Creación de archivos individuales: Para cada producto, se genera un archivo JSONL independiente que incluye las seis secciones del framework de análisis (información básica, proceso de transformación, escalabilidad, desarrollo sostenible, potencial de mercado y otras consideraciones), filtradas para contener únicamente los datos correspondientes a ese producto. Las secciones globales (referencias, descripción del proceso, patentes, entre otras) se replican en todos los archivos. El campo resulting\_products se actualiza para contener únicamente el producto en cuestión.
- ∞ Análisis de secciones faltantes: Antes de procesar, el script verifica la presencia de las 16 secciones esperadas (desde BasicInformation\_Sección1 hasta OtherConsiderations\_Sección2) e informa sobre secciones ausentes o con errores, incluyendo información detallada del error para facilitar la depuración.

## 4.4 Entrada y salida

| Aspecto               | Detalle                                                                                                          |
|-----------------------|------------------------------------------------------------------------------------------------------------------|
| Entrada               | Archivos JSONL en `output/analyses/` (generados por la Etapa 2)                                                  |
| Salida                | Archivos JSONL individuales en `output/split/`                                                                   |
| Convención de nombres | `{Formato}_{Especie}_{Producto}.jsonl`, por ejemplo `Perplexity_Myrciaria_dubia_Anthocyanin_rich_extracts.jsonl` |
| Resumen               | Archivo `split_summary_enhanced.txt` con estadísticas de la ejecución                                            |

El script soporta tanto el procesamiento de un archivo individual como el de un directorio completo por lotes. En modo por lotes, se crea un subdirectorio split\_{nombre\_archivo} para cada archivo de entrada y se genera un resumen consolidado en formato JSON y en texto plano (batch\_processing\_summary.json y batch\_processing\_summary.txt).

## 4.5 Ejecución

La etapa puede invocarse de las siguientes formas:

```
# Mediante el punto de entrada unificado python3 run_pipeline.py split output/analyses/ output/split/ # Mediante ejecución directa del módulo python3 -m pipeline.split_biomass_by_product output/analyses/ output/split/
```

## 4.6 Estructura de datos por producto

Cada archivo de salida contiene un conjunto de entradas JSONL que cubren las seis áreas del framework de análisis de TransformarBioAI:

- ∞ BasicInformation (Secciones 1-2): Identificación taxonómica de la especie, nivel de TRL, descripción y usos actuales.
- ∞ TransformationProcess (Secciones 1-3): Métodos de procesamiento, productos resultantes, patentes y propiedad intelectual.
- ∞ Scalability (Secciones 1-5): Viabilidad técnica, económica y logística, incluyendo equipamiento, insumos y las habilidades requeridas.
- ∞ SustainableDevelopment (Secciones 1-2): Impacto ambiental, contribución a los ODS y economía circular.
- ∞ MarketPotential (Secciones 1-3): Análisis de mercado, estructura de costos, empresas de referencia y potenciales inversores.
- ∞ OtherConsiderations (Secciones 1-2): Marco regulatorio, comunidades indígenas, certificaciones y gestión de residuos.

Las secciones que contienen datos específicos por producto (como industrial\_app o economic\_scalability) se filtran para incluir únicamente la información del producto correspondiente. Cuando no se encuentra una correspondencia exacta por clave, el script emplea un algoritmo de similitud basado en coeficientes de Jaccard, con un umbral de confianza mínimo de 0.3, y reporta coincidencias de baja confianza como advertencias.

## 5. Conversión de Formato

## 5.1 Propósito de la etapa

La Etapa 4 del pipeline tiene como objetivo transformar los archivos JSON generados en la etapa de división (split) del formato interno de la IA (denominado "formato AI") al esquema estructurado que requiere el portal Transformar.bio y su base de datos PostgreSQL (denominado "formato Bio"). Esta conversión es necesaria porque la estructura de datos generada por los modelos de lenguaje durante la generación de análisis no coincide directamente con el esquema relacional del portal, diseñado originalmente para formularios web completados manualmente. El módulo encargado de esta transformación es pipeline/format\_converter.py, implementado mediante la clase FormatConverter.

El conversor opera de forma bidireccional: permite tanto la conversión de formato AI a formato Bio (utilizada en el flujo principal del pipeline) como la conversión inversa de formato Bio a formato AI. Esta segunda dirección resulta útil para incorporar registros del portal existentes como datos de referencia o de entrenamiento.

## 5.2 Mapeo de secciones

El formato AI organiza la información en seis contextos temáticos derivados del marco de análisis de seis etapas descrito en secciones anteriores. El formato Bio, en cambio, utiliza secciones con nombres distintos, adaptados al esquema de la base de datos del portal. La correspondencia entre ambos formatos es la siguiente:

| Sección en formato AI (contexto)   | Sección en formato Bio (clave JSON)   |
|------------------------------------|---------------------------------------|
| BasicInformation                   | basic_information                     |
| TransformationProcess              | transformation_process                |
| Scalability                        | scalability                           |
| SustainableDevelopment             | sustainability                        |
| MarketPotential                    | market                                |
| OtherConsiderations                | regulations                           |

Cada sección del formato Bio se construye mediante un método dedicado dentro de la clase FormatConverter (por ejemplo, \_build\_basic\_information, \_build\_transformation\_process, \_build\_scalability, entre otros). Estos métodos extraen, transforman y reorganizan los campos provenientes del formato AI para ajustarlos a la estructura esperada por el portal.

## 5.3 Mapeo de datos categóricos

Una de las funciones más críticas del conversor es la traducción de valores descriptivos generados por el LLM a identificadores numéricos que utiliza la base de datos PostgreSQL del portal. El sistema mantiene diccionarios de referencia inversa construidos a partir de los datos categóricos definidos en el módulo prompts/Prompts.py. Los principales mapeos categóricos son:

- ∞ Países a identificadores: Los nombres de países (por ejemplo, "Ecuador", "Colombia") se convierten en sus correspondientes IDs numéricos en la tabla de ubicaciones del portal mediante el diccionario reverse\_countries.
- ∞ Niveles TRL a identificadores: Las descripciones de los niveles de madurez tecnológica (TRL-EU) se mapean a IDs categóricos (TRL5 = 1, TRL6 = 2, ..., TRL9 = 5) mediante el diccionario reverse\_TRL.
- ∞ Objetivos de Desarrollo Sostenible (ODS) a identificadores: Las contribuciones a los ODS extraídas del análisis de sostenibilidad se convierten en IDs numéricos. El método \_extract\_sdg\_ids identifica los números de ODS a partir de claves con el formato SDG\_N en los datos de entrada.
- ∞ Clase de biomasa: Las descripciones de clase de biomasa se refinan en las categorías estandarizadas del portal: R (Biomasa Residual), N (Biomasa Natural) y P (Biomasa Producida).
- ∞ Clase de fuente, subclase y tipo de fuente: Se resuelven en IDs numéricos mediante los diccionarios reverse\_class, reverse\_subclass y reverse\_source\_type.

En los casos en que el valor proporcionado por el LLM es una descripción textual en lugar de un identificador numérico, el conversor invoca un modelo de lenguaje auxiliar (ChatGPT-3.5) para clasificar el valor en la categoría correcta. Esta estrategia permite manejar la variabilidad inherente en las respuestas de los LLMs sin requerir coincidencias exactas con los catálogos del portal.

## 5.4 Validación y transformación de datos

El conversor implementa múltiples mecanismos de validación y normalización para garantizar la integridad de los datos convertidos:

- ∞ Valores por defecto: Cuando un campo requerido no está presente en los datos de entrada, el sistema asigna los valores predeterminados definidos en el diccionario default\_values. Por ejemplo, la clase de biomasa se establece en "R", el identificador de ubicación en 1 y la moneda por defecto en USD (ID 34).
- ∞ Manejo de tipos heterogéneos: Los campos como current\_negative\_impact y brief\_description pueden presentarse como diccionarios, listas o cadenas de texto. El conversor detecta el tipo de dato y aplica la transformación correspondiente, concatenando elementos o formateando claves y valores en HTML cuando es necesario.
- ∞ Consolidación de datos duplicados: El método \_merge\_dict\_data combina información de múltiples entradas JSONL del mismo contexto, actualizando estructuras anidadas sin perder datos previos. Incluye verificaciones defensivas para manejar casos en los que los datos de entrada no sean diccionarios.
- ∞ Extracción de referencias: Las referencias bibliográficas se extraen de diversos campos (references\_section, references section, evidence\_references) y se normalizan a un formato de citación estándar, incluyendo tanto referencias estructuradas (formato Perplexity con autor, año y título) como referencias en texto plano (formato OpenAI).
- ∞ Validación de formato Bio: Al cargar archivos en formato Bio (para la conversión inversa), el sistema verifica la presencia de las secciones obligatorias basic\_information y transformation\_process.

## 5.5 Entradas y salidas

Entrada: Los archivos de entrada son los archivos JSON individuales por producto generados en la Etapa 2, ubicados en el directorio output/split/. Cada archivo corresponde a un producto derivado de una especie de biomasa y contiene entradas en formato JSONL organizadas por contexto temático.

Salida: Los archivos convertidos se almacenan en el directorio output/converted/ como archivos JSON individuales. Cada archivo de salida contiene un único objeto JSON con las seis secciones del formato Bio (basic\_information, transformation\_process, scalability, sustainability, market y regulations), listo para su carga directa en la base de datos PostgreSQL del portal Transformar.bio mediante la Etapa 4.

Datos de referencia: El directorio data/reference/ contiene archivos de ejemplo en ambos formatos que sirven como referencia para la validación. En particular, data/reference/format\_transformarAI/ contiene muestras en formato AI en JSONL, data/reference/format\_transformarBio/ contiene muestras en formato Bio en JSON, y data/reference/test\_small/ proporciona un conjunto reducido de tres archivos para pruebas rápidas de validación.

## 5.6 Ejecución

La conversión de formato se ejecuta como la tercera etapa del pipeline, ya sea a través del punto de entrada unificado o mediante invocación directa del módulo:

```
python3 run_pipeline.py convert --input output/split/ --output output/converted/ python3 -m pipeline.format_converter --input output/split/ -- output output/converted/
```

El método convert\_folder\_ai\_to\_bio procesa todos los archivos JSONL del directorio de entrada de forma secuencial, registrando el resultado de cada conversión (exitosa o fallida) junto con métricas de tiempo de ejecución. Al finalizar, el sistema presenta un resumen con el total de archivos procesados, la cantidad de conversiones exitosas y fallidas, y la tasa de éxito global. Los errores se registran con información detallada de trazabilidad, incluyendo el tipo de excepción, la ubicación exacta en el código y el traceback completo, tanto en la consola como en el archivo de registro output/format\_converter.log.

## 6. Carga a Base de Datos

La Etapa 5 del pipeline constituye el paso final del flujo de datos: la carga de los archivos JSON convertidos en la base de datos PostgreSQL que respalda el portal Transformar.bio. Esta etapa toma los archivos generados en la Etapa 4 (conversión de formato) y los inserta como registros de transformación en las tablas correspondientes, dejándolos disponibles para la revisión del equipo de curadores.

## 6.1 Arquitectura del módulo

El módulo de carga se compone de dos scripts complementarios dentro del directorio pipeline/:

- ∞ orchestrate\_json\_upload.py: Script principal de orquestación. Implementa la clase TransformationOrchestrator, que coordina el proceso completo de carga: conexión a la base de datos, verificación del usuario destino, escaneo y validación del directorio de archivos JSON, procesamiento secuencial de cada archivo, validación posterior de los registros insertados y generación de un reporte de resultados. También ofrece un modo --dry-run que permite verificar la configuración sin ejecutar inserciones.
- ∞ json\_to\_postgres.py: Script de inserción individual. Proporciona funciones modulares para conectarse a la base de datos, crear registros de metadatos (TransformationMetadata), insertar objetos de transformación (UserTransformationOBJ) y verificar las importaciones realizadas. Opera como una alternativa más directa al orquestador, procesando todos los archivos JSON de un directorio dado.

Ambos scripts comparten la misma lógica de inserción: por cada archivo JSON, primero se crea un registro en la tabla TransformationMetadata (que almacena la imagen asociada) y luego se inserta el objeto de transformación en la tabla UserTransformationOBJ, vinculando el JSON completo, el usuario responsable, el estado de publicación y una descripción de registro (log).

## 6.2 Configuración de la base de datos

La conexión a PostgreSQL se configura exclusivamente mediante variables de entorno, cargadas a través de un archivo .env:

| Variable                       | Descripción                                     | Valor por default       |
|--------------------------------|-------------------------------------------------|-------------------------|
| POSTGRES_HOST                  | Dirección del servidor PostgreSQL               | localhost               |
| POSTGRES_DATABASE              | Nombre de la base de datos                      | biomassdb               |
| POSTGRES_USER                  | Usuario de la base de datos                     | (requerido)             |
| POSTGRES_PASSWORD              | Contraseña del usuario                          | (requerido)             |
| POSTGRES_PORT                  | Puerto de conexión                              | 5432                    |
| DEFAULT_USER_EMAIL             | Correo electrónico para atribución de registros | computació[correo redactado] |
| DEFAULT_TRANSFORMATION _STATUS | Estado inicial de los registros                 | DRAFT                   |

Las variables POSTGRES\_USER y POSTGRES\_PASSWORD son obligatorias. El sistema valida su presencia al inicio de la ejecución y lanza un error si no están definidas.

## 6.3 Proceso de inserción

El orquestador ejecuta los siguientes pasos de forma secuencial:

- ∞ Conexión a la base de datos: Establece la conexión a PostgreSQL con psycopg2 y RealDictCursor para obtener resultados en formato de diccionario.
- ∞ Verificación del usuario: Consulta la tabla User para confirmar que el correo configurado en DEFAULT\_USER\_EMAIL corresponde a un usuario existente en el sistema.
- ∞ Escaneo del directorio: Enumera los archivos .json del directorio especificado, los ordena alfabéticamente y valida la estructura de una muestra inicial, verificando la presencia de las secciones requeridas: basic\_information, transformation\_process, scalability, sustainability, market y regulations.
- ∞ Procesamiento de archivos: Para cada archivo, lee el contenido JSON, crea un registro de metadatos y luego inserta el objeto de transformación con su descripción de log correspondiente.
- ∞ Validación posterior: Consulta cada registro recién insertado para confirmar que es accesible y que los campos clave (nombre de especie, producto, valor de mercado) se extrajeron correctamente del objeto JSONB.
- ∞ Generación de reporte: Produce un resumen con estadísticas de procesamiento, listado de importaciones exitosas y fallidas, y un desglose por especie.

## 6.4 Estado DRAFT como mecanismo de seguridad

Todos los registros se insertan con el estado DRAFT por defecto, definido por la variable DEFAULT\_TRANSFORMATION\_STATUS. Este mecanismo cumple una función crítica de control de calidad: los registros en estado borrador no son visibles públicamente en el portal Transformar.bio. Esto permite que el equipo de curadores revise cada transformación importada, verifique la exactitud de los datos generados por inteligencia artificial y apruebe su publicación de forma individual. De esta manera, se evita que la información no validada llegue a los usuarios finales del portal.

## 6.5 Manejo de errores

El sistema implementa el manejo de errores en múltiples niveles. Cada inserción individual está protegida por un bloque try/except que, en caso de fallo, ejecuta un rollback de la transacción para evitar estados inconsistentes en la base de datos. Los errores se registran en una estructura interna de resultados que distingue entre importaciones exitosas y fallidas, y se incluyen en el reporte final. El orquestador también captura errores a nivel global (conexión, verificación de usuario, fallas inesperadas) y garantiza el cierre de la conexión a la base de datos en el bloque finally, independientemente del resultado de la ejecución.

## 7. Resultado: Portal Transformar.bio

La validación final de cualquier pipeline automatizado consiste en verificar que los registros generados se integren correctamente en el sistema de destino y resulten accesibles para los usuarios finales. En esta sección se presentan las evidencias de la carga exitosa de registros generados por el pipeline de IA generativa en el portal Transformar.bio, así como el flujo de curación que garantiza la calidad de los datos antes de su publicación.

## 7.1 Integración con el portal

El pipeline desarrollado culmina con la carga automatizada de registros en la base de datos del portal Transformar.bio mediante acceso directo a dicha base de datos. Una vez que los registros en formato JSON han sido generados por el modelo de lenguaje, convertidos al esquema requerido y validados estructuralmente, el módulo de carga los envía al portal con el estado DRAFT. Este estado inicial asegura que ningún registro generado automáticamente se publique sin pasar previamente por un proceso de revisión humana.

Los registros cargados quedan asociados a la cuenta de usuario "transformarai", creada específicamente para identificar las contribuciones realizadas por el sistema de IA generativa. Además, cada registro porta de forma visible la insignia "Transformar.bio AI", lo que permite distinguir con transparencia el contenido generado automáticamente del contenido aportado por colaboradores humanos. Esta decisión de diseño responde al principio de trazabilidad y transparencia en el uso de la inteligencia artificial para la generación de datos científicos.

## 7.2 Flujo de curación

El proceso de publicación sigue un flujo de curación estructurado en varias etapas:

- ∞ Carga automatizada: el pipeline envía los registros al portal con el estado DRAFT.
- ∞ Cola de curación: los registros se encuentran en la interfaz de curación, donde los revisores designados pueden acceder a ellos.
- ∞ Revisión y validación: los curadores evalúan la precisión, la completitud y la calidad de la información contenida en cada registro, comparándola con fuentes bibliográficas y bases de datos de referencia.
- ∞ Publicación: los registros aprobados pasan a estado público y se vuelven visibles para todos los usuarios del portal.

La Figura 2 muestra la interfaz de curación del portal Transformar.bio. En esta vista se observan las secciones "Your Transformations in Curation" y "Transformations in Need of Curation", donde se listan los registros pendientes de revisión. Se puede apreciar un registro correspondiente a Myrciaria dubia (camu-camu) - Fruit pulp, generado por el pipeline e identificado con la insignia "Transformar.bio AI". La descripción asociada al registro detalla las características botánicas y el origen geográfico de la especie, información extraída y sintetizada automáticamente por el modelo de lenguaje a partir de la literatura científica.

Figura 2. Interfaz de curación del portal Transformar.bio. Los registros generados por el pipeline de IA aparecen en la cola de curación con la insignia "Transformar.bio AI", lo que permite a los revisores identificarlos y evaluarlos antes de su publicación.

![Figura 4: captura de pantalla](img/tercerinforme-bid-fase02-3/fig-04.webp)

## 7.3 Vista de contribuciones del usuario

La Figura 3 muestra la página "My Contributions" del portal, donde se visualizan los registros cargados bajo la cuenta del usuario "transformarai". En esta vista se observan dos registros de Myrciaria dubia - Fruit pulp, ambos con la insignia "Transformar.bio AI". Los registros muestran el estado "Ongoing" junto con las descripciones completas generadas por el modelo, lo que permite al administrador del pipeline realizar un seguimiento del inventario de contribuciones automatizadas.

Figura 3. Vista de "My Contributions" en el portal Transformar.bio. Los registros generados por el pipeline se rastrean bajo la cuenta "transformarai", lo que facilita la gestión y el monitoreo de las contribuciones automatizadas.

![Figura 5: tabla](img/tercerinforme-bid-fase02-3/fig-05.webp)

## 7.4 Validación del pipeline de extremo a extremo

Los resultados presentados en esta sección demuestran el funcionamiento completo del pipeline de extremo a extremo. El flujo operativo verificado abarca la totalidad de la cadena de procesamiento: desde la consulta a la base de datos de especies, pasando por la generación de contenido mediante el modelo de lenguaje, la conversión al formato estructurado requerido por el portal, la carga automatizada a través de la API, hasta la visualización de los registros tanto en la interfaz de curación como en el panel de contribuciones del usuario.

La inclusión sistemática de la insignia "Transformar.bio AI" en todos los registros generados automáticamente constituye un mecanismo fundamental de transparencia. Este etiquetado permite a los curadores, investigadores y usuarios del portal identificar inequívocamente el origen de cada registro, preservando la integridad del proceso científico y facilitando la evaluación diferenciada del contenido según su fuente de generación.

Este resultado confirma que el sistema desarrollado no solo es capaz de generar información estructurada y de calidad a partir de modelos de lenguaje, sino que también se integra de manera efectiva con la infraestructura existente del portal Transformar.bio, respetando sus flujos de trabajo y mecanismos de control de calidad.

## 8. Conclusiones

El presente documento constituye el tercer y último reporte del proyecto RG-T4005, y con él se cierra formalmente el ciclo de trabajo contratado entre el Banco Interamericano de Desarrollo (BID) y la Universidad San Francisco de Quito USFQ. A lo largo de tres sprints y sus correspondientes informes, el proyecto ha transitado desde la exploración inicial de modelos de lenguaje hasta la puesta en operación de un pipeline completo de generación automatizada de oportunidades de bioeconomía, integrado con el portal Transformar.bio. Las conclusiones que se presentan a continuación sintetizan los hallazgos acumulados del proyecto, con énfasis en las contribuciones específicas de este tercer sprint.

## 8.1 El pipeline de software es operativo de extremo a extremo

El resultado más tangible de este tercer sprint es la demostración de que el pipeline de generación automatizada funciona como un sistema completo y desplegable. El flujo operativo abarca desde la consulta de la base de datos de especies, pasando por la generación de contenido mediante modelos de lenguaje, la división automática por productos, la conversión de formato al esquema requerido por Transformar.bio, hasta la carga efectiva de registros en la base de datos del portal. Los registros generados han sido subidos exitosamente al portal con el estado DRAFT (borrador), lo que permite su posterior revisión por parte de curadores humanos antes de su publicación definitiva. Este logro representa la materialización práctica de las conclusiones experimentales del Segundo Reporte. Mientras que aquel documento demostró la viabilidad técnica de la generación asistida por inteligencia artificial -con las fortalezas y limitaciones de cada modelo evaluado-, el presente reporte demuestra que dicha viabilidad puede traducirse en una infraestructura de software funcional, reproducible y lista para su uso en producción.

## 8.2 La arquitectura modular garantiza extensibilidad

La arquitectura de software adoptada -basada en un patrón de fábrica (factory pattern) para la selección de modelos de lenguaje, prompts configurables y un pipeline de cuatro etapas con interfaces claras entre componentes- ha demostrado ser una decisión de diseño acertada. Esta modularidad permite, sin modificar el núcleo del sistema, incorporar nuevos modelos de lenguaje conforme evolucionen, ajustar los prompts en función de hallazgos futuros o adaptar el formato de salida ante cambios en el esquema de datos de Transformar.bio.

La relevancia de esta decisión arquitectónica se hace evidente al considerar la velocidad con la que evoluciona el ecosistema de modelos de lenguaje. Durante el propio período de ejecución del proyecto, se observaron cambios significativos en las versiones y capacidades de los modelos evaluados, lo que refuerza la necesidad de una infraestructura no acoplada de forma rígida a un proveedor o modelo específico.

## 8.3 Síntesis de los hallazgos experimentales del proyecto

El Segundo Reporte (Sección 4, Conclusiones) documentó en detalle nueve conclusiones derivadas de la evaluación comparativa de modelos de lenguaje en dos rondas experimentales. Sin pretender reiterar la totalidad de dichos hallazgos, es pertinente destacar aquellos que han resultado más determinantes para las decisiones de diseño e implementación del pipeline final:

Complementariedad de modelos. La conclusión de que ningún modelo individual es universalmente superior (Conclusión 1 del Segundo Reporte) se refleja directamente en la arquitectura del pipeline, que permite seleccionar el modelo más adecuado según el tipo de tarea. Los modelos de razonamiento como O3 mostraron ventajas en tareas analíticas (Conclusión 2), mientras que modelos con acceso web en tiempo real como Perplexity resultaron críticos para la obtención de información actualizada (Conclusión 3).

Efecto diferenciado de las estrategias de prompting. El refinamiento iterativo de prompts produjo mejoras modestas pero reales, con un incremento promedio de +4.8% entre la primera y la segunda ronda (Conclusión 4). Sin embargo, la estrategia de few-shot learning mostró efectos diferenciados por modelo: beneficiosa para O3 (+4.4 puntos porcentuales) pero contraproducente para Perplexity (-6.8 puntos porcentuales) (Conclusión 5). Estos hallazgos han informado sobre la configuración de los prompts por defecto del pipeline.

Persistencia de alucinaciones. La ingeniería de prompts redujo, pero no eliminó, la generación de referencias bibliográficas inexistentes (Conclusión 6). Esta limitación ha sido un factor determinante en la decisión de diseño de cargar los registros en el estado DRAFT, lo que requiere una revisión humana obligatoria antes de la publicación.

Variabilidad interevaluador. El hallazgo de que la variabilidad entre evaluadores humanos supera la de los modelos (Conclusión 7) subraya tanto la subjetividad inherente a la evaluación de contenido generado como la necesidad de desarrollar mecanismos de evaluación automatizada más objetivos.

## 8.4 El flujo de curación como salvaguarda operativa

Una de las contribuciones más relevantes de este tercer sprint es la formalización del flujo de trabajo de curación: la inteligencia artificial genera registros, los curadores humanos los revisan y, solo tras su aprobación, estos se publican en el portal. Este esquema de human-in-the-loop constituye la salvaguarda operativa que hace viable el escalamiento masivo de la generación de contenido (Conclusión 8 del Segundo Reporte) sin comprometer la calidad ni la credibilidad del portal Transformar.bio.

Este flujo aborda de manera pragmática las limitaciones actuales de los modelos de lenguaje -en particular la persistencia de alucinaciones en referencias y la variabilidad en la precisión de los datos cuantitativos-, al tiempo que preserva la ventaja de velocidad y escala que ofrece la generación automatizada. La carga en estado DRAFT asegura que ningún contenido no revisado sea visible para los usuarios finales del portal.

## 8.5 Incorporación parcial de las recomendaciones del Segundo Taller

El Segundo Taller de difusión del proyecto generó recomendaciones técnicas relevantes, entre las que destacan la implementación de un sistema de Generación Aumentada por Recuperación (RAG) con el contenido existente de Transformar.bio, la adopción de una arquitectura de agente (agentic architecture) para orquestar múltiples modelos y la incorporación de verificación automatizada posgeneración. Estas recomendaciones han sido parcialmente abordadas en el diseño del pipeline -la arquitectura modular facilita su futura implementación- y se mantienen como direcciones prioritarias de trabajo.

## 8.6 Limitaciones del proyecto

Es importante reconocer las limitaciones que contextualizan los hallazgos del proyecto:

- ∞ Tamaño muestral en la evaluación. Las evaluaciones comparativas se realizaron con tres especies por ronda experimental y con tres evaluadores expertos, lo que, si bien permitió obtener conclusiones orientativas, limita la capacidad de generalización estadística de los resultados.
- ∞ Evolución de los modelos durante el proyecto. Los modelos de lenguaje evaluados recibieron actualizaciones durante el período de ejecución, lo que incrementó la complejidad del desarrollo del proyecto.
- ∞ Sesgo de los evaluadores. A pesar de contar con rúbricas estructuradas, la evaluación humana está sujeta a sesgos individuales, como lo evidencia la alta variabilidad inter-evaluador reportada.
- ∞ Persistencia de alucinaciones en referencias. Aunque reducidas mediante ingeniería de prompts, las referencias bibliográficas fabricadas no han sido eliminadas por completo, lo que refuerza la necesidad de un flujo de curación humana complementado con la incorporación de la verificación automatizada de referencias en la posgeneración.

## 8.7 Líneas de trabajo futuro

A partir de los hallazgos acumulados en los tres sprints y las recomendaciones recibidas en los talleres de difusión, se identifican las siguientes líneas prioritarias de trabajo futuro:

- ∞ Ajuste fino de modelos especializados (BioEconomy-LLM). El desarrollo de un modelo de lenguaje ajustado con datos específicos del dominio de la bioeconomía y

- del aprovechamiento de especies podría mejorar significativamente la precisión y relevancia del contenido generado, reduciendo la dependencia de la ingeniería de prompts como único mecanismo de optimización.
- ∞ Generación Aumentada por Recuperación (RAG) con contenido de Transformar.bio. La integración de un sistema RAG que utilice como base de conocimiento los registros ya curados y publicados en el portal permitiría generar contenido más consistente con el corpus existente y reducir la incidencia de alucinaciones. Como complemento, se sugiere explorar enfoques de ContextAugmented Generation (CAG), en los que la información relevante se incorpora directamente en la ventana de contexto del modelo. En esta línea, resulta particularmente prometedor el desarrollo de esquemas híbridos RAG-CAG, que combinen mecanismos de recuperación dinámica con contexto pre-cargado, aprovechando las ventajas de ambos enfoques: la escalabilidad y actualización del RAG, junto con la simplicidad y control contextual del CAG.
- ∞ Evaluación automatizada mediante LLM-como-juez. La implementación de un sistema de evaluación automatizada, en el que un modelo de lenguaje evalúe la calidad de las oportunidades generadas mediante rúbricas predefinidas, podría complementar la revisión humana y acelerar el proceso de curación. Esta línea aborda directamente la Conclusión 9 del Segundo Reporte sobre la necesidad de infraestructura de validación automatizada.
- ∞ Evolución hacia una arquitectura agéntica. La transición desde el pipeline secuencial actual hacia una arquitectura agéntica -donde múltiples modelos colaboren de manera autónoma, con capacidad de búsqueda, verificación y autocorrección- representa la dirección natural de la evolución del sistema. Esta recomendación, surgida del Segundo Taller, se alinea con las tendencias actuales en el desarrollo de sistemas de inteligencia artificial.

## 8.8 Consideración final

El proyecto RG-T4005 ha demostrado que la inteligencia artificial generativa constituye una herramienta viable y valiosa para identificar oportunidades de aprovechamiento y transformación de la biomasa. El camino recorrido -desde la evaluación experimental de modelos hasta el despliegue de un pipeline operativo integrado con Transformar.bioconfirma que, con las salvaguardas adecuadas, es posible escalar la generación de contenido técnico especializado sin sacrificar los estándares de calidad que exige un portal de referencia para la bioeconomía de la Cuenca Amazónica.

Los resultados obtenidos no solo cumplen con los objetivos planteados en los términos de referencia, sino que también establecen una base técnica y metodológica sobre la cual futuras iteraciones del sistema podrán construirse. La arquitectura modular, el flujo de curación humana y las lecciones aprendidas en la evaluación de modelos constituyen activos que trascienden el alcance temporal del presente contrato y podrán ser aprovechados en fases posteriores del proyecto Transformar.bio.
