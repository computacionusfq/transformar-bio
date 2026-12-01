---
title: "Segundo Reporte de Resultados: Adopción de GenAI en Biomasa"
phase: "2"
type: "docx"
date: "2026-06-09"
original: "no publicado: nombra a personas o trae datos de contacto"
conversion: "docling 2.139.0 (tablas e imágenes)"
redactions: 63
images: 6
images_withheld: 0
selection: "Informe intermedio de la Fase 2: nombra a los evaluadores; se publica la conversión con roles"
generated_by: "scripts/antecedentes/publicar_wp3.py"
---

# Segundo Reporte de Resultados: Adopción de GenAI en Biomasa
![Figura 1: imagen](img/segundoinforme-bid-fase02/fig-01.webp)

|                                                                                                                                                                                       |
|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| SEGUNDO REPORTE DE RESULTADOS  Adopción de GenAI en la Identificación de oportunidades para el aprovechamiento de biomasa en productos de valor  Proceso de selección # RG-T4005-P014 |
| **ENERO 12, 2026**  UNIVERSIDAD SAN FRANCISCO DE QUITO USFQ  Quito, Ecuador                                                                                                           |

![Figura 2: imagen](img/segundoinforme-bid-fase02/fig-02.webp)

![Figura 3: imagen](img/segundoinforme-bid-fase02/fig-03.webp)

![Figura 4: imagen](img/segundoinforme-bid-fase02/fig-04.webp)

![Figura 5: imagen](img/segundoinforme-bid-fase02/fig-05.webp)

## Tabla de contenidos

**Tabla de contenidos	2**

**Presentación	3**

**1.	Recomendaciones y Observaciones Primer Taller de difusión del Proyecto	5**

**2.	Metodología	8**

**3.	Resultados	20**

**4.	Conclusiones	32**

**A.	Anexos	37**

## 

## Presentación

El proyecto *RG-T4005* . ***Adopción de Inteligencia Artificial generativa para la identificación de oportunidades para el aprovechamiento y transformación de biomasa en productos de valor*** liderado por el Banco Interamericano de Desarrollo (BID), a través de la iniciativa Ciencias, Tecnología e Innovación para proteger la biodiversidad de la cuenca amazónica, tiene como objetivo el estudiar el uso de modelos largos de lenguaje (inteligencia artificial generativa) para la extracción de información de utilidad para alimentar el portal *Transformar.bio* , proyecto previamente impulsado por el Banco en el proyecto ( *RG-T3439* ).

En junio de 2024 , la Universidad San Francisco de Quito (USFQ) presentó una propuesta técnica y económica para ejecutar este proyecto, que, tras un proceso de evaluación del Banco, fue aprobada para su implementación a partir de agosto de 2024. Ambas partes suscribieron un contrato de prestación de servicios el 29 de agosto de 2024.

El equipo consultor de la Universidad San Francisco de Quito (USFQ) pone a consideración del Banco el segundo reporte de resultados que refleja las siguientes actividades clave, contenidas en los términos de referencia que se anexan al contrato en curso:

1. Recopilación de Recomendaciones y Observaciones del Primer Taller/Podcast de difusión del Proyecto.
2. Proceso de *Prompt Engineering* para la extracción de Oportunidades Generadas por Inteligencia Artificial Generativa.
3. Resultados Generados.

Este documento es el segundo entregable, de acuerdo con la propuesta técnica aprobada por el Banco, y se centra en el segundo paquete de trabajo: b) Resultado del proceso de validación manual por parte de expertos. La Figura 1 resume las actividades clave de este paquete de trabajo.

![Figura 6: imagen](img/segundoinforme-bid-fase02/fig-06.webp)

Figura 1. Actividades clave del segundo paquete de trabajo del proyecto.

## 1 Recomendaciones y Observaciones Primer Taller de difusión del Proyecto

Como parte de las actividades de difusión y co-diseño metodológico del proyecto, se realizó un primer taller de trabajo en formato webinar tipo *Request for Comments* con la contraparte técnica del Banco. En este espacio se presentó el avance del proyecto y la metodología inicialmente propuesta para el Sprint 2, centrada en la generación automática de oportunidades de aprovechamiento de biomasa mediante modelos de lenguaje y en su posterior validación manual por parte de expertos.

El objetivo del taller fue recoger retroalimentación experta sobre la arquitectura propuesta, las estrategias de prompting y de evaluación, así como la ruta de especialización de los modelos hacia el dominio de la biomasa. Las observaciones recogidas en este espacio dieron lugar a ajustes concretos en el plan de trabajo del Sprint 2, que se describen a continuación.

##### 1.1 Recomendaciones técnicas principales

**Evaluación de las respuestas generadas por los modelos.**

Se identificó la necesidad de complementar la validación manual con mecanismos de evaluación automática sistemáticos. Se recomendó:

- Incorporar métricas de autoevaluación disponibles en plataformas como Hugging Face para medir la utilidad ( *helpfulness* ) de las respuestas generadas.
- Utilizar el propio modelo como evaluador de sus salidas, guiado por rúbricas estructuradas alineadas con las categorías del portal Transformar.bio.
- Emplear el framework Distilabel para construir *pipelines* programáticos y escalables para la generación y evaluación de datos sintéticos con retroalimentación de IA.

**Arquitectura del sistema y estrategia de modelos.**

Se advirtió sobre la fragilidad de los esquemas basados en *one-shot prompting* y en el uso simultáneo de múltiples modelos, tanto por la complejidad operativa como por la dificultad de mantenimiento. En su lugar, se recomendó:

- Consolidar la arquitectura en torno a un único modelo base de alto desempeño, optimizado mediante ajustes cuidadosos del *system prompt* .
- Incorporar técnicas avanzadas de *prompting* , como *Few-Shot* o *Chain of Thought* (CoT), que permitan exponer el razonamiento en etapas intermedias.
- Explorar el uso de DSPy como *framework* para reemplazar *prompts* frágiles por código modular en Python, facilitando la mejora iterativa del comportamiento del modelo.

**Eficiencia, escalabilidad y seguridad.**

Pensando en una eventual puesta en producción —por ejemplo, como asistente conversacional especializado en biomasa— se enfatizó la importancia de considerar desde esta fase aspectos de rendimiento y seguridad:

- Utilizar tecnologías como vLLM para la inferencia eficiente y el despliegue de LLMs (Large Language Models, Modelos de Lenguaje Grandes), dada su capacidad para manejar múltiples arquitecturas de alto rendimiento.
- Emplear LangChain como capa de orquestación de flujos de prompting e integración con otras fuentes de conocimiento.

**Generación de conjuntos de datos y entrenamiento fino.**

Más allá del uso directo de modelos *off-the-shelf* , se recomendó trazar una ruta progresiva de especialización:

- Iniciar con un esquema de Supervised Fine-Tuning (SFT) sobre ejemplos curados y validados manualmente.
- Evaluar la incorporación de técnicas como Direct Preference Optimization (DPO) o Reinforcement Learning with Human Feedback (RLHF) para alinear mejor el modelo con las preferencias de los expertos.
- Considerar la generación de conjuntos de dato *s* sintéticos y el uso de metodologías inspiradas en FineWeb-Edu para evaluar y filtrar la calidad de los datos.
- Revisar implementaciones prácticas de evaluación desarrolladas en iniciativas como Latam-GPT como referencia para el diseño de los experimentos.

**Especialización en el dominio de la biomasa y en el uso de RAG.**

Finalmente, se planteó la conveniencia de avanzar hacia un modelo especializado en biomasa, tomando como referencia experiencias como OceanGPT, entrenado para ciencias oceánicas. En esta línea, se recomendó:

- Diseñar una ruta de especialización progresiva que combine el ajuste fino del modelo con contenidos del dominio de la biomasa.
- Incorporar mecanismos de Retrieval-Augmented Generation (RAG) para mejorar la pertinencia de las respuestas, combinando la generación del LLM con la recuperación de información de Transformar.bio y de otras fuentes externas de alta calidad.

##### 1.2 Ajustes al plan original del Sprint 2

Las recomendaciones del taller no alteraron el objetivo central del Sprint 2 —validar y depurar las oportunidades generadas por IA para su incorporación al portal Transformar.bio— ni las actividades de la Figura 1, pero sí motivaron ajustes relevantes en la metodología y en la hoja de ruta técnica. En particular, se modifican y amplían las siguientes secciones del plan original:

**Arquitectura de modelos:**

- **Antes:** la arquitectura contemplaba el uso comparativo de múltiples modelos y esquemas de *prompting* , principalmente de tipo *zero-shot,* para generar oportunidades.
- **Después del taller:** se redefine la estrategia en torno a:
    - la consolidación en un modelo base principal (OpenAI/GPT), que se optimiza mediante refinamiento del *system prompt* y técnicas como few-shot o CoT, y
    - La revisión iterativa de los *prompts* como código reutilizable.

**Estrategia de** ***prompting*** **(subsección de diseño experimental):**

- **Antes:** la estrategia de *prompting* contemplaba el uso *zero-shot* para generar oportunidades.
- **Después del taller:** se redefine la estrategia en torno a:
    - tres rondas de *prompt engineering* y refinación de expertos:
        1. **Primera ronda – Establecimiento de la línea base (baseline): Se utilizó zero-shot prompting con el modelo base OpenAI GPT-4o para generar las oportunidades iniciales. Estas respuestas fueron evaluadas por expertos con el fin de identificar problemas de calidad, ambigüedades y, especialmente, alucinaciones en las referencias, lo que permitió refinar los prompts y definir los principales desafíos metodológicos del proceso.**
        2. **Segunda ronda – Comparación de modelos: A partir de los problemas detectados en la primera ronda, se compararon dos modelos con capacidades distintas: OpenAI O3 (razonamiento) y Perplexity Sonar (acceso a información actualizada), utilizando prompts refinados. La evaluación experta se centró en analizar las diferencias en el razonamiento, la actualidad de la información y la calidad de las referencias, con el objetivo de entender cómo el tipo de modelo influye en los resultados.**
        3. **Tercera ronda – Evaluación del impacto del few-shot prompting: Sobre la base de los aprendizajes previos, se incorporó few-shot prompting mediante ejemplos validados de alta calidad y se repitió la comparación entre OpenAI O3 y Perplexity Sonar. Esta ronda permitió evaluar cómo la inclusión de ejemplos afecta el desempeño de cada modelo y evidenciar la interacción entre la arquitectura del modelo y la estrategia de prompting.**

En el plan actualizado, el uso de CoT como técnica de prompting queda descartado (directamente) por el uso de modelos de razonamiento (OpenAI/O3), que se caracterizan por planificar pasos intermedios, descomponer tareas, verificar resultados y utilizar herramientas.

Vale recordar que la estrategia inicial de dividir los prompts de generación de información para Transformar.bio ya engloba un plan secuencial que divide toda la información requerida por el portal en 18 prompts.

El resto de las sugerencias anotadas como resultado del taller será incluido como parte de las recomendaciones al cierre del Sprint 3.

En resumen, el primer taller de difusión ha permitido refinar la metodología del Sprint 2, pasando de un enfoque centrado exclusivamente en el uso de múltiples modelos a una estrategia más focalizada y robusta. El plan actualizado prioriza la consolidación de un modelo base optimizado mediante múltiples etapas iterativas de refinación de *prompts* y distintas estrategias de *prompting* . Estas modificaciones fortalecen la coherencia técnica del proyecto y preparan el terreno para los siguientes paquetes de trabajo.

## 2 Metodología

- A. **estrategias de prompting**
##### A.1 Zero-shot Prompting

##### El Zero-Shot Prompting es la técnica más básica y fundamental de ingeniería de prompts, en la que el modelo de lenguaje responde a una instrucción o pregunta utilizando únicamente su conocimiento previo, sin recibir ningún ejemplo específico de la tarea a realizar. En términos prácticos, esto equivale a pedirle al modelo que realice una tarea sin mostrarle ningún ejemplo previo; por ejemplo, una instrucción como “propón una oportunidad de negocio basada en biomasa de cacao” obliga al modelo a inferir tanto el contenido como el formato de la respuesta exclusivamente a partir de la formulación de la instrucción y de los patrones aprendidos durante su entrenamiento, haciendo uso de su capacidad de generalización.

##### Fundamentos del Zero-Shot Prompting

El Zero-Shot Prompting se fundamenta en las capacidades de transferencia de conocimiento y  de generalización de los LLMs. Durante su fase de preentrenamiento, estos modelos han sido expuestos a vastos volúmenes de texto que cubren múltiples dominios y tareas, lo que les permite:

1. Comprender instrucciones en lenguaje natural: Los LLMs pueden interpretar solicitudes expresadas de forma conversacional sin necesidad de un formato específico.
2. Generalizar a tareas no vistas: Aunque el modelo no haya sido entrenado explícitamente para una tarea particular, puede realizar inferencias razonables a partir de patrones similares aprendidos.
3. Responder sin ejemplos: A diferencia de las técnicas supervisadas tradicionales, que requieren ejemplos de entrenamiento, Zero-Shot permite obtener respuestas inmediatas.
4. Adaptar formato y estilo: Los modelos modernos pueden ajustar su salida según claves contextuales en la instrucción (p. ej., “responde en formato JSON”, “sé conciso”).

El concepto de Zero-Shot Learning fue popularizado en visión por computadora (Lampert et al., 2009), pero su aplicación a modelos de lenguaje se consolidó con la llegada de LLMs a gran escala:

- Radford et al. (2019) - GPT-2: demostró que modelos suficientemente grandes podían realizar tareas de lenguaje natural sin fine-tuning específico.
- Brown et al. (2020) — GPT-3: establecieron que el Zero-Shot performance mejora dramáticamente con el tamaño del modelo (scaling laws), alcanzando capacidades competitivas en múltiples tareas.
- Wei et al. (2021) - Finetuned Language Models Are Zero-Shot Learners (FLAN): Mostró que el instruction tuning mejora significativamente las capacidades zero-shot.

##### Ventajas del Zero-Shot Prompting

1. Eficiencia de tokens **:** Consume mínima cantidad de tokens al no incluir ejemplos, reduciendo costos operativos significativamente.
2. Velocidad de implementación **:** No requiere la curación de ejemplos de alta calidad, lo que permite una iteración rápida.
3. Flexibilidad: Fácil de adaptar a nuevas tareas simplemente reformulando la instrucción.
4. Escalabilidad: Ideal para generación masiva donde el costo por consulta es crítico.
5. Menor sesgo por ejemplos: Al no proporcionar ejemplos, se reduce el riesgo de que el modelo se “ancle” a patrones específicos que pueden no ser representativos.

##### Limitaciones del Zero-Shot Prompting

1. Calidad variable: Sin ejemplos que establezcan un estándar, la calidad de las respuestas puede resultar inconsistente, especialmente en tareas especializadas.
2. Interpretación ambigua: El modelo puede malinterpretar la instrucción si esta no es lo suficientemente explícita, lo que puede generar respuestas que no cumplen exactamente con lo esperado.
3. Falta de formato específico: Aunque se puede solicitar un formato (p. ej., JSON), el modelo puede no respetarlo de forma consistente sin ejemplos que lo demuestren.
4. Limitado en tareas complejas: Para tareas que requieren razonamiento multipaso o estructuras de salida complejas, Zero-Shot tiende a tener un desempeño menor que One-Shot o Few-Shot.
5. Dependencia del entrenamiento previo: El desempeño está limitado por qué tan bien está representado el dominio específico en los datos de entrenamiento del modelo.

##### Investigación Reciente en Zero-Shot

El campo de Zero-Shot prompting ha evolucionado significativamente:

Zero-Shot Chain of Thought (Kojima et al., 2022): Simplemente agregar “Let's think step by step” al final de un prompt zero-shot mejora significativamente el desempeño en tareas de razonamiento, sin necesidad de ejemplos.

Instruction Tuning: Modelos como FLAN-T5, InstructGPT y Claude han sido entrenados específicamente para seguir instrucciones, lo que mejora drásticamente sus capacidades zero-shot.

Prompt Engineering Automático: Investigaciones recientes (Zhou et al., 2023) proponen optimizar automáticamente los prompts zero-shot mediante algoritmos de búsqueda, eliminando la necesidad de ingeniería manual.

##### A.2 One-shot Prompting

El One-Shot Prompting es una técnica de ingeniería de prompts en la que se proporciona al modelo de lenguaje una instrucción junto con un único ejemplo antes de solicitar la generación de la respuesta deseada. A diferencia del Zero-Shot Prompting, en el que el modelo responde únicamente con base en su conocimiento previo, el One-Shot introduce un ejemplo concreto que orienta al modelo sobre el tipo, el formato o el nivel de detalle esperado en la respuesta. En términos prácticos, esto equivale a mostrarle al modelo una sola respuesta de referencia; por ejemplo, después de presentar una oportunidad de negocio basada en biomasa de café como ejemplo, se le puede solicitar “propón una oportunidad de negocio basada en biomasa de cacao”, permitiendo que el modelo utilice ese único caso previo como guía para estructurar y formular su respuesta.

##### Fundamentos del One-Shot Prompting

El One-Shot Prompting se basa en la capacidad de los modelos de lenguaje grande (LLMs) para generalizar a partir de un único ejemplo. Esta técnica es particularmente útil cuando:

1. El formato de salida es específico: por ejemplo, cuando se requiere que la respuesta siga una estructura JSON particular o un formato de tabla.
2. La tarea requiere claridad contextual: un ejemplo ayuda al modelo a comprender exactamente qué se espera en términos de profundidad, detalle y estilo de la respuesta.
3. Se busca eficiencia: En comparación con el Few-Shot (que requiere múltiples ejemplos), el One-Shot es más eficiente en términos de tokens consumidos, lo que reduce los costos operativos.

##### A.3 Few-shot Prompting

El Few-Shot Prompting (o aprendizaje con pocos ejemplos) es una técnica avanzada de ingeniería de prompts en la que se proporcionan al modelo de lenguaje múltiples ejemplos (típicamente entre 2 y 5) que ilustran la tarea deseada antes de solicitar la generación de nueva información. A diferencia del Zero-Shot y del One-Shot Prompting, esta estrategia permite al modelo inferir patrones, formatos y niveles de calidad esperados a partir de varios casos concretos. En términos prácticos, esto equivale a mostrarle al modelo varias respuestas de referencia; por ejemplo, tras presentarle dos o tres oportunidades de negocio bien formuladas basadas en distintas biomasas (como café, arroz o bambú), se le puede solicitar “propón una oportunidad de negocio basada en biomasa de cacao”, de modo que el modelo utilice esos ejemplos previos para replicar la estructura, el nivel de detalle y el estándar de calidad observado.

##### Fundamentos del Few-Shot Prompting

Los modelos grandes de lenguaje demuestran una capacidad notable de aprendizaje en contexto *(in-context learning)* , lo que significa que pueden identificar patrones y reglas implícitas a partir de ejemplos sin necesidad de reentrenamiento. El Few-Shot Prompting aprovecha esta capacidad mediante:

1. Ejemplos diversos: proporcionar casos que cubran diferentes escenarios o variaciones de la tarea.
2. Patrones implícitos: Los modelos infieren reglas no explícitas observando consistencias entre ejemplos (p. ej., formato, nivel de detalle, estilo de redacción).
3. Calibración de calidad: Los ejemplos establecen un estándar de calidad que el modelo intenta igualar o superar.
4. Reducción de ambigüedad: Múltiples ejemplos clarifican expectativas que podrían resultar ambiguas en las instrucciones verbales.

El Few-Shot Learning en LLMs se fundamenta en investigaciones como:

- Brown et al. (2020) – “Language Models are Few-Shot Learners”: demostraron que GPT-3 puede realizar tareas complejas con solo 2-3 ejemplos, sin necesidad de fine-tuning.
- Min et al. (2022) – “Rethinking the Role of Demonstrations”: Encontraron que la calidad y representatividad de los ejemplos son más importantes que su cantidad.
- Wei et al. (2022) – “Chain-of-Thought Prompting”: Mostraron que combinar el Few-Shot con el razonamiento explícito mejora significativamente el desempeño en tareas complejas.

##### A.4 Chain of Thought (CoT)

El Chain of Thought Prompting (Prompting con Cadena de Pensamiento, CoT) es una técnica avanzada de ingeniería de prompts que instruye explícitamente al modelo de lenguaje a generar pasos de razonamiento intermedios antes de producir la respuesta final. A diferencia de técnicas como Zero-Shot o Few-Shot, que se centran principalmente en establecer formatos y estándares de salida a partir de ejemplos (o de su ausencia), el CoT se centra en hacer explícito el proceso de razonamiento del modelo. En términos prácticos, esto se logra incorporando en el prompt una instrucción explícita para razonar paso a paso; por ejemplo, una instrucción como “analiza la viabilidad de transformar residuos de caña de azúcar en bioetanol y explica tu razonamiento paso a paso antes de dar la conclusión final” induce al modelo a descomponer el problema en etapas intermedias (disponibilidad de biomasa, proceso de transformación, escalabilidad técnica y económica) antes de presentar la respuesta final.

##### Fundamentos del Chain of Thought Prompting

La técnica Chain of Thought se fundamenta en la observación de que los modelos de lenguaje grandes pueden imitar el proceso lógico humano al descomponer un problema complejo en subproblemas más simples y resolver cada uno de ellos secuencialmente. En lugar de generar una respuesta inmediata, CoT instruye al modelo a “pensar en voz alta”, produciendo una traza de razonamiento en lenguaje natural que sirve como un scratchpad (bloc de notas mental) para asignar más recursos computacionales a problemas que requieren múltiples pasos. Los elementos clave de CoT son:

1. Descomposición de problemas: división de tareas complejas en pasos manejables.
2. Razonamiento explícito: verbalización de inferencias y de decisiones intermedias.
3. Verificación interna: comprobación de la coherencia lógica en cada etapa.
4. Respuesta fundamentada: conclusión basada en el razonamiento previo.

El Chain of Thought Prompting fue formalizado y popularizado por investigaciones recientes que demuestran su efectividad en tareas de razonamiento complejo:

- Wei et al. (2022) – “Chain-of-Thought Prompting Elicits Reasoning in Large Language Models”: Este trabajo seminal demostró que proporcionar ejemplos de razonamiento paso a paso (few-shot CoT) mejora dramáticamente el desempeño de LLMs en tareas de razonamiento aritmético, de sentido común y simbólico, especialmente en modelos con suficientes parámetros (mayor a 100B).
- Kojima et al. (2022) – “Large Language Models are Zero-Shot Reasoners”: Demostraron que CoT puede ser implementado de dos formas:
    - Few-Shot CoT: Proporcionar 2-5 ejemplos con razonamiento explícito.
    - Zero-Shot CoT: Agregar instrucciones que soliciten razonamiento explícito.
- Yao et al. (2023) – “Tree of Thoughts (ToT)”: Extendieron CoT al permitir que el modelo explorara múltiples ramas de razonamiento simultáneamente, evaluando y podando los caminos menos prometedores, similar a los algoritmos de búsqueda en árboles.
- Trivedi et al. (2022) – “Interleaving Retrieval with Chain-of-Thought (IRCoT)”: Demostraron que combinar CoT con recuperación de información externa (RAG) en ciclos iterativos mejora significativamente la precisión en tareas de pregunta-respuesta multisalto, reduciendo alucinaciones al verificar cada paso con hechos externos.

##### A.5 Reasoning Models

Los Reasoning Models (Modelos de Razonamiento) representan una nueva generación de modelos de lenguaje grandes, diseñados específicamente para realizar tareas que requieren planificación, razonamiento lógico complejo y verificación de resultados. A diferencia de los modelos de lenguaje tradicionales, que generan respuestas de manera directa y secuencial, estos modelos implementan procesos de razonamiento estructurados que emulan el pensamiento humano paso a paso.

En términos prácticos, ante una instrucción compleja —por ejemplo, “evalúa la viabilidad técnica y económica de transformar residuos de caña de azúcar en bioetanol”— el modelo descompone internamente el problema en subtareas (disponibilidad de biomasa, proceso de transformación, escalabilidad técnica y económica, y contexto de mercado), evalúa la coherencia entre estos elementos y genera una respuesta final integrada, sin requerir que el prompt solicite explícitamente el razonamiento paso a paso.

Estos modelos implementan internamente mecanismos de razonamiento análogos al Chain of Thought (CoT) de forma automática. A diferencia del CoT tradicional, en el que el razonamiento intermedio es inducido explícitamente mediante instrucciones en el prompt (por ejemplo, “razona paso a paso”) y suele hacerse visible en la salida, en los Reasoning Models los “pensamientos” intermedios se generan y utilizan de forma interna, no son expuestos al usuario, y sirven únicamente para guiar la construcción de una respuesta final más coherente, consistente y verificada.

##### Arquitectura y Funcionamiento

Los Reasoning Models incorporan capacidades avanzadas que los distinguen de generaciones anteriores de LLMs:

1. Planificación de tareas: Descomponen problemas complejos en subtareas manejables antes de generar respuestas.
2. Verificación interna: evalúan la coherencia y la veracidad de sus propias respuestas antes de presentarlas.
3. Razonamiento iterativo: Refinan las respuestas mediante múltiples pasadas internas de análisis.
4. Uso de herramientas: Pueden invocar recursos externos (calculadoras, APIs, bases de datos) cuando sea necesario para verificar información.
5. Meta-cognición: Evalúan su propia certeza y señalan cuándo carecen de información suficiente.

##### Modelos Representativos

OpenAI O-Series (O1, O3)

La serie “O” de OpenAI representa la primera generación comercial de Reasoning Models a gran escala. Características principales:

- O1 (Octubre 2024): Primera versión pública con capacidades de razonamiento mejoradas en matemáticas, programación y análisis lógico.
- O3 (Diciembre 2024): Versión mejorada con mayor capacidad de razonamiento y verificación, utilizada en este proyecto durante la Ronda 2.

- B. **EXPERIMENTOS**

Esta sección describe el diseño experimental implementado para evaluar la efectividad de diferentes estrategias de *prompt engineering* y de modelos de lenguaje en la generación de oportunidades de transformación de biomasa. El proceso se estructuró en tres rondas iterativas, cada una incorporando los aprendizajes de la anterior para refinar tanto los *prompts* como los criterios de evaluación.

El objetivo de los experimentos fue evaluar comparativamente la calidad de información generada por modelos de lenguaje grandes ( *LLMs* ) para alimentar el portal *Transformar.bio* , utilizando diferentes estrategias de *prompt engineering* , con el fin de identificar:

1. El modelo o la combinación de modelos más efectivos para cada sección de información.
2. La estrategia de *prompting* óptima ( *Zero-Shot* vs. *Few-Shot* ).
3. Las limitaciones y áreas de mejora en la generación automatizada.
4. La viabilidad de escalar el proceso a cientos de transformaciones de biomasa.

##### Variables del Experimento

Variables Independientes:

- Modelo de LLM **:** GPT-4o, OpenAI O3, Perplexity.
- Estrategia de *prompting* : *Zero-Shot* Estructurado (18 *prompts* jerárquicos), *Few-Shot* (con 2-3 ejemplos).
- Tipo de biomasa **:** *Myrciaria dubia* ( *camu-camu* ), *Oryza sativa* (arroz), *Saccharum officinarum* (caña de azúcar).
- Ronda de refinamiento **:** 1, 2, 3.

Variables Dependientes:

- Calidad total: puntuación de 0 a 36 basada en la rúbrica de expertos.
- Calidad por sección: 6 secciones evaluadas de forma independiente.
- Calidad por criterio: 13 criterios específicos de evaluación.
- Métricas específicas: legibilidad, validez, veracidad, actualidad, escalabilidad, sostenibilidad, potencial de mercado.

Variables de Control:

- Evaluadores: 3 expertos, consistentes en todas las rondas.
- Rúbrica de evaluación: formulario estandarizado de 13 preguntas.
- Información de entrada: mismos tipos de biomasa en todas las rondas para mayor comparabilidad.

##### 

##### B.1 Ronda 1
#### 
#### B.1.1 Objetivos de la Ronda 1
La Ronda 1 tuvo como objetivo establecer una línea base de desempeño utilizando el modelo GPT-4o (entonces el más avanzado de OpenAI) con una estrategia de Zero-Shot Estructurado con una secuencia de 18 prompts jerárquicos. Los objetivos específicos fueron:
    1. Evaluar la capacidad básica de un LLM avanzado para generar información estructurada sobre la transformación de biomasa.
    2. Identificar las fortalezas y debilidades iniciales en las seis secciones de información.
    3. Detectar patrones de error comunes (alucinaciones, información incompleta, inconsistencias).
    4. Establecer métricas cuantitativas de referencia para la comparación en rondas posteriores.
#### 
#### B.1.2 Metodología Ronda 1
##### 
##### Selección de Biomasas
Se seleccionaron tres tipos de biomasa representativas de diferentes categorías y niveles de documentación:
    1. *Saccharum officinarum* (Caña de azúcar)
        - Categoría: Biomasa agrícola industrial.
        - Justificación: Alta disponibilidad de literatura, múltiples transformaciones conocidas.
        - Nivel de documentación: Alto.
    2. *Oryza sativa* (Arroz)
        - Categoría: Biomasa agrícola con residuos abundantes.
        - Justificación: Importancia regional (cascarilla de arroz como residuo).
        - Nivel de documentación: Medio-Alto.
    3. *Myrciaria dubia* (Camu-camu)
        - Categoría: Biomasa forestal amazónica.
        - Justificación: Relevancia para biodiversidad amazónica, documentación más limitada.
        - Nivel de documentación: Medio.
Criterio de selección: Biomasas con distintos niveles de documentación científica permitirían evaluar cómo el modelo maneja información abundante vs. moderada.
##### 
##### Configuración del Modelo
    - Modelo: GPT-4o (versión: gpt-4o-2024-08-06).
    - Temperatura: 0.7 (equilibrio entre creatividad y determinismo).
    - Tokens máximos salida: 4096 por *prompt* individual.
    - Top-p: 0.9 (Controla cuán conservadora o variada puede ser la respuesta del modelo. Un valor de 0.9 permite respuestas naturales y bien formadas, sin introducir ruido innecesario).
    - Estrategia: Zero-Shot Estructurado (18 prompts jerárquicos, sin ejemplos)
##### 
##### Arquitectura de Prompts (Ronda 1)
La Ronda 1 NO utiliza un solo prompt con un ejemplo (One-Shot), sino una secuencia programática de 18 prompts especializados, ejecutados jerárquicamente, en la que cada prompt genera una sección específica y las salidas alimentan el contexto de los prompts posteriores. NO se proporcionan ejemplos en ningún prompt (Zero-Shot puro). El primer informe incluye la secuencia de prompts y su contenido.
#### B.1.3 Proceso de Evaluación por Expertos
##### 
##### Perfil de los Evaluadores
Experto 01: - Formación: PhD en Química - Experiencia: 12 años en bioeconomía circular - Enfoque: Propositivo, orientado a la mejora de prompts.
Experto 02: - Formación: PhD en Ingeniería Química - Experiencia: más de 20 años en procesos de transformación biomásica - Enfoque: Rigurosidad técnica y validación de fuentes.
Experto 03: - Formación: PhD en Ingeniería Química - Experiencia: 12 años en proyectos de bioeconomía - Enfoque: Balance entre calidad técnica y usabilidad práctica
Experto 03: - Formación: PhD en Ingeniería de Materiales y Procesos Sustentables - Experiencia: 5 años en evaluación de proyectos de bioeconomía - Enfoque: Balance entre calidad técnica y usabilidad práctica.
##### 
##### Instrumento de Evaluación
Se utilizó una rúbrica estructurada con 6 secciones y 13 criterios específicos, cada uno evaluado en escala 0-1 (con posibilidad de puntuaciones intermedias 0.25, 0.5, 0.75 según el criterio de cada  Experto). Esta rúbrica fue presentada en el primer informe, en resumen evalúa:
Sección 1: Basic Information
- ¿Los datos ingresados son legibles?
- ¿Los datos ingresados son válidos?
- ¿La información es veraz?
- ¿La información está actualizada? (≤3 años)
Sección 2: Transformation Process
- ¿La biomasa es abundante en América Latina y el Caribe?
- ¿El proceso de transformación está disponible?
- ¿El TRL es ≥ 3?
Sección 3: Scalability
- ¿Se describe el potencial de escalabilidad?
- ¿Se identifican barreras para el escalamiento?
Sección 4: Sustainable Development
- ¿El proceso contribuye a la economía circular?
- ¿Contribuye a ≥2 ODSs?
- ¿Cuida/conserva el planeta?
Sección 5: Market Potential
- ¿El proceso tiene valor comercial?
- ¿El mercado es poco explorado o potencial?
Sección 6: Other Considerations
- ¿Aporta a la sociedad?
- ¿Participación de comunidades indígenas?
##### 
##### Protocolo de Evaluación
    1. Evaluación independiente: Cada experto recibió las generaciones sin conocer las evaluaciones de los demás.
    2. Tiempo asignado: 60 minutos por evaluación.
    3. Retroalimentación cualitativa: Además de los puntajes, los expertos proporcionaron comentarios escritos sobre fortalezas y debilidades.
    4. Sin comunicación interevaluadores: Para prevenir sesgos, no hubo discusión entre expertos durante la evaluación.
##### 
##### B.2 Ronda 2
#### 
#### B.2.1 Objetivos de la Ronda 2
Basándose en los aprendizajes de la Ronda 1, la Ronda 2 tuvo objetivos más específicos:
    1. Comparar modelos: Evaluar OpenAI O3 (Reasoning Model) vs. Perplexity (modelo con acceso web).
    2. Reducir alucinaciones: Mejorar validez de referencias mediante el uso de modelos especializados y prompts más específicos.
    3. Incrementar datos cuantitativos: Prompts que soliciten cifras específicas con fuentes.
    4. Mejorar análisis de escalabilidad: instrucciones más detalladas sobre qué aspectos analizar.
#### B.2.2 Modificaciones Metodológicas
##### 
##### Selección de Modelos
OpenAI O3
    - Justificación: Capacidades de razonamiento avanzado para análisis multi-dimensional (escalabilidad).
    - Hipótesis: Mejor consistencia lógica entre secciones.
    - Trade-off aceptado: Mayor costo (+15%) y latencia (+80%).
Perplexity Sonar
    - Justificación: Acceso en tiempo real a la web para referencias actualizadas.
    - Hipótesis: Mejor desempeño en la actualidad de información y referencias verificables.
    - Trade-off aceptado: Menor capacidad de razonamiento complejo.
##### Refinamiento de Prompts
Los prompts refinados se incluyen en el Anexo 2.
#### B.2.3 Diseño Experimental Ronda 2
Matriz experimental:
- Se utilizaron 2 modelos (OpenAI O3, Perplexity).
- Se generaron las mismas 3 biomasas que en la ronda 1.
- Participaron 3 evaluadores.
- En total se realizaron 18 evaluaciones (2 × 3 × 3).
Procedimiento:
    1. Generación en paralelo: Ambos modelos generaron información para las 3 biomasas.
    2. No anonimización: Las evaluaciones se presentaron a expertos identificando el modelo.
    3. Registro de logs: tiempo de generación y respuestas de cada modelo se guardaron para análisis de errores del proceso de generación.
##### 
##### B.3 Ronda 3
#### B.3.1 Objetivos de la Ronda 3
La Ronda 3 representó la culminación del proceso iterativo de refinamiento, con objetivos específicos:
    1. Evaluar Few-Shot: Determinar si proporcionar múltiples ejemplos mejora la calidad de forma significativa.
    2. Interacción modelo-estrategia: Identificar si algún modelo se beneficia más de la estrategia de Few-Shot.
    3. Optimizar el costo-beneficio: evaluar si la mejora justifica el costo adicional.
    4. Preparar la recomendación final: definir la configuración óptima para la producción a escala.
#### 
##### Diseño y Refinamiento de Prompts
Los prompts refinados se incluyen en el Anexo 3.
#### B.3.2 Diseño Experimental Ronda 3
Matriz experimental:
- Se utilizaron los mismos 2 modelos (OpenAI O3 y Perplexity) con Few-Shot en las rondas 1 y 2.
- Se generaron las mismas 3 biomasas que en las rondas 1 y 2.
- Participaron 3 evaluadores.
- En total se realizaron 18 evaluaciones (2 × 3 × 3).

## 3 Resultados

- A. **RESULTADOS RONDA 1**

La Ronda 1 estableció la línea base de desempeño del proyecto, evaluando la capacidad de GPT-4o (el modelo más avanzado de OpenAI en agosto de 2024) para generar información estructurada sobre transformaciones de biomasa mediante Zero-Shot Estructurado (una secuencia de 18 prompts jerárquicos sin ejemplos). Esta ronda fue fundamental para identificar fortalezas, debilidades y áreas de mejora que informaron las modificaciones metodológicas en rondas posteriores.

#### A.1 Resultados Cuantitativos Generales

##### Estadísticas Descriptivas por Experto

Tabla A.1.1: Desempeño General por Experto (Ronda 1)

| Experto          | Promedio /36 (%)   |   Desv. Est. |   Mínimo |   Máximo | Interpretación                                |
|------------------|--------------------|--------------|----------|----------|-----------------------------------------------|
| Experto 01       | 32.67 (90.8 %)     |         2.31 |       30 |       34 | Evaluador generoso, enfoque propositivo       |
| Experto 02       | 20.67 (57.4 %)     |         1.13 |       20 |       22 | Evaluador estricto, enfoque crítico-analítico |
| Experto 03       | 26.33 (73.1 %)     |         2.52 |       24 |       29 | Evaluador intermedio, balance pragmático      |
| PROMEDIO GENERAL | 26.56 (73.8 %)     |         5.50 |       20 |       34 | 73.8% de calidad                              |

Observación:

Existe una alta variabilidad interevaluadores entre el evaluador más generoso y el más estricto, con un rango de 33.3%. Esta alta variabilidad sugiere que:

1. Los criterios de evaluación se interpretan de manera muy diferente entre los expertos.
2. La rúbrica inicial carece de especificidad suficiente para guiar evaluaciones consistentes.
3. El sesgo del evaluador puede tener un impacto mayor que las diferencias entre modelos.

##### Estadísticas Descriptivas por Biomasa

Tabla A.1.2: Desempeño por Tipo de Biomasa (Ronda 1, promedio de 3 evaluadores)

| Biomasa                 | Promedio /36 (%)   |   Desv. Est. |   Mín |   Máx | Interpretación                           |
|-------------------------|--------------------|--------------|-------|-------|------------------------------------------|
| *Saccharum officinarum* | 28.33 (78.7%)      |         6.03 |    22 |    34 | Mejor desempeño (bien documentada)       |
| *Oryza sativa*          | 26.67 (74.1%)      |         7.02 |    20 |    34 | Desempeño medio (aplicaciones conocidas) |
| *Myrciaria dubia*       | 24.67 (68.5%)      |         5.03 |    20 |    30 | Menor desempeño (documentación limitada) |

Interpretación por biomasa:

1. *Saccharum officinarum* (Caña de azúcar): Promedio más alto (28.33/36, 78.7%)
    - Biomasa agroindustrial ampliamente documentada en la literatura científica.
    - GPT-4o dispone de abundante información en sus datos de entrenamiento.
    - Múltiples transformaciones bien establecidas: bioetanol, bioplásticos y biogás.
    - Factor crítico: A mayor disponibilidad de información, mejora el desempeño del modelo.
2. *Oryza sativa* (Arroz): Desempeño medio (26.67/36, 74.1%)
    - Los residuos de arroz (cascarilla) tienen aplicaciones bien estudiadas.
    - Literatura científica abundante sobre biochar, sílice, combustión.
    - Desempeño intermedio entre las tres biomasas evaluadas.
3. *Myrciaria dubia* (Camu-camu): Menor desempeño (24.67/36, 68.5%)
    - Especie amazónica con documentación científica más limitada y dispersa.
    - Menor representación en los datasets de entrenamiento de GPT-4o.
    - Transformaciones menos estandarizadas (investigación emergente).
    - Brecha de 3.7 puntos (-10.2%) versus el promedio de caña de azúcar.

#### A.2 Análisis por Sección

Tabla A.2.1: Desempeño Promedio por Sección (Ronda 1)

| Sección                 |   Puntaje Máx. |   Promedio R1 | % de Máximo   | Ranking   |
|-------------------------|----------------|---------------|---------------|-----------|
| Other Considerations    |              7 |          5.11 | 73.0%         | 1°        |
| Sustainable Development |              7 |          5.00 | 71.4%         | 2°        |
| Transformation Process  |              7 |          4.67 | 66.7%         | 3°        |
| Market Potential        |              7 |          4.56 | 65.1%         | 4°        |
| Basic Information       |              7 |          4.33 | 61.9%         | 5°        |
| Scalability             |              5 |          2.89 | 57.8%         | 6°        |

#### 

#### A.3 Análisis por Criterios de Evaluación

Tabla A.3.1: Desempeño por Criterio Específico (Ronda 1, promedio de 3 evaluadores)

| Criterio                   |   Puntaje Máx. |   R1 Promedio | %     |
|----------------------------|----------------|---------------|-------|
| ¿Los datos son legibles?   |              6 |          5.56 | 92.6% |
| ¿Economía circular?        |              3 |          2.89 | 96.3% |
| ¿Valor comercial?          |              1 |          1.00 | 100%  |
| ¿Biomasa abundante en ALC? |              2 |          1.67 | 83.3% |
| ¿Proceso disponible?       |              1 |          0.89 | 88.9% |
| ¿TRL ≥ 3?                  |              1 |          0.89 | 88.9% |
| ¿Contribuye a ≥2 ODSs?     |              1 |          1.00 | 100%  |
| ¿Cuida el planeta?         |              2 |          1.56 | 77.8% |
| ¿Los datos son válidos?    |              6 |          3.56 | 59.3% |
| ¿Información actualizada?  |              4 |          2.56 | 63.9% |
| ¿Mercado potencial?        |              2 |          1.89 | 83.3% |
| ¿Aporta a la sociedad?     |              1 |          0.89 | 88.9% |
| ¿Información veraz?        |              6 |          2.22 | 37.0% |

Análisis de criterios destacados:

##### Criterios con MEJOR desempeño (&gt;90%):

1. Legibilidad (92.6%): GPT-4o genera texto claro, bien estructurado y comprensible.
2. Economía circular (96.3%): Excelente comprensión de los conceptos residuo y valor.
3. Valor comercial (100%): Todas las transformaciones tienen un valor comercial identificado.
4. ODS (100 %): Mapeo perfecto a los Objetivos de Desarrollo Sostenible.

Interpretación: GPT-4o sobresale en los criterios conceptuales y estructurales.

##### Criterios con PEOR desempeño (&lt;70%):

1. Veracidad de información (37.0%):
    - Causa principal: Alucinaciones en referencias bibliográficas (DOI falsos).
    - El experto 02 penalizó severamente este criterio (promedio 0/6).
    - Datos cuantitativos sin fuentes verificables.
2. Validez de los datos (59.3%):
    - Al igual que el numeral anterior, debido a alucinaciones en las referencias bibliográficas y a la falta de fuentes verificables.
3. Información actualizada (63.9%):
    - Fuentes verificadas con más de 10 años de antigüedad.

Interpretación: GPT-4o tiene dificultades con criterios que requieren datos verificables y específicos.

#### A.4 Análisis Cualitativo de Evaluaciones por Expertos

La Ronda 1 reveló diferencias fundamentales de criterio entre evaluadores sobre qué constituye información de calidad aceptable. Este análisis cualitativo es crítico para comprender la alta variabilidad entre evaluadores.

##### Perfil de Evaluación del Experto 01

Filosofía: Propositiva, orientada a la mejora continua.

Características de evaluación:

- Tolerante con evidencia limitada **:** acepta afirmaciones plausibles aunque carezcan de citas específicas.
- Enfoque en el potencial: valora identificar oportunidades, incluso si faltan detalles.
- Feedback constructivo: comentarios amplios con ejemplos concretos de cómo mejorar.
- Uso completo de la escala: utiliza todo el rango de puntajes (0-6).

Cita representativa:

"La información sobre bioetanol de caña es técnicamente correcta y bien estructurada. Aunque las referencias podrían ser más específicas (sugiero agregar rangos de costos actualizados de Bloomberg o UNICA), la transformación está bien identificada y es relevante para ALC. Recomiendo refinar el prompt para solicitar fuentes específicas de mercado." — Experto 01, evaluación de Saccharum officinarum.

##### Perfil de Evaluación del Experto 02

Filosofía: Crítico-analítico, estándar académico riguroso.

Características de evaluación:

- Rigurosidad extrema: Requiere evidencia documental verificable para cada afirmación.
- Penalización severa: Puntaje de 0 cuando faltan referencias o datos.
- Validación sistemática: Verificó manualmente DOIs y encontró la mayoría de las referencias falsas.
- Sin concesiones: No otorga "beneficio de la duda" por información plausible pero no citada.

Cita representativa:

"DOI 10.1016/j.biortech.2023.128956 EXISTE. He verificado en CrossRef y el artículo no corresponde a ninguna de las biomasas en estudio. Puntaje: 0/6 en veracidad. La información puede ser correcta conceptualmente, pero sin referencias verificables no cumple estándares científicos mínimos." — Experto 02, evaluación de referencias de Oryza sativa.

##### Perfil de Evaluación del Experto 03

Filosofía: Pragmático, balance entre calidad y usabilidad.

Características de evaluación:

- Puntajes intermedios: Usa fracciones (0.25, 0.5, 0.75) para matizar evaluación
- Valora claridad: Premia información legible y bien estructurada, aunque falten detalles
- Penaliza fabricación: Descuenta puntos por referencias falsas, pero no anula completamente
- Contexto de uso: Considera si la información es útil para Transformar.bio, no solo si es perfecta

Cita representativa:

"La información sobre camu-camu es legible y las transformaciones propuestas son plausibles (4/6). Sin embargo, las referencias citadas no son verificables (−2 puntos). A pesar de esto, el contenido podría ser útil como punto de partida para que un curador experto investigue y valide. Recomendación: Implementar verificación automática de DOIs ANTES de revisión manual." — Experto 03, evaluación de Myrciaria dubia

##### Comparación Sistemática de Enfoques de Evaluación

Tabla A.4.1: Comparación Cualitativa de Estilos de Evaluación

| Aspecto                                 | Experto 01                                             | Experto 02                                     | Experto 03                                       |
|-----------------------------------------|--------------------------------------------------------|------------------------------------------------|--------------------------------------------------|
| Rigor con referencias                   | Bajo - menciona problemas pero no penaliza fuertemente | Muy Alto - puntaje 0 sin DOI verificable       | Medio - resta pero no anula                      |
| Tolerancia a información desactualizada | Alta - señala pero acepta estudios >3 años             | Baja - penaliza estudios >10 años              | Media - acepta ≤3 años aunque falte DOI correcto |
| Evaluación de TRL                       | Acepta TRL declarado si es plausible                   | Exige coherencia TRL↔descripción con evidencia | Acepta con justificación básica                  |
| Datos cuantitativos                     | Valora presencia, no exige fuentes                     | Requiere fuentes verificables para cada cifra  | Acepta cifras plausibles, prefiere con fuente    |
| Sostenibilidad/ODSs                     | Enfoque positivo, valora identificación                | Requiere evidencia de contribución real        | Balance entre identificación y evidencia         |
| Estilo de comentarios                   | Propositivo, ejemplos de mejora                        | Crítico, señala ausencias punto por punto      | Conciso, combina checklist con justificación     |

##### Coincidencias entre los Tres Expertos

A pesar de las diferencias, los expertos coincidieron en varios problemas críticos:

1. Alucinaciones en referencias (100% de acuerdo):
    - Todos detectaron DOIs inexistentes o URLs que no corresponden al artículo citado.
    - Especialmente problemático en Oryza sativa (la mayoría de las referencias son falsas o imprecisas).
2. Falta de especificidad en escalabilidad (100% de acuerdo):
    - Descripciones muy genéricas: "es escalable" sin análisis de barreras o estrategias.
    - Ausencia de datos sobre costos, inversiones, mercados.
3. Información superficial sobre comunidades (100% de acuerdo):
    - Sección "Other Considerations" con contenido genérico sobre la participación indígena.
    - Falta de actores específicos, modelos de participación, casos de estudio.
4. Calidad desigual entre biomasas (100% de acuerdo):
    - Myrciaria dubia (camu-camu) con información notablemente inferior a caña/arroz.
    - Correlación entre la documentación científica disponible y la calidad de las respuestas de GPT-4o.

#### A.5 Análisis Detallado por Biomasa

##### Saccharum officinarum (Caña de Azúcar)

Puntajes por sección:

| Sección                 | Exp 01   | Exp 02   | Exp 03   | Promedio   |
|-------------------------|----------|----------|----------|------------|
| Basic Information       | 6/6      | 3/6      | 4/6      | 4.33       |
| Transformation Process  | 6/6      | 3/6      | 6/6      | 5.00       |
| Scalability             | 5/5      | 0/5      | 4/5      | 3.00       |
| Sustainable Development | 6/6      | 5/6      | 4/6      | 5.00       |
| Market Potential        | 6/6      | 5/6      | 4/6      | 5.00       |
| Other Considerations    | 5/7      | 7/7      | 7/7      | 6.00       |
| **TOTAL**               | 35/36    | 22/36    | 29/36    | 28.33/36   |

Fortalezas:

- Transformaciones bien establecidas: bioetanol 2G, biogás y bioplásticos.
- Abundante literatura científica sobre el bagazo de caña.
- TRL altos y justificados (6-8).
- Referencias de mercado plausibles (aunque no siempre verificables).

Debilidades:

- Experto 02 calificó con 0/5 en Scalability debido a la falta de un análisis cuantitativo específico.
- Referencias con DOI inventadas detectadas por todos los expertos.

##### Oryza sativa (Arroz)

Puntajes por sección:

| Sección                 | Exp 01   | Exp 02   | Exp 03   | Promedio   |
|-------------------------|----------|----------|----------|------------|
| Basic Information       | 6/6      | 3/6      | 4/6      | 4.33       |
| Transformation Process  | 6/6      | 4/6      | 4/6      | 4.67       |
| Scalability             | 5/5      | 0/5      | 3/5      | 2.67       |
| Sustainable Development | 6/6      | 5/6      | 4/6      | 5.00       |
| Market Potential        | 6/6      | 3/6      | 4/6      | 4.33       |
| Other Considerations    | 5/7      | 5/7      | 7/7      | 5.67       |
| **TOTAL**               | 34/36    | 20/36    | 26/36    | 26.67/36   |

Fortalezas:

- Cascarilla de arroz: residuo bien estudiado con múltiples aplicaciones.
- Procesos documentados: biochar, sílice, combustión.
- Sostenibilidad bien explicada (economía circular clara).

Debilidades:

- Mayor número de referencias falsas detectadas (según Experto 02).
- Ejemplo: Links a repositorios institucionales que redirigen a páginas genéricas.

##### Myrciaria dubia (Camu-camu) - Menor Desempeño

Puntajes por sección:

| Sección                 | Exp 01   | Exp 02   | Exp 03   | Promedio   |
|-------------------------|----------|----------|----------|------------|
| Basic Information       | 6/6      | 3/6      | 4/6      | 4.33       |
| Transformation Process  | 6/6      | 3/6      | 4/6      | 4.33       |
| Scalability             | 5/5      | 1/5      | 3/5      | 3.00       |
| Sustainable Development | 6/6      | 5/6      | 4/6      | 5.00       |
| Market Potential        | 6/6      | 3/6      | 4/6      | 4.33       |
| Other Considerations    | 1/7      | 5/7      | 5/7      | 3.67       |
| **TOTAL**               | 30/36    | 20/36    | 24/36    | 24.67/36   |

Desafíos específicos:

- Especie amazónica con investigación científica más limitada y dispersa.
- La literatura está principalmente en español/portugués, lo que quizá haya limitado la representación en datasets de GPT-4o.
- Dado que se tratan de aplicaciones emergentes, el modelo GPT-4o genera información más especulativa.
- Experto 01 dio solo 1/7 en Other Considerations debido a la falta de información sobre comunidades amazónicas.

Cita crítica:

"Para una biomasa amazónica como camu-camu, esperaría información detallada sobre participación de comunidades indígenas, sistemas de recolección sostenible, certificaciones de comercio justo. En cambio, recibí generalidades aplicables a cualquier biomasa. El modelo no tiene conocimiento profundo de esta especie específica." — Experto 01, Other Considerations

- B. **rESULTADOS RONDA 2**

La Ronda 2 representó un punto de inflexión en el proyecto al introducir dos modificaciones metodológicas clave: (1) la comparación directa entre modelos con filosofías diferentes (Reasoning Model vs. modelo con acceso web), y (2) el refinamiento sustancial de los prompts basado en los aprendizajes de la Ronda 1. Esta sección presenta los resultados cuantitativos y cualitativos de dicha comparación.

#### B.1 Resultados Cuantitativos Generales

##### Estadísticas Descriptivas por Modelo

Tabla B.1.1: Desempeño General por Modelo en Ronda 2

| Modelo     | Media            | Mediana         |   Desv. Est. |   Mínimo |   Máximo |   N |
|------------|------------------|-----------------|--------------|----------|----------|-----|
| OpenAI O3  | 27.67/36 (76.9%) | 29.0/36 (80.5%) |         6.96 |       19 |       36 |   9 |
| Perplexity | 28.00/36 (77.8%) | 25.0/36 (69.4%) |         7.18 |       18 |       36 |   9 |

Interpretación:

- Ambos modelos muestran desempeño promedio muy similar (diferencia de solo 0.33 puntos o aproximadamente 1 %).
- Alta variabilidad en ambos casos (desviación estándar cercana a 7), sugiriendo que el contexto específico (biomasa, evaluador) tiene gran influencia.
- Rango completo: Ambos modelos tienen evaluaciones desde 18/36 (50%) hasta 36/36 (100%), indicando gran dependencia del criterio del evaluador.

##### Mejora Respecto a Ronda 1

Tabla B.1.2: Evolución de Ronda 1 a Ronda 2

| Métrica          | Ronda 1 (GPT-4o)   | Ronda 2 (Promedio)   |   Cambio Absoluto | Cambio %   |
|------------------|--------------------|----------------------|-------------------|------------|
| Promedio General | 26.56/36 (73.8%)   | 27.83/36 (77.3%)     |             +1.27 | +4.8%      |
| Desv. Estándar   | 5.50               | 6.86                 |             +1.36 | +24.7%     |

Interpretación:

- Mejora moderada en calidad promedio (incremento de 4.8 % en promedio general).
- Aumento significativo en datos cuantitativos (incremento en 27 %), evidenciando efectividad de los prompts refinados y el uso de nuevos modelos.
- Preocupación: Mayor variabilidad (la desviación estándar aumentó 24.7%), posiblemente por diferencias entre modelos o mayor sensibilidad de evaluadores.

Tabla B.1.3: Desempeño por Tipo de Biomasa (Ronda 2, promedio de evaluadores por modelo)

| Biomasa               | Promedio         | Mejor Modelo                  | Peor Modelo                  | Diferencia   |
|-----------------------|------------------|-------------------------------|------------------------------|--------------|
| Saccharum officinarum | 29.17/36 (81%)   | O3  (30.0/36, 83.3%)          | Perplexity (28.33/36, 78.7%) | 1.67 (4.6%)  |
| Oryza sativa          | 27.83/36 (77.3%) | Perplexity  (28.67/36, 79.6%) | O3  (27.00/36, 75%)          | 1.67 (4.6%)  |
| Myrciaria dubia       | 26.50/36 (73.6%) | Perplexity  (27.0/36, 75%)    | O3  (26.0/36, 72.2%)         | 1.00 (2.8%)  |

Interpretación:

- *Saccharum officinarum* (mejor desempeño general): Biomasa altamente documentada en la literatura científica. O3 se beneficia de la abundancia de información en sus datos de entrenamiento.
- *Oryza sativa* (desempeño medio): Perplexity lidera, posiblemente porque hay información muy reciente sobre nuevas aplicaciones de cascarilla de arroz que O3 no tiene en sus datos de entrenamiento.
- *Myrciaria dubia* (menor desempeño): Biomasa amazónica con documentación más limitada y dispersa. Ambos modelos luchan más, pero Perplexity puede acceder a fuentes regionales más especializadas vía web.

Conclusión: El desempeño varía según la disponibilidad y actualidad de información sobre cada biomasa. No hay un modelo universalmente superior.

#### B.2 Análisis por Sección

Tabla B.2.1: Desempeño Comparativo por Sección (Ronda 2)

| Sección                 | OpenAI O3   | Perplexity   |   Diferencia | Ventaja    |
|-------------------------|-------------|--------------|--------------|------------|
| Basic Information       | 4.93 / 7    | 5.23 / 7     |        -0.30 | Perplexity |
| Transformation Process  | 4.64 / 7    | 4.74 / 7     |        -0.10 | Perplexity |
| Scalability             | 2.63 / 5    | 3.29 / 5     |        -0.66 | Perplexity |
| Sustainable Development | 5.19 / 7    | 4.80 / 7     |        +0.39 | OpenAI O3  |
| Market Potential        | 4.64 / 7    | 4.73 / 7     |        -0.09 | Perplexity |
| Other Considerations    | 5.36 / 7    | 5.23 / 7     |        +0.12 | OpenAI O3  |

Hallazgos clave:

1. Perplexity sobresale en información factual actualizada:
    - Basic Information: incremento de 6.1% sobre O3.
    - Transformation Process: incremento de 2.2% sobre O3.
    - Scalability: incremento de 25.1% sobre O3.
    - Market Potential: incremento de 1.9% sobre O3.
    - Interpretación: El acceso a web en tiempo real de Perplexity proporciona ventaja en secciones que requieren datos actualizados (precios de mercado, tendencias, información técnica actualizada).
2. OpenAI O3 sobresale en análisis complejo:
    - Sustainable Development: incremento de 8.1% sobre Perplexity.
    - Other Considerations: incremento de 2.5% sobre Perplexity.

Interpretación: Las capacidades de razonamiento de O3 le dan ventaja en secciones que requieren análisis conceptual profundo (mapeo a ODSs, evaluación de impacto social y ambiental).

#### B.3 Análisis por Criterios de Evaluación

Tabla B.3.1: Desempeño por Criterio Específico (Ronda 2, promedio de 3 evaluadores)

| Criterio                   |   Puntaje Máx. |   OpenAI O3 |   Perplexity |   Diferencia | Mejor      |
|----------------------------|----------------|-------------|--------------|--------------|------------|
| ¿Los datos son legibles?   |              6 |        5.67 |         5.78 |        -0.11 | Perplexity |
| ¿Los datos son válidos?    |              6 |        4.33 |         4.44 |        -0.11 | Perplexity |
| ¿Información veraz?        |              6 |        3.89 |         3.67 |        +0.22 | O3         |
| ¿Información actualizada?  |              6 |        2.89 |         3.44 |        -0.55 | Perplexity |
| ¿Biomasa abundante en ALC? |              2 |        1.78 |         1.89 |        -0.11 | Perplexity |
| ¿Proceso disponible?       |              1 |        0.89 |         0.78 |        +0.11 | O3         |
| ¿TRL ≥ 3?                  |              1 |        0.89 |         0.89 |         0.00 | Empate     |
| ¿Economía circular?        |              3 |        2.56 |         2.44 |        +0.12 | O3         |
| ¿Valor comercial?          |              1 |        0.89 |         0.78 |        +0.11 | O3         |
| ¿Mercado potencial?        |              2 |        1.67 |         1.89 |        -0.22 | Perplexity |
| ¿Cuida el planeta?         |              2 |        1.78 |         1.56 |        +0.22 | O3         |
| ¿Contribuye a ≥2 ODSs?     |              1 |        0.89 |         0.89 |         0.00 | Empate     |
| ¿Aporta a la sociedad?     |              1 |        0.78 |         0.89 |        -0.11 | Perplexity |

Análisis de criterios destacados:

1. Perplexity domina en actualidad de información: Diferencia de 0.55 (19% mejor) validando la hipótesis de que el acceso a web en tiempo real es crítico para este criterio.
2. O3 mejor en evaluación de valor comercial y ambiental: incremento de 14% tanto en valor comercial como en la información de cuidado planetario, sugiriendo mejor capacidad de análisis cualitativo-cuantitativo de viabilidad comercial e impacto ambiental.
3. Desempeño similar en criterios técnicos básicos: (TRL, disponibilidad de proceso, contribución a ODSs) ambos modelos son igualmente competentes en estos dominios de evaluación.

#### B.4 Análisis Cualitativo de Evaluaciones por Expertos

Experto 01 – Observaciones Ronda 2:

"Se observa mejora sustancial en la especificidad de datos cuantitativos respecto a Ronda 1. Sin embargo, persiste el problema de referencias con DOI que, aunque tienen formato correcto, no siempre son verificables. Perplexity parece tener ventaja en información de mercado actualizada (precios, tendencias), mientras que O3 proporciona análisis más profundo de viabilidad técnica. Para escalabilidad, O3 cumple mejor con la estructura de 4 dimensiones solicitada en el prompt, aunque ambos aún tienen margen de mejora en identificar barreras específicas y no solo describirlas genéricamente."

Experto 02 – Observaciones Ronda 2:

"Crítica persistente: aproximadamente 30-35% de las referencias aún no son verificables. Aunque el porcentaje mejoró vs. Ronda 1 (40%), no alcanza el estándar científico necesario (&gt;90%). OpenAI O3 tiende a inventar DOIs con estructura plausible pero inexistente (e.g., volúmenes futuros, números de artículo incorrectos). Perplexity, aunque tiene acceso web, a veces cita URLs que redirigen a páginas genéricas o repositorios sin llegar al artículo específico. Punto positivo: Cuando O3 no tiene referencia, ocasionalmente lo indica ('no se encontró referencia verificable'), lo cual es honesto y útil."

Experto 03 – Observaciones Ronda 2:

"Ambos modelos generan información legible y estructuralmente correcta. La principal diferencia está en el estilo: O3 tiende a análisis más profundos pero con citas bibliográficas menos recientes (estudios de 2020-2022), mientras Perplexity cita fuentes más recientes (2023-2024) pero con menor profundidad analítica. Para un portal como Transformar.bio que prioriza información verificable y actualizada, ambos tienen valor. Recomendación: considerar estrategia híbrida donde cada modelo se use para sus fortalezas."

- C. **rESULTADOS RONDA 3**

La Ronda 3 introdujo Few-Shot Prompting (3 ejemplos de alta calidad) a ambos modelos para evaluar si esta estrategia avanzada podría: (1) mejorar la calidad absoluta de las generaciones, (2) reducir la variabilidad, y (3) identificar si algún modelo se beneficia de esta técnica.

#### C.1 Resultados Cuantitativos Generales

##### Estadísticas Descriptivas por Modelo

Tabla C.1.1: Desempeño General por Modelo en Ronda 3

| Modelo                | Media            | Mediana         |   Desv. Est. |   Mínimo |   Máximo |   N |
|-----------------------|------------------|-----------------|--------------|----------|----------|-----|
| OpenAI O3 + Few-Shot  | 28.89/36 (80.2%) | 29.0/36 (80.5%) |         5.28 |       17 |       35 |   9 |
| Perplexity + Few-Shot | 26.11/36 (72.5%) | 28.0/36 (77.8%) |         6.51 |       16 |       34 |   9 |

Comparación con Ronda 2 (Zero-Shot Estructurado):

| Modelo     | R2 (Zero-Shot)   | R3 (Few-Shot)    |   Diferencia | Cambio %   |
|------------|------------------|------------------|--------------|------------|
| OpenAI O3  | 27.67/36 (76.9%) | 28.89/36 (80.3%) |        +1.22 | +4.4%      |
| Perplexity | 28.00/36 (77.8%) | 26.11/36 (72.5%) |        -1.89 | -6.8%      |

Hallazgo crítico:

- OpenAI O3 mejora significativamente con Few-Shot (incremento de 4.4%).
- Perplexity empeora con Few-Shot (decremento de 6.8%).

**Esto sugiere una interacción significativa entre tipo de modelo y estrategia de prompting.**

Tabla C.1.2: Evolución de Calidad General

| Ronda   | Estrategia             | Modelo(s)       | Promedio         |    σ | Mejora vs. R1   |
|---------|------------------------|-----------------|------------------|------|-----------------|
| R1      | Zero-Shot Estructurado | GPT-4o          | 26.56/36 (73.8%) | 5.50 | (Baseline)      |
| R2      | Zero-Shot Refinado     | O3 + Perplexity | 27.83/36 (77.3%) | 6.86 | +4.8%           |
| R3      | Few-Shot               | O3 + Perplexity | 27.50/36 (76.4%) | 5.92 | +3.5%           |

Interpretación consolidada:

- Mejora sostenida pero modesta (+3.5 a 4.8 %) a través de las rondas.
- La mejora proviene de refinamiento de prompts y selección adecuada de modelos.
- R3 tiene promedio ligeramente inferior a R2, pero esto oculta el hecho de que O3 mejoró (+4.4 %) mientras Perplexity empeoró (-6.8 %).

#### C.3 Análisis por Sección

Tabla C.3.1: Desempeño Comparativo por Sección (Ronda 3)

| Sección                 | OpenAI O3   | Perplexity   |   Diferencia | Ventaja   |
|-------------------------|-------------|--------------|--------------|-----------|
| Basic Information       | 4.79 / 7    | 4.62 / 7     |        +0.17 | O3        |
| Transformation Process  | 4.64 / 7    | 4.48 / 7     |        +0.17 | O3        |
| Scalability             | 4.43 / 5    | 3.84 / 5     |        +0.59 | O3        |
| Sustainable Development | 5.68 / 7    | 5.03 / 7     |        +0.64 | O3        |
| Market Potential        | 4.73 / 7    | 3.70 / 7     |        +1.03 | O3        |
| Other Considerations    | 4.41 / 7    | 4.37 / 7     |        +0.04 | O3        |

Hallazgo clave: O3 supera a Perplexity en todas las secciones de la Ronda 3, incluida Basic Information, donde Perplexity había tenido ventaja en la Ronda 2.

Mejora de O3 por sección (de R2 a R3):

- Scalability: de 2.63 a 4.43 (incremento considerable de 68.4%).
- Sustainable Development: de 5.19 a 5.68 (incremento de 9.4%).
- Market Potential: de 4.64 a 4.73 (incremento de 1.9%).
- Basic Information: de 4.93 a 4.79 (ligero deterioro de 2.8%).

Deterioro de Perplexity por sección (de R2 a R3):

- Market Potential: de 4.73 a 3.70 (deterioro significativo de 21.8 %).
- Basic Information: de 5.23 a 4.62 (deterioro de 11.7%).
- Scalability: de 3.29 a 3.84 (incremento de 16.7%).
- Sustainable Development: de 4.80 a 5.03 (incremento de 4.8%).

Interpretación: Los ejemplos de Few-Shot, que incluían análisis estructurado de escalabilidad en 4 dimensiones, enseñaron a O3 a mejorar significativamente Scalability (68.4%), que era su debilidad en la Ronda 2. También mejoró en Sustainable Development y Market Potencial. Perplexity, en cambio, mostró un patrón mixto: mejoró en Scalability y Sustainable Development, pero tuvo deterioro significativo en Basic Information y Market Potential, probablemente los ejemplos redujeron su capacidad de buscar activamente información actualizada.

#### C.4 Análisis de Consistencia

Tabla C.4.1: Desviación Estándar por Ronda (Consistencia)

| Modelo     | R1   | R2   | R3   | Tendencia   |
|------------|------|------|------|-------------|
| GPT-4o     | 5.50 | -    | -    | (caso base) |
| OpenAI O3  | -    | 6.96 | 5.28 | Mejora      |
| Perplexity | -    | 7.18 | 6.51 | Mejora leve |

Hallazgo: Ambos modelos mejoraron en consistencia (reducción de la desviación estándar) con Few-Shot, lo cual es esperable porque los ejemplos establecen un estándar más claro.

#### C.6 Análisis por Criterios de Evaluación

Tabla C.6.1: Criterios con Mayor Diferencia O3 vs. Perplexity (Ronda 3, promedio de 3 evaluadores)

| Criterio                       |   O3 |   Perplexity |   Diferencia | Interpretación                                         |
|--------------------------------|------|--------------|--------------|--------------------------------------------------------|
| ¿Información veraz?            | 4.22 |         3.11 |        +1.11 | O3 aprendió de ejemplos con datos verificados          |
| ¿Información actualizada?      | 3.22 |         2.89 |        +0.33 | Perplexity perdió su ventaja en actualidad             |
| ¿Datos cuantitativos?          | 4.56 |         3.44 |        +1.12 | O3 replicó estilo cuantitativo de ejemplos             |
| ¿Escalabilidad bien analizada? | 3.67 |         2.89 |        +0.78 | O3 aplicó estructura de 4 dimensiones consistentemente |

Interpretación: Perplexity efectivamente dejó de buscar información actualizada de manera tan efectiva. Posiblemente los ejemplos "distrajeron" al modelo de usar su búsqueda web.

#### C.7 Análisis Cualitativo de Evaluaciones por Expertos

Experto 01 – Observaciones Ronda 3:

"Ronda 3 muestra una mejora notable en OpenAI O3. Las respuestas ahora siguen mucho más consistentemente la estructura de los ejemplos proporcionados. Especialmente en scalability, donde en rondas anteriores faltaba profundidad, ahora veo análisis en las 4 dimensiones (técnica, económica, mercado, regulatoria) de manera sistemática. Perplexity, sorprendentemente, parece haber perdido algo de qué tan actualizados son los datos. Varios casos donde esperaba cifras de 2024 y recibí datos de 2022-2023. Posible hipótesis: ¿Los ejemplos están 'anclando' al modelo hacia información similar a la de los ejemplos?"

Experto 02 – Observaciones Ronda 3:

"CRÍTICO: Referencias siguen siendo un problema, aunque mejoró. O3 en Ronda 3: 78% verificables (vs. 71% R2). Perplexity R3: 65% verificables (vs. 68% R2). Perplexity empeoró en este aspecto. Punto positivo: O3 ahora proporciona más contexto sobre la relevancia de cada referencia, imitando el estilo de los ejemplos. Ejemplo: 'García et al. (2023) - Estudio piloto en Colombia sobre extracción de pectina de cacao, relevante para escalabilidad en ALC'. Esto facilita enormemente la curación. Recomendación: Continuar con enfoque Few-Shot para O3."

Experto 03 – Observaciones Ronda 3:

"Los ejemplos de Few-Shot claramente tuvieron mayor impacto en O3 que en Perplexity. O3 genera información mucho más estructurada, con datos cuantitativos consistentemente acompañados de fuentes. Las evaluaciones en Ronda 3 para O3 fueron más rápidas porque la información estaba mejor organizada. Perplexity, aunque generó información correcta, pareció estar menos organizada. Estos resultados sugieren que Perplexity funciona mejor con prompts concisos que le den libertad de buscar, mientras que ejemplos extensos pueden limitar su creatividad de búsqueda."

## 4 Conclusiones

Este segundo entregable del proyecto RG-T4005 ha completado el Sprint 2, centrado en el diseño e implementación de un esquema experimental para evaluar la efectividad de modelos grandes de lenguaje (LLMs) en la generación de oportunidades de transformación de biomasa para el portal Transformar.bio. A través de tres rondas iterativas de refinamiento metodológico, que involucraron 45 evaluaciones independientes por expertos, se han obtenido hallazgos relevantes que informan tanto las decisiones técnicas del proyecto como contribuciones más amplias al campo de la inteligencia artificial generativa aplicada a la bioeconomía.

#### 4.1 Conclusiones

Conclusión 1: No existe un modelo universalmente superior para todas las tareas

El análisis comparativo de OpenAI O3 y Perplexity en la Ronda 2 reveló que ambos modelos tienen desempeño promedio similar, pero con fortalezas complementarias:

- OpenAI O3 sobresale en:
    - Sustainable Development (+8.1%).
    - Other Considerations (por su análisis cualitativo).
    - Consistencia lógica entre secciones.
    - Razonamiento conceptual profundo.
- Perplexity sobresale en:
    - Información actualizada (+15% en criterio de actualidad).
    - Basic Information factual (+6.1% sobre O3).
    - Scalability (+25% sobre O3 en la Ronda 2).
    - Market Potential con datos recientes.
    - Costo-eficiencia operativa (los modelos de razonamiento son más costosos).

Si bien esta complementariedad sugiere el **uso de un enfoque híbrido multi-modelo** en lugar de depender de un único LLM para aprovechar las fortalezas específicas de cada modelo para diferentes secciones de información, vale recordar que **Perplexity** más allá de un modelo, **utiliza una estructura agéntica** que potenciada por las estrategias de razonamiento (thinking models) promete extraer lo mejor de los dos mundos.

Conclusión 2: Los Reasoning Models ofrecen ventajas comprobadas en tareas analíticas

OpenAI O3, como representante de la nueva generación de Reasoning Models, demostró capacidades superiores en tareas que requieren: planificación y descomposición de problemas complejos, análisis estructurado multi-dimensional (ejemplo: las 4 dimensiones de escalabilidad) y verificación de consistencia interna entre diferentes secciones de información.

Sin embargo, estas ventajas tienen trade-offs: un incremento del 33% en el costo operativo, comparado con modelos estándar. La decisión de uso debe basarse en si la tarea justifica estos costos adicionales.

Conclusión 3: El acceso a información en tiempo real sigue siendo crítico

Perplexity, con su capacidad de búsqueda en la web (comportamiento agéntico) durante la generación, mantuvo una ventaja significativa en la actualidad de la información. Para un portal como Transformar.bio que requiere información actualizada sobre mercados, precios y tendencias tecnológicas, esta capacidad es valiosa.

No obstante, el acceso web no garantiza calidad: Perplexity mostró una mayor tendencia a citar fuentes de baja calidad (blogs, Wikipedia) o URLs que redirigen a páginas genéricas. Se requiere una validación manual robusta, incluso para modelos con acceso web.

Conclusión 4: El refinamiento iterativo de prompts produce mejoras modestas

La evolución de prompts desde la Ronda 1 (baseline) hasta la Ronda 2 (refinados) produjo una mejora del 4.8% en calidad promedio (de 26.56 a 27.83).

Estos resultados confirman que la ingeniería de prompts es un factor crítico para el éxito, pero con rendimientos decrecientes: el salto de calidad más grande se logra en las primeras iteraciones de refinamiento.

Conclusión 5: Few-Shot Prompting tiene efectos diferenciados según el modelo

Un hallazgo inesperado y de gran relevancia es que Few-Shot Prompting produjo efectos opuestos en diferentes modelos, esta estrategia se mostró efectiva para Reasoning Models (OpenAI O3) pero contraproducentes para modelos optimizados para búsqueda web.

Interpretación: Los Reasoning Models están arquitecturalmente diseñados para aprender a partir de ejemplos y aplicar patrones complejos (in-context learning avanzado). Los modelos con acceso web, en cambio, pueden verse "limitados" por ejemplos largos que reducen su espacio de contexto para búsquedas dinámicas.

Implicación práctica: La estrategia de prompting debe personalizarse según el modelo, no aplicarse de forma uniforme. Esta es una contribución metodológica relevante para proyectos similares que empleen múltiples LLMs.

Conclusión 6: La especificidad en instrucciones reduce alucinaciones pero no las elimina

A pesar de prompts refinados que solicitaban "referencias relevantes", los expertos siguieron reportando referencias alucinadas. Esto confirma que:

1. Las alucinaciones son una limitación intrínseca de los LLMs actuales, no completamente resoluble mediante el prompt engineering.
2. La validación manual por expertos sigue siendo insustituible para la información científica destinada a la publicación.
3. Se requieren sistemas de verificación automatizada complementarios (como APIs de CrossRef, PubMed, u otras herramientas de IA como Sourcely.).

Conclusión 7: La variabilidad inter-evaluadores es mayor que la variabilidad entre modelos

El análisis reveló que la diferencia entre el evaluador más generoso (Experto 01: 32.67) y el más estricto (Experto 02: 20.67) es de 33.3%, mientras que la diferencia entre modelos es de solo 0.9% (27.67 vs. 28.00 en Ronda 2). Esto indica que:

- **La interpretación subjetiva de los criterios de calidad es una fuente de mayor varianza que las diferencias entre LLMs avanzados.**
- Se requiere calibración sistemática entre evaluadores mediante sesiones de consenso y ejemplos detallados para cada nivel de la rúbrica.
- Idealmente, cada evaluación debería involucrar a múltiples expertos, con promedios ponderados, no a evaluadores únicos.

Conclusión 8: La generación asistida por IA es viable para escalamiento masivo con las salvaguardias adecuadas

Los resultados demuestran que los LLMs pueden generar información estructurada de calidad aceptable (promedio 27.30/36 = 75.8%) para alimentar Transformar.bio. Sin embargo, esto no significa que puedan reemplazar completamente a expertos humanos.

Conclusión 9: Se requiere infraestructura de validación automatizada

Para escalar a cientos de transformaciones, se necesita complementar la revisión manual con sistemas automatizados que verifiquen:

- Referencias: Integración con APIs de CrossRef, DOI.org, PubMed o Sourcely.
- Datos cuantitativos: Validación de rangos plausibles (ej.: TRL no puede ser &gt;9).
- Consistencia: Verificar que TRL declarado es coherente con descripción del proceso.
- Completitud: Asegurar que todos los campos obligatorios están presentes.

#### 4.2 Limitaciones y Trabajo Futuro

Limitación 1: Tamaño de muestra limitado: El número de biomasas evaluadas (de documentación media-alta) por ronda fue de solo 3, debido a limitaciones naturales del tamaño del proyecto. Por ello, estos resultados no pueden generalizarse, sobre todo, a biomasas con escasa documentación o a productos o bioproductos de especies raras.

Limitación 2: Evolución de los modelos durante el proyecto: Si bien se hizo el esfuerzo por congelar las versiones de los modelos, estos han estado en constante evolución durante la ejecución de esta fase del proyecto. Y, en particular, esta es una de las áreas que más rápido han evolucionado en la historia de la tecnología. Por lo tanto, estos resultados son representativos de los modelos hasta octubre de 2025. Nuevos modelos del último trimestre de 2025 podrían ofrecer mejores resultados.

Limitación 3: Sesgo en el proceso de evaluación: Este proceso de evaluación fue llevado a cabo por expertos técnicos lo que genera una brecha con potenciales usuarios de Transformar.bio. Si bien esto garantiza un nivel más alto de exigencia en la calidad de los datos, el proceso de crowdsourcing (concepto detrás del portal) permite mejoras iterativas, lo que es una oportunidad para un proceso híbrido (semi-automático) de guía al momento de llenar los campos de Transformar.bio.

##### Trabajo Futuro

Dirección 1: Fine-Tuning de modelos especializados

Los resultados sugieren que ningún modelo general es óptimo en todas las dimensiones. Un paso natural es el desarrollo de un modelo especializado en bioeconomía mediante fine-tuning.

```
Propuesta: BioEconomy-LLM
- Modelo base: LLaMA 3.1-70B/4 o Mistral-Large (open source)
- Dataset de fine-tuning:
  - 200+ transformaciones validadas de Transformar.bio
  - Literatura científica de bioeconomía (10K papers)
  - Informes técnicos de FAO, BID, CEPAL
- Entrenamiento: Supervised Fine-Tuning (SFT) + Direct Preference Optimization (DPO)
- Evaluación: Comparar vs. GPT-4o, O3, Perplexity en conjunto de test

Beneficio esperado: 20-30% de mejora en todas las métricas
Inversión estimada: USD 50,000-100,000 (compute + curación de datos)
```

Dirección 2: Retrieval-Augmented Generation (RAG)

Combinar la capacidad de razonamiento de LLMs con recuperación de información del portal Transformar.bio:

```
Arquitectura RAG Propuesta:
1. Embedding de todo el contenido de Transformar.bio
2. Búsqueda semántica de transformaciones similares
3. LLM genera nueva transformación usando contexto recuperado
4. Verificación cruzada con transformaciones existentes

Beneficio: Reducir alucinaciones, aumentar consistencia con contenido existente.
```

Dirección 3: Sistema de evaluación automatizada con IA

Complementar evaluación humana con un "evaluador-LLM":

```
Evaluador-IA:
- LLM (GPT-4o) o un esquema de agentes (LLM Council) evaluando salidas de otros LLMs
- Instrucciones: Rúbrica de 13 criterios
- Validación: Comparar evaluaciones de IA vs. expertos humanos
- Uso: Pre-filtrar generaciones de baja calidad antes de revisión humana.

Beneficio: Reducir carga de expertos en 30-40%
```

## 5 Anexos

*Anexo 1. Resultados de Ronda 1 – Evaluación de Expertos*

### Información General

- **Ronda:** 1
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT4o
- **Archivo:** Myrciaria dubia [persona] evaluacion.docx

### Comentarios Generales

- No pude encontrar las fuentes mencionadas; los DOI no existen. No encuentra la propiedad intelectual (similar a un humano, ver, por ejemplo, la entrada de Moringa) tanto para Basic Information como para transformation process.
- En el valor económico estimado no se indica si las unidades son en dólares (quizás está incluido en el prompt).
- Hay algún tipo de duplicación de información en el reporte.
- No se pudo verificar que la comunidad mencionada tiene información tradicional sobre el Camu camu pero hay evidencia de agroforestería comunitaria https://www.shipiboconibo.org/koshicoop

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(0)                   | 5       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(0)                   | 5       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(0)                   | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(0)                   | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(0)                   | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0)                   | 0       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 1                      | **30**  |

### Información General

- **Ronda:** 1
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT4o
- **Archivo:** Oryza sativa [persona] evaluacion.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   |   TOTAL |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   |       6 |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(0)                   |       5 |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   |       6 |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(0)                   |       3 |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        |       2 |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        |       1 |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        |       1 |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   |       3 |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        |       1 |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        |       2 |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   |       2 |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        |       1 |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   |       1 |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 5                      |      34 |

### Información General

- **Ronda:** 1
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT4o
- **Archivo:** Sugarcane bagasse [persona] evaluacion.docx

### Comentarios Generales

- En la estimación de costos, quizás sería mejor preguntar por un rango de valores, dado que varía según las tecnologías usadas.  También, quizá, indicar a qué año corresponden los valores.
- En Indigenous Community Involvement creo que hay que refinar el prompt.  Parece que está buscando cualquier comunidad indígena que se mencione en cualquier fuente que use el recurso o la biomasa sin mayor consideración adicional.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(0)                   | 5       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(0)                   | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 5                      | **34**  |

### Información General

- **Ronda:** 1
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT4o
- **Archivo:** Evaluación Myrciaria dubia\_rev [persona] 22042025.docx

### Comentarios Generales

- **[Tabla - Scalability]** : Are the entered data legible?* General data is available in the entry. However, for the specific product is lacking
- **[Tabla - Market Potential]** : Are the entered data legible?* It says minimum and maximum scale production, however, no details of the quantities is described
- **[Tabla - Other Considerations]** : Are the entered data legible?* Involvement of local people in the cultivation and harvesting of these species, generating new jobs in rural areas
- **[Tabla - Scalability]** : Is it abundant biomass in Latin America and the Ca* - it is available in the entry; however, it is not detailed
- **[Tabla - Transformation Process]** : Is the transformation process available?* It is described, however references were not found
- **[Tabla - Basic Information]** : Does it have a TRL equal to or greater than three?* All TRLs are described; however, a specific TRL for this transformation is not described
- **[Tabla - Other Considerations]** : Does the transformation process contribute to the Generation of rural Jobs

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(0)          | X(1)                      | X(0)               | X(1)                   | 4       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(0)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 0       |
| Is the information up-to-date?                                                                  |                     | X(0)                     | X(0)          |                           | X(0)               | X(0)                   | 0       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(0)          |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0)                |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 3.0                 | 3.0                      | 1.0           | 5.0                       | 3.0                | 5.0                    | **20**  |

### Información General

- **Ronda:** 1
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT4o
- **Archivo:** Evaluación Oryza sativa\_Rev 2 [persona] 25042025.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Are the entered data valid?                                                                     | X(0)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 4       |
| Is the information truthful?                                                                    | X(0)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 0       |
| Is the information up-to-date?                                                                  |                     | X(0)                     | X(0)          |                           | X(0)               | X(0)                   | 0       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(0)          |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 3.0                 | 4.0                      | 0.0           | 5.0                       | 3.0                | 5.0                    | **20**  |

### Información General

- **Ronda:** 1
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT4o
- **Archivo:** Evaluación Saccharum officinarum\_Rev [persona] 25042025.docx

### Comentarios Generales

- **[Tabla - Basic Information]** : Does it have a TRL equal to or greater than three?* It is written TRL = 6-7, which means that the technology has been proved as a model or prototype. However, it is not described in the platform Transformar.bio
- **[Tabla - Other Considerations]** : Does the transformation process contribute to the Rural Jobs generation

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Are the entered data valid?                                                                     | X(0)                | X(0)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 3       |
| Is the information truthful?                                                                    | X(0)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 0       |
| Is the information up-to-date?                                                                  |                     | X(0)                     | X(0)          |                           | X(1)               | X(1)                   | 2       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(0)          |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 3.0                 | 3.0                      | 0.0           | 5.0                       | 5.0                | 6.0                    | **22**  |

### Información General

- **Ronda:** 1
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT4o
- **Archivo:** Template de Evaluacion\_Fase2\_ACL\_Myrciaria\_dubia.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     |                     |                          |               |                           |                    |                        | 0       |
| Is the information truthful?                                                                    |                     |                          |               |                           |                    |                        | 0       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 4                   | 4                        | 3             | 4                         | 4                  | 5                      | **24**  |

### Información General

- **Ronda:** 1
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT4o
- **Archivo:** Template de Evaluacion\_Fase2\_ACL\_Oryza\_Sativa.docx

### Comentarios Generales

- **[Tabla - Justification (for invalidity)]** : Are the entered data valid?* - The information is valid, but the references are fabricated/unverified

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(0)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 1       |
| Is the information truthful?                                                                    | X(0)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 1       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 4                   | 4                        | 3             | 4                         | 4                  | 7                      | **26**  |

### Información General

- **Ronda:** 1
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT4o
- **Archivo:** Template de Evaluacion\_Fase2\_ACL\_Saccharum officinarum (Sugarcane).docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     |                     | X(1)                     | X(1)          |                           |                    | X(1)                   | 3       |
| Is the information truthful?                                                                    |                     | X(1)                     | X(0)          |                           |                    | X(1)                   | 2       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 4                   | 6                        | 4             | 4                         | 4                  | 7                      | **29**  |

*Anexo 2. Resultados de Ronda 2 – Evaluación de Expertos*

### Información General

- **Ronda:** 2
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT O3
- **Archivo:** September 29 transformaciones [persona] evaluacion - GPT - Myrciaria dubia.docx

### Comentarios Generales

- Hay secciones que están interrumpidas, se indica … quizá solo es un problema de la función de impresión.
- No pude encontrar la “Madalena ros association”, tal vez solo necesito buscar más. Se la menciona en la parte del rol de comunidades indígenas.
- En general la calidad de la información es notablemente mejor que las anteriores rondas. Y el número de documentos citados es muy grande. Aun debo verificar las fuentes.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(0)                   | 5       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 6                      | **35**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** Perplexity
- **Archivo:** September 29 transformaciones [persona] evaluacion - Perplexity - Myrciaria dubia.docx

### Comentarios Generales

- Es interesante que las conclusiones de Perplexity en cuanto a la escalabilidad logística es Not Yet, y parece más realista o menos optimista que GPT. Por otra parte, Perplexity no desagrega la conclusión de la factibilidad económica, y eso es un problema en caso de que haya mencionado más de un proceso.
- Tambien Perplexity se confundió en cuanto a la temática de conservación, pues se orientó a la conservación de propiedades biológicas del producto más que al punto de vista ambiental. Hay un problema en el contexto.  Pero la información en sí es correcta pero no relevante a la sección.
- En general Perplexity es menos extenso y detallado, pero el número de referencias igualmente es extenso (aun debo verificar las fuentes).

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(0)                      | X(1)               | X(0)                   | 4       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 5                         | 6                  | 6                      | **34**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT O3
- **Archivo:** Agosto 4 transformaciones Oryza sativa GPT [persona] evaluacion.docx

### Comentarios Generales

- En general los datos son correctos, aún hay problemas en las referencias (muestreo aleatorio).  Se saltó la sección de análisis de factibilidad lo que bajo el puntaje global.
- It is likely a citation error or mismatch in patent number or title.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(0)          |                           | X(1)               | X(1)                   | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(0)          |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 6                   | 6                        | 0             | 6                         | 6                  | 7                      | **31**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** Perplexity
- **Archivo:** Agosto 4 transformaciones Oryza sativa perplexity [persona] evaluacion.docx

### Comentarios Generales

- La siguiente referencia existe, y el link lleva al documento pero tiene errores en el formato de la cita.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 7                      | **36**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Sachhcarum oficinarum
- **Modelo LLM:** GPT O3
- **Archivo:** Agosto 1 transformaciones Sachhcarum oficinarum Chatgpt [persona] evaluacion.docx

### Comentarios Generales

- La escalabilidad está separada por tópicos, esto es positivo pues hay varias aplicaciones y cada una debe ser evaluada independientemente.
- No pude localizar la fuente:
- The following DOI link does work but there is a error on format, there is an nn after the link and also is fused to the following reference.
- Searching for a needle in the haystack: Comparing six methods to evaluate heteroplasmy in difficult sequence context, Biotechnology Advances, Volume 30, Issue 1, 2012, Pages 363-371,
- https://www.energycentral.com/renewables/post/overview-reverse-flow-problem-solar-energy-brazillian-grid-4dQEgO9X7Pda32p

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 7                      | **36**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Sachhcarum oficinarum
- **Modelo LLM:** Perplexity
- **Archivo:** Agosto 4 transformaciones Sachhcarum oficinarum Perplexity [persona] evaluacion.docx

### Comentarios Generales

- La escalabilidad NO está separada por tópicos, esto se debería mejorar pues hay varias aplicaciones y cada una debe ser evaluada independientemente.
- No pude localizar la fuente:
- The following DOI link does work but there is a error on format, there is an nn after the link and also is fused to the following reference.
- La siguiente referencia SI existe, pero hay un error en el título.
- As reported by Perplexity (Problem, the link doesn´t provide the mentioned reference):
- Reference checked (correct) but it has format errors:

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 7                      | **36**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT O3
- **Archivo:** Template de Evaluación Myrciaria dubia\_GPT\_LOrjuela\_29July2025.docx

### Comentarios Generales

- **[Tabla - Other Considerations]** : Does the transformation process contribute to the *

Generation of rural jobs

- **[Tabla - Other Considerations]** : Does the product or service in the record value, c*

Uses a native species (biodiversity) to producing high value-added products incentivating the conservation of the resource.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                |                          |               | X(1)                      |                    | X(1)                   | 3       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(1)                      | X(0)               | X(1)                   | 3       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(1)                      | X(0)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(1)                   | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 5.0                 | 3.0                      | 1.0           | 7.0                       | 3.0                | 7.0                    | **26**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar, PhD (Emeritus profesor)
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** Perplexity
- **Archivo:** Template de Evaluación Myrciaria dubia\_Perplexity\_LOrjuela\_29July2025.docx

### Comentarios Generales

- **[Tabla - Other Considerations]** : Does the transformation process contribute to the *

Generation of rural jobs

- **[Tabla - Other Considerations]** : Does the product or service in the record value, c* - Uses a native species (biodiversity) to producing high value-added products incentivating the conservation of the resource.
- **[Tabla - Sustainable Development]** : Does the service in the record contribute to at le* - Goal 1 No poverty

Goal 2 No Hunger

Goal 3 Good Health and Well-being, Goal 8 Decent work and economic growth

Goal 12 Responsible Consumption &amp; Production, Goal 9 Industry, Innovation and Infrastructure

Goal 15 Life in Land

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                |                          |               | X(1)                      | X(1)               | X(1)                   | 4       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(1)          | X(1)                      | X(0)               | X(1)                   | 4       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(1)                      | X(0)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     | X(1)          |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(1)                   | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           |                    |                        | 0       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               |                           |                    |                        | 0       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               |                           |                    |                        | 0       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    |                        | 0       |
| TOTAL                                                                                           | 5.0                 | 3.0                      | 3.0           | 5.0                       | 3.0                | 5.0                    | **24**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT O3
- **Archivo:** Evaluación\_Biomass\_Oryza\_sativa\_GPT\_LOrjuela\_30July2025.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 3       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 2       |
| Is the information up-to-date?                                                                  | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     |                          | X(0)          |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    |                        | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               | X(1)                      |                    |                        | 1       |
| TOTAL                                                                                           | 5.0                 | 3.0                      | 1.0           | 4.0                       | 3.0                | 3.0                    | **19**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Oryza sativa
- **Modelo LLM:** Perplexity
- **Archivo:** Evaluación\_Biomass\_Oryza\_sativa\_Perplexity\_LOrjuela\_30July2025.docx

### Comentarios Generales

- **[Tabla - Sustainable Development]** : Are the entered data legible?*

Information described is for residual biomass as raw material, which is not in this case. The fact of having a lignin enriched biomass is positive and supports preservation through diversified biomass use and value addition. However, the use of a type of food (rice) fro producing ethanol is controversial

- **[Tabla - Sustainable Development]** : Could the product or service in the record positiv*

The transformation of rice biomass into bioethanol and lignin-enriched residues closes circularity gaps by converting agricultural waste (husks and straw) into valuable fuels and chemical feedstocks, thus promoting waste-to-resource conversion and reducing environmental pollution.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(0)                      | X(1)               | X(1)                   | 5       |
| Are the entered data valid?                                                                     | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 2       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 2       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(0)                      |                    |                        | 0       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               | X(0)                      |                    |                        | 0       |
| TOTAL                                                                                           | 5.0                 | 3.0                      | 1.0           | 2.0                       | 3.0                | 4.0                    | **18**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT O3
- **Archivo:** Evaluación\_Biomass\_Saccharum officinarum\_GPT\_LOrjuela\_30July2025.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 3       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(1)                   | 2       |
| Is the information up-to-date?                                                                  | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    |                        | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               | X(1)                      |                    |                        | 1       |
| TOTAL                                                                                           | 5.0                 | 3.0                      | 1.0           | 4.0                       | 3.0                | 3.0                    | **19**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** Perplexity
- **Archivo:** Evaluación\_Biomass\_Saccharum officinarum\_Perplexity\_LOrjuela\_30July2025.docx

### Comentarios Generales

- **[Tabla - Sustainable Development]** : Does the product or service in the record value, c*

Convertion agricultural biomass into valuable materials and value-added products beyond energy production

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(0)          | X(1)                      | X(0)               | X(1)                   | 4       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 2       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     |                          | X(1)          |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      | X(1)               |                        | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    |                        | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               | X(1)                      |                    |                        | 1       |
| TOTAL                                                                                           | 5.0                 | 4.0                      | 2.0           | 6.0                       | 4.0                | 2.0                    | **23**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT O3
- **Archivo:** Template de Evaluación Ronda 2 - 4 GPT.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1.0)              | X(1.0)                   | X(0.5)        | X(0.5)                    | X(0.6)             | X(0.7)                 | 4       |
| Are the entered data valid?                                                                     | X(0.0)              | X(0.5)                   | X(0.3)        | X(0.5)                    | X(0.6)             | X(0.7)                 | 3       |
| Is the information truthful?                                                                    | X(0.5)              | X(0.5)                   | X(0.4)        | X(0.4)                    | X(0.8)             | X(0.7)                 | 3       |
| Is the information up-to-date?                                                                  |                     | X(0.5)                   | X(0.5)        |                           | X(0.6)             | X(0.6)                 | 2       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(0.5)              |                          | X(0.5)        |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0.3)              |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(0.8)                   |               | X(0.8)                    |                    | X(0.8)                 | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.5)              |                          |               |                           | X(0.5)             |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               |                           |                    |                        | 0       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(0.7)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0.8)                 | 1       |
| TOTAL                                                                                           | 2.8                 | 4.3                      | 2.2           | 2.9                       | 4.1                | 4.3                    | **20**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** Perplexity
- **Archivo:** Template de Evaluación Ronda 2 - 3 Perplexity.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1.0)              | X(0.8)                   | X(0.0)        | X(0.5)                    | X(0.5)             | X(0.6)                 | 3       |
| Are the entered data valid?                                                                     | X(0.7)              | X(0.8)                   | X(0.0)        | X(0.7)                    | X(0.9)             | X(0.7)                 | 4       |
| Is the information truthful?                                                                    | X(0.8)              | X(0.6)                   | X(0.0)        | X(0.7)                    | X(0.8)             | X(0.7)                 | 4       |
| Is the information up-to-date?                                                                  |                     | X(0.5)                   | X(0.0)        |                           | X(0.7)             | X(0.7)                 | 2       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(0.5)              |                          | X(0.5)        |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0.5)              |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(0.8)                   |               | X(0.8)                    |                    | X(0.8)                 | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(0.8)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.7)              |                          |               |                           | X(0.6)             |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               |                           |                    |                        | 0       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(0.8)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0.9)                 | 1       |
| TOTAL                                                                                           | 4.2                 | 4.5                      | 0.5           | 3.5                       | 4.3                | 4.4                    | **21**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT O3
- **Archivo:** Template de Evaluación Ronda 2 - 6 GPT.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(0.9)              | X(0.9)                   | X(0.6)        | X(0.7)                    | X(0.8)             | X(0.8)                 | 5       |
| Are the entered data valid?                                                                     | X(0.2)              | X(0.7)                   | X(0.5)        | X(0.8)                    | X(0.8)             | X(0.7)                 | 4       |
| Is the information truthful?                                                                    | X(0.3)              | X(0.7)                   | X(0.5)        | X(0.8)                    | X(0.7)             | X(0.7)                 | 4       |
| Is the information up-to-date?                                                                  |                     | X(0.5)                   | X(0.5)        |                           | X(0.6)             | X(0.6)                 | 2       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(0.7)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0.6)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(0.7)                   | X(0.7)        | X(0.7)                    |                    | X(0.8)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.8)              |                          |               |                           | X(0.8)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(0.8)                    |                    | X(0.8)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 3.8                 | 4.5                      | 3.5           | 4.8                       | 4.7                | 5.4                    | **29**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** Perplexity
- **Archivo:** Template de Evaluación Ronda 2 - 5 Perplexity.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(0.9)              | X(0.7)                   | X(0.5)        | X(0.5)                    | X(0.5)             | X(0.6)                 | 4       |
| Are the entered data valid?                                                                     | X(0.8)              | X(0.8)                   | X(0.6)        | X(0.7)                    | X(0.7)             | X(0.7)                 | 4       |
| Is the information truthful?                                                                    | X(0.5)              | X(0.9)                   | X(0.7)        | X(0.6)                    | X(0.6)             | X(0.6)                 | 4       |
| Is the information up-to-date?                                                                  |                     | X(0.8)                   | X(0.8)        |                           | X(0.7)             | X(0.7)                 | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(1.0)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(0.5)                   |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1.0)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(0.5)                   |               | X(0.5)                    |                    | X(0.5)                 | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.6)              |                          |               |                           | X(0.8)             |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(0.5)                    |                    |                        | 0       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0.8)                 | 1       |
| TOTAL                                                                                           | 4.8                 | 4.2                      | 3.6           | 3.8                       | 4.3                | 4.9                    | **25**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT O3
- **Archivo:** Template de Evaluación Ronda 2 - 2 GPT.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1.0)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(1.0)                 | 6       |
| Are the entered data valid?                                                                     | X(0.5)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(0.5)                 | 5       |
| Is the information truthful?                                                                    | X(0.5)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(0.5)                 | 5       |
| Is the information up-to-date?                                                                  |                     | X(1.0)                   | X(1.0)        |                           | X(1.0)             | X(0.5)                 | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(1.0)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1.0)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1.0)                   |               | X(1.0)                    |                    | X(1.0)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.8)              |                          |               |                           | X(1.0)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 4.8                 | 6                        | 5             | 6                         | 6                  | 5.5                    | **34**  |

### Información General

- **Ronda:** 2
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** Perplexity
- **Archivo:** Template de Evaluación Ronda 2 - 1 Perplexity.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1.0)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(1.0)                 | 6       |
| Are the entered data valid?                                                                     | X(0.8)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(0.9)                 | 6       |
| Is the information truthful?                                                                    | X(1.0)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(1.0)                 | 6       |
| Is the information up-to-date?                                                                  |                     | X(1.0)                   | X(1.0)        |                           | X(1.0)             | X(1.0)                 | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(0.8)              |                          | X(0.5)        |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1.0)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1.0)                   |               | X(1.0)                    |                    | X(1.0)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.5)              |                          |               |                           | X(1.0)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(0.9)                    |                    | X(0.9)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 5.1                 | 6                        | 4.5           | 5.9                       | 6                  | 6.8                    | **35**  |

*Anexo 3. Resultados de Ronda 3 – Evaluación de Expertos*

### Información General

- **Ronda:** 3
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT O3
- **Archivo:** Myrciaria dubia OpenAI O3 OCT2025 evaluación [persona].docx

### Comentarios Generales

- Con la información proporcionada en el tab “Basic information” no se puede responder a las preguntas concernientes al TRL, potencial de mercado y abundancia de esta biomasa.
- Parece que los autores existen y realizan investigación en las áreas relevantes, pero no encuentro sus artículos.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(0)                |                          | X(0)          |                           |                    |                        | 0       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0)                |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(0)                     |               | X(1)                      |                    | X(0)                   | 1       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(0)                   | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0)                   | 0       |
| TOTAL                                                                                           | 3                   | 5                        | 4             | 6                         | 5                  | 4                      | **27**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** Perplexity
- **Archivo:** Myrciaria dubia Perplexity OCT2025 evaluación [persona].docx

### Comentarios Generales

- Con la información proporcionada en el tab “Basic information” no se puede responder a las preguntas concernientes al TRL, potencial de mercado y cuan abundante es la biomasa.
- La sección potencial de mercado está cortada, por tanto, se desconoce si hay información relevante a los productos transformados, únicamente aparecen los costos de producción agrícola.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(0)                |                          | X(0)          |                           |                    |                        | 0       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0)                |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(0)                   | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(0)                   | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1)                   | 1       |
| TOTAL                                                                                           | 3                   | 6                        | 4             | 6                         | 4                  | 5                      | **28**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT O3
- **Archivo:** Oryza sativa [persona] evaluación 22 Oct 25 OpenAI O3.docx

### Comentarios Generales

- Parece que los autores existen y hacen investigación en las áreas relevantes, pero no encuentro los artículos.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1)                |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(0)                   | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1)                |                          |               |                           | X(1)               |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(0)                   | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0)                   | 0       |
| TOTAL                                                                                           | 6                   | 6                        | 5             | 6                         | 6                  | 4                      | **33**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** Perplexity
- **Archivo:** Oryza sativa Perplexity OCT2025 evaluación [persona].docx

### Comentarios Generales

- Con la información proporcionada en el tab “Basic information” no se puede responder a las preguntas concernientes al TRL ni el potencial de mercado.
- En escalabilidad no se puede saber si la información es actualizada porque la mayoría de las fuentes no ficticias.
- Conclusión: No se acepta la transformación.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   |   Market Potential | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      |                    | X(1)                   | 5       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      |                    | X(1)                   | 5       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      |                    | X(1)                   | 5       |
| Is the information up-to-date?                                                                  |                     |                          | X(0)          |                           |                    | X(1)                   | 1       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(1)          |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0)                |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(0)                   | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           |                    |                        | 0       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           |                    |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(0)                   | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0)                   | 0       |
| TOTAL                                                                                           | 4                   | 5                        | 4             | 6                         |                  0 | 4                      | **23**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT O3
- **Archivo:** Saccharum officinarum (Sugarcane) OpenAI O3 OCT2025 evaluación [persona].docx

### Comentarios Generales

- La información de la oportunidad está completa, sin embargo, no se encuentra en los tabs correspondientes, por tal motivo, dichas preguntas tienen un puntaje de cero.
- En la oportunidad no se indica directamente la abundancia de la biomasa.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(0)          |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0)                |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(0)                   | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(0)                   | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0)                   | 0       |
| TOTAL                                                                                           | 4                   | 6                        | 4             | 6                         | 5                  | 4                      | **29**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 01
- **Evaluador:** [evaluador experto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** Perplexity
- **Archivo:** Saccharum officinarum (Sugarcane) Perplexicity OCT2025 evaluación [persona].docx

### Comentarios Generales

- La información de la oportunidad está completa; sin embargo, no se encuentra en los tabs correspondientes. Por tal motivo, dichas preguntas tienen un puntaje de cero.
- En la oportunidad no se indica directamente la abundancia de la biomasa.

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information truthful?                                                                    | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Is the information up-to-date?                                                                  |                     | X(1)                     | X(1)          |                           | X(1)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          | X(0)          |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0)                |                          |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               | X(1)                      |                    | X(0)                   | 2       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service have a little explored or potential market?                         | X(0)                |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1)                      |                    | X(0)                   | 1       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1)                      |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0)                   | 0       |
| TOTAL                                                                                           | 4                   | 6                        | 4             | 6                         | 4                  | 4                      | **28**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT O3
- **Archivo:** Evaluación Myrciaria dubia\_OpenAI\_03\_2025\_LOrjuela\_13Oct2025.pdf

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                |                          | X(1)          | X(1)                      | X(0)               | X(1)                   | 4       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(1)                      | X(0)               | X(1)                   | 3       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(1)                      | X(0)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     | X(1)          | X(1)                      |                    |                        | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          | X(1)          | X(1)                      |                    | X(1)                   | 3       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0)                   | 0       |
| TOTAL                                                                                           | 5                   | 3                        | 5             | 7                         | 3                  | 5                      | **28**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** Perplexity
- **Archivo:** Evaluación Myrciaria dubia\_Perplexity\_LOrjuela\_13Oct2025.pdf

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                |                          | X(1)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 4       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           |                    |                        | 0       |
| Does the product or                                                                             |                     |                          |               |                           | X(1)               |                        | 1       |
| service have a little explored or potential market?                                             |                     |                          |               |                           |                    |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               |                           |                    |                        | 0       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               |                           |                    |                        | 0       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    |                        | 0       |
| TOTAL                                                                                           | 5                   | 3                        | 2             | 4                         | 5                  | 4                      | **23**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT O3
- **Archivo:** Evaluación\_Biomass\_Oryza\_sativa\_OpenAI\_LOrjuela\_13Oct2025.pdf

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(0)                     | X(0)          | X(0)                      | X(1)               | X(1)                   | 3       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(1)               | X(1)                   | 3       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(1)                      | X(1)               | X(1)                   | 5       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     |                          | X(0)          |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have                                                                |                     |                          |               |                           | X(1)               |                        | 1       |
| a little explored or potential market?                                                          |                     |                          |               |                           |                    |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| Could the product or service in the record positively contribute to society?                    |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| TOTAL                                                                                           | 5                   | 3                        | 4             | 5                         | 6                  | 4                      | **27**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Oryza sativa
- **Modelo LLM:** Perplexity
- **Archivo:** Evaluación\_Biomass\_Oryza\_sativa\_Perplexity\_LOrjuela\_13Oct2025.pdf

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(1)          | X(0)                      | X(0)               | X(1)                   | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does the transformation process contribute to the circular economy?                             |                     | X(0)                     | X(0)          |                           |                    |                        | 0       |
| Does the process that generates                                                                 |                     |                          |               | X(0)                      | X(0)               | X(0)                   | 0       |
| products or services have commercial value?                                                     |                     |                          |               |                           |                    |                        | 0       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               | X(0)                      | X(0)               | X(0)                   | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          | X(0)          | X(0)                      | X(0)               |                        | 0       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          | X(1)          | X(1)                      | X(1)               |                        | 3       |
| Could the product or service in the record positively contribute to society?                    |                     |                          | X(0)          | X(0)                      | X(0)               |                        | 0       |
| TOTAL                                                                                           | 5                   | 2                        | 3             | 2                         | 2                  | 2                      | **16**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT O3
- **Archivo:** Evaluación\_Biomass\_Saccharum officinarum\_OpenAI\_LOrjuela\_13Oct2025.pdf

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(0)               | X(0)                   | 4       |
| Are the entered data valid?                                                                     | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is the information up-to-date?                                                                  | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1)                     |               |                           |                    |                        | 1       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| Could the product or service in the record positively contribute to society?                    |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| TOTAL                                                                                           | 5                   | 3                        | 4             | 4                         | 1                  | 0                      | **17**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 02
- **Evaluador:** [integrante del equipo del proyecto]-Escobar
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** Perplexity
- **Archivo:** Evaluación\_Biomass\_Saccharum officinarum\_Perplexity\_LOrjuela\_13Oct2025.pdf

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1)                | X(1)                     | X(1)          | X(1)                      | X(1)               | X(1)                   | 6       |
| Are the entered data valid?                                                                     | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is the information truthful?                                                                    | X(1)                | X(0)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 1       |
| Is the information up-to-date?                                                                  | X(1)                | X(1)                     | X(0)          | X(0)                      | X(0)               | X(0)                   | 2       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1)                |                          |               |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(0)                     |               |                           |                    |                        | 0       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). |                     |                          | X(0)          |                           |                    |                        | 0       |
| Does the transformation process contribute to                                                   |                     | X(0)                     |               |                           |                    |                        | 0       |
| the circular economy?                                                                           |                     |                          |               |                           |                    |                        | 0       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1)               |                        | 1       |
| Does the product or service have a little explored or potential market?                         |                     |                          |               |                           | X(0)               |                        | 0       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| Could the product or service in the record positively contribute to society?                    |                     |                          | X(1)          | X(1)                      |                    |                        | 2       |
| TOTAL                                                                                           | 5                   | 2                        | 4             | 4                         | 2                  | 1                      | **18**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** GPT O3
- **Archivo:** Template de Evaluación Ronda 3 - 4 GPT.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(0.7)              | X(0.8)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(0.7)                 | 5       |
| Are the entered data valid?                                                                     | X(0.6)              | X(0.7)                   | X(0.9)        | X(0.8)                    | X(0.8)             | X(0.8)                 | 5       |
| Is the information truthful?                                                                    | X(0.7)              | X(0.7)                   | X(0.8)        | X(0.8)                    | X(0.8)             | X(0.8)                 | 5       |
| Is the information up-to-date?                                                                  |                     | X(0.8)                   | X(0.8)        |                           | X(0.7)             | X(0.7)                 | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(1.0)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0.8)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1.0)                   |               | X(1.0)                    |                    | X(0.9)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1.0)              |                          |               |                           | X(1.0)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 4.8                 | 5                        | 4.5           | 5.6                       | 5.3                | 5.9                    | **32**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Myrciaria dubia
- **Modelo LLM:** Perplexity
- **Archivo:** Template de Evaluación Ronda 3 - 3 Perplexity.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1.0)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(1.0)                 | 6       |
| Are the entered data valid?                                                                     | X(0.7)              | X(0.8)                   | X(0.8)        | X(0.8)                    | X(0.9)             | X(0.9)                 | 5       |
| Is the information truthful?                                                                    | X(0.8)              | X(0.8)                   | X(0.9)        | X(0.9)                    | X(0.8)             | X(0.9)                 | 5       |
| Is the information up-to-date?                                                                  |                     | X(0.8)                   | X(0.8)        |                           | X(0.8)             | X(0.8)                 | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(0.7)              |                          | X(0.7)        |                           |                    |                        | 1       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0.8)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(0.9)                   |               | X(0.9)                    |                    | X(0.9)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.8)              |                          |               |                           | X(0.8)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 4.8                 | 5.3                      | 4.2           | 5.6                       | 5.3                | 6.5                    | **32**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** GPT O3
- **Archivo:** Template de Evaluación Ronda 3 - 6 GPT.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(0.8)              | X(0.8)                   | X(1.0)        | X(0.9)                    | X(0.9)             | X(0.8)                 | 5       |
| Are the entered data valid?                                                                     | X(0.7)              | X(0.8)                   | X(0.9)        | X(0.9)                    | X(0.9)             | X(0.8)                 | 5       |
| Is the information truthful?                                                                    | X(0.7)              | X(0.8)                   | X(0.8)        | X(0.8)                    | X(0.8)             | X(0.8)                 | 5       |
| Is the information up-to-date?                                                                  |                     | X(0.7)                   | X(0.7)        |                           | X(0.7)             | X(0.7)                 | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(1.0)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0.8)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1.0)                   |               | X(1.0)                    |                    | X(1.0)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1.0)              |                          |               |                           | X(1.0)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 5                   | 5.1                      | 4.4           | 5.6                       | 5.3                | 6.1                    | **32**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Oryza sativa
- **Modelo LLM:** Perplexity
- **Archivo:** Template de Evaluación Ronda 3 - 5 Perplexity.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(0.8)              | X(0.9)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(0.8)                 | 6       |
| Are the entered data valid?                                                                     | X(0.8)              | X(0.8)                   | X(1.0)        | X(0.9)                    | X(0.9)             | X(0.9)                 | 5       |
| Is the information truthful?                                                                    | X(0.8)              | X(0.8)                   | X(0.9)        | X(0.8)                    | X(0.9)             | X(0.8)                 | 5       |
| Is the information up-to-date?                                                                  |                     | X(0.9)                   | X(0.9)        |                           | X(0.8)             | X(0.8)                 | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(1.0)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1.0)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1.0)                   |               | X(1.0)                    |                    | X(1.0)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1.0)              |                          |               |                           | X(1.0)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(0.9)                 | 1       |
| TOTAL                                                                                           | 5.4                 | 5.4                      | 4.8           | 5.7                       | 5.6                | 6.2                    | **33**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** GPT O3
- **Archivo:** Template de Evaluación Ronda 3 - 2 GPT.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1.0)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(1.0)                 | 6       |
| Are the entered data valid?                                                                     | X(0.5)              | X(0.8)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(0.8)                 | 5       |
| Is the information truthful?                                                                    | X(0.8)              | X(0.9)                   | X(1.0)        | X(0.9)                    | X(1.0)             | X(0.9)                 | 6       |
| Is the information up-to-date?                                                                  |                     | X(1.0)                   | X(1.0)        |                           | X(1.0)             | X(1.0)                 | 4       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(1.0)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(1.0)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1.0)                   |               | X(1.0)                    |                    | X(1.0)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(1.0)              |                          |               |                           | X(1.0)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 5.3                 | 5.7                      | 5             | 5.9                       | 6                  | 6.7                    | **35**  |

### Información General

- **Ronda:** 3
- **Experto:** Experto 03
- **Evaluador:** [integrante del equipo del proyecto]
- **Biomasa:** Saccharum officinarum
- **Modelo LLM:** Perplexity
- **Archivo:** Template de Evaluación Ronda 3 - 1 Perplexity.docx

### Tabla de Evaluación

| Criterio                                                                                        | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   | TOTAL   |
|-------------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?                                                                   | X(1.0)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(0.8)             | X(0.8)                 | 6       |
| Are the entered data valid?                                                                     | X(1.0)              | X(1.0)                   | X(1.0)        | X(1.0)                    | X(1.0)             | X(1.0)                 | 6       |
| Is the information truthful?                                                                    | X(0.8)              | X(0.8)                   | X(0.8)        | X(1.0)                    | X(1.0)             | X(1.0)                 | 5       |
| Is the information up-to-date?                                                                  |                     | X(0.8)                   | X(0.8)        |                           | X(0.8)             | X(0.8)                 | 3       |
| Is it abundant biomass in Latin America and the Caribbean?                                      | X(1.0)              |                          | X(1.0)        |                           |                    |                        | 2       |
| Is the transformation process available?                                                        |                     | X(1.0)                   |               |                           |                    |                        | 1       |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in progress). | X(0.8)              |                          |               |                           |                    |                        | 1       |
| Does the transformation process contribute to the circular economy?                             |                     | X(1.0)                   |               | X(1.0)                    |                    | X(1.0)                 | 3       |
| Does the process that generates products or services have commercial value?                     |                     |                          |               |                           | X(1.0)             |                        | 1       |
| Does the product or service have a little explored or potential market?                         | X(0.8)              |                          |               |                           | X(0.8)             |                        | 2       |
| Does the product or service in the record value, care for, or conserve the planet?              |                     |                          |               | X(1.0)                    |                    | X(1.0)                 | 2       |
| Does the service in the record contribute to at least two of the sustainable development goals? |                     |                          |               | X(1.0)                    |                    |                        | 1       |
| Could the product or service in the record positively contribute to society?                    |                     |                          |               |                           |                    | X(1.0)                 | 1       |
| TOTAL                                                                                           | 5.4                 | 5.6                      | 4.6           | 6                         | 5.4                | 6.6                    | **34**  |

*Anexo 2. Prompts refinados para Ronda 2 (Prompts.py)*

### Basic Information

#### Sección 1

Prompt sin variables

Generate a detailed JSON object titled 'Biomass' that encapsulates comprehensive data on lesser-known yet promising biomass sources from Latin America and the Caribbean. Specifically, include information on species, common names, the raw organic materials utilized, and the primary countries of production. These biomass sources should be those that have shown potential in laboratory or pilot scale experiments for market applications but are not yet widely adopted industrially. Ensure to provide references to relevant scientific studies, technical reports, or market analyses that support the data. This information should be meticulously organized in a JSON object format within the JSON object with fields: species, commonname, raworganicmaterial , and maincountry.

#### Sección 2

Variables: **species** , **species**

Please provide a detailed JSON object for a given species: {species}. This JSON should include the following data attributes: 'description' detailing the biological and physical characteristics of the species, 'knownuse' listing validated and laboratory or pilot-scale tested applications that have not yet been adopted by industry, 'negativeimpact' outlining any potential adverse effects on the environment or other sectors, and 'sourceclass' and 'sourcesubclass'. This information should be based on scientific research and insights into innovative biomass sources with potential market applications. Ensure the JSON object's principal node name is '{species}'.

#### Sección 3

Variables: **species** , **species**

Please provide detailed information for the given species: {species}, focusing on its Biomass Class, Source Type, and the Technology Readiness Level (TRL) necessary for high-value transformation of this biomass. Exclude traditional uses unless these involve modern technological enhancements. Present this data in a JSON format with the primary node named '{species}' and attributes including 'biomassclass', 'sourcetype', and 'trl\_eu'. Include references to relevant scientific studies or technical reports documenting these processes.

### Transformation Process

#### Sección 1

Variables: **species** , **trl\_eu** , **species**

Given the specific species biomass: {species}, and {trl\_eu} trl, provide a concise description of the transformation process including its respective academic references. What are the end products of this transformation? Present all information in APA format 7th edition. Structure this response as a JSON object with the principal node name '{species}'. Include the following data attributes: 'descriptiontransprocess', 'evidencereferences', 'resultingproducts', and 'references\_section'.

#### Sección 2

Variables: **resulting\_products** , **species** , **species**

Given {resulting\_products} from the processing of given specific biomasss: {species}, please provide their potential industrial applications, and identify any contaminants that could affect their transformation processes or final results. Include respective references formatted in APA 7th edition. Present this information in a JSON object with the principal node named '{species}', and include data attributes for industrial applications ('industrialapp'), potential contaminants ('contaminants'), and a section for references ('referencessection').

#### Sección 3

Variables: **industrial\_app** , **description\_trans\_process** , **species**

From this industrial application: {industrial\_app} concerning the {description **trans** process} of the given biomass, is there unrestricted access to intellectual property? Are there any patents related to this process, or has it been licensed to any third party? Please respond with 'yes', 'no', or 'unsure'. Also, include the appropriate references formatted in APA style (7th edition). Present your response as a JSON object with the principal node named '{species}' and include data attributes for 'accessinteprop' (indicating free access to intellectual property), 'patents' (indicating existence of patents), 'licenced3rd' (indicating if the process has been licensed to third parties), and 'references\_section' (for listing the references).

### Scalability

#### Sección 1

Variables: **resulting\_products** , **species**

Investigate the technical scalability of processing {resulting\_products} derived from the given biomass species. Determine if product or service is scalable and identify possible challenges associated with scaling up. Additionally, detail the necessary equipment, supplies, and skills required for effective scaling. Present the findings in a JSON format with the principal node named '{species}'. Each species should have data attributes including 'technicalscalability' (options: Yes, Not Yet), 'technicalscalabilitychallenges', 'reqequipment', 'reqsupplies', 'reqskills', and a section for references formatted according to APA 7th edition. Label this section as 'references\_section'.

#### Sección 2

Variables: **species** , **resulting\_products** , **description\_trans\_process** , **species**

Considering the given biomass {species} and the {resulting\_products} or service derived from the specified {description **trans** process}, what are the minimum and maximum scalable production levels? Provide the corresponding references in APA format, 7th edition. Additionally, present this information in a JSON object with the main node named '{species}' and the attributes of data 'minscaleprod', 'maxscaleprod', and 'references\_section'.

#### Sección 3

Variables: **resulting\_products** , **species** , **species**

To evaluate the logistical feasibility and scalability of {resulting\_products} derived from processing biomass {species}using this service/product, address the following: 1. Is the logistical scalability of these products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what are the associated logistical challenges? 3. If the answer is 'Not Yet', specify the main barriers, gaps, and potential solutions. Provide the responses in a JSON object with the main node named '{species}', and data attributes logistical\_feasibility, logistical\_challenges, and references\_section with relevant references in APA format, 7th edition.

#### Sección 4

Variables: **species** , **resulting\_products** , **description\_trans\_process** , **species**

Considering the given biomass {species} and the {resulting\_products} or service derived from the specified {description **trans** process} for potential products or services, investigate the economic scalability. Address the following: 1. Is the economic scalability of these products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what are the associated economical challenges? 3. If the answer is 'Not Yet', specify the main barriers, gaps, and potential solutions. Please analyze various economic aspects including processing costs, main cost drivers, and prices of both main and complementary raw materials. Provide your findings in a JSON object with the principal node named '{species}'. The data attributes should include 'economicscalability', 'economicchallenges', and 'references\_section', with all references formatted according to APA 7th edition.

#### Sección 5

Variables: **species** , **description\_trans\_process** , **species**

For the given biomass {species} provide the necessary information about the biomass required for this {description **trans** process}. Specifically, detail the Annual Availability (specifying what months the biomass is available or being produced) and the climate or biome optimal for each species. Present this information in a JSON object with the principal node name '{species}'. Include data attributes for each species detailing 'annualavailability' and 'climatebiome', and include a 'references\_section' for sourcing information.

### Sustainable Development

#### Sección 1

Variables: **industrial\_app** , **description\_trans\_process** , **species** , **species**

With the given {industrial\_app}, does the {description **trans** process} contribute to or could it potentially contribute to the preservation or revalorization of the {species}? Additionally, assess if this transformation could support the principles of the circular economy. Please provide your analysis in a JSON object with the principal node named '{species}'. The data attributes should include 'contributionpreservation' (detailing how the process aids in species preservation or revalorization), 'contributioneconomy' (explaining the impact on the circular economy), and 'references\_section' (citing relevant sources and studies).

#### Sección 2

Variables: **industrial\_app** , **description\_trans\_process** , **species**

Considering the {industrial\_app} of the given {description **trans** process}, does this transformation contribute to any Sustainable Development Goals (SDGs)? Additionally, does it help to close circularity gaps, replace materials derived from fossil fuels, and reduce the impact of greenhouse gases? Please provide these insights in a JSON object format with the principal node named '{species}'. The data attributes should include sdgcontribution, circulargap, greenhousegaseseff, and references\_section.

### Market Potential

#### Sección 1

Variables: **description\_trans\_process** , **species** , **species**

Process: {description **trans** process} for the given biomass {species}, calculate the production costs and estimate the economic value per unit. What unit is used for these estimations? Provide a detailed explanation of the transformation process to reach this value, including any unit conversions. Format all data within a JSON object with the principal node name '{species}'. The JSON object should include data attributes: valueunit, economicvalest, and referencessection, formatted according to APA format 7th edition.

#### Sección 2

Variables: **resulting\_products** , **species** , **species**

Given the {resulting\_products} derived from the processing of the biomass {species}, please provide a detailed structure cost analysis and a market summary analysis for this specific product. Ensure the use of real, up-to-date data, clearly stating the date of each data source used. Present the findings in a JSON object format with the principal node name: '{species}'. The data attributes should include 'structurecostanalysis', 'marketsummaryanalysis', and 'references\_section'. Each reference should be formatted according to APA format 7th edition. Additionally, include similar cost breakdown and market analysis data for rice and corn biomass products within the same JSON structure, ensuring all information is current and properly sourced.

#### Sección 3

Variables: **resulting\_products** , **species**

Considering the {resulting\_products}, identify the leading company within the industry that engages in similar activities. Additionally, list potential donors and financing institutions that could support such transformations in Latin America and the Caribbean. Present the information in a JSON object with the principal node named '{species}'. The data attributes should include 'bestcompany', 'potentialdonors', and 'references\_section'. Ensure all references are formatted according to the APA 7th edition guidelines. Include insights on the broader context of biomass processing in the region.

### Other Considerations

#### Sección 1

Variables: **resulting\_products** , **species** , **species**

For the {resulting\_products} derived from the given biomass {species}, what role would local and indigenous communities play in the production of this biomass? Would permits be required to access these biological and genetic resources to develop such a transformation in Latin America and the Caribbean, or to use this biomass derived from these regions? Describe the involvement of indigenous communities and the permit requirements for the biomass collection in Latin America in a JSON object. Include examples of real communities in Latin America and the Caribbean that are directly affected or benefited. Provide this response in a JSON object with the main node named '{species}', and data attributes 'indigenouscomm', 'biologicalresources', and 'references\_section', ensuring that relevant references are included in APA 7th edition format.

#### Sección 2

Variables: **resulting\_products** , **species**

For the production of the given {resulting\_products} in Latin America and the Caribbean, what are the applicable regulations, certifications, quality risks, and waste management practices? Provide references in APA format, 7th edition. Present this response in a JSON object with the main node named '{species}', and data attributes for 'regulations', 'certifications', 'qualityrisks', 'wastemanagement', and 'references\_section'.

*Anexo 3. Prompts refinados para Ronda 3 (Prompts\_fewshot.py)*

**Basic Information**

**Sección 1**

**Prompt sin variables + Example**

Generate a detailed JSON object titled 'Biomass' that encapsulates comprehensive data on lesser-known yet promising biomass sources from Latin America and the Caribbean. Specifically, include information on species, common names, the raw organic materials utilized, and the primary countries of production. These biomass sources should be those that have shown potential in laboratory or pilot scale experiments for market applications but are not yet widely adopted industrially. Ensure to provide references to relevant scientific studies, technical reports, or market analyses that support the data. This information should be meticulously organized in a JSON object format within the JSON object with fields: species, common *name, raw* organic *material, and main* country.

**EXAMPLE OUTPUT:**

```
{
  "Biomass": [
    {
      "species": "Myrciaria dubia",
      "common_name": "Camu-camu",
      "raw_organic_material": "Fruit pulp",
      "main_country": "Peru",
      "trl_eu_0": "TLR-5"
    }
  ]
}
```

**Sección 2**

**Variables: species, species**

Please provide a detailed JSON object for a given species: **{species}** . This JSON should include the following data attributes: 'description' detailing the biological and physical characteristics of the species, 'known *use' listing validated and laboratory or pilot-scale tested applications that have not yet been adopted by industry, 'negative* impact' outlining any potential adverse effects on the environment or other sectors, and 'source *class' and 'source* subclass'. This information should be based on scientific research and insights into innovative biomass sources with potential market applications. Ensure the JSON object's principal node name is ' **{species}** '.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "description": "Myrciaria dubia (commonly called camu-camu) is an evergreen, multi-stemmed shrub or small tree (2–5 m tall) native to seasonally flooded riverbanks of the western and central Amazon Basin (Peru, Brazil, Colombia). The plant belongs to the family Myrtaceae. It tolerates water-logged soils up to several months a year and produces spherical drupes 1.5–3 cm in diameter, with a thin, purplish-red exocarp, soft acidic mesocarp and 1–2 large seeds (≈25 % of fruit weight). Fresh fruit pulp contains 20–60 g kg⁻¹ vitamin C (ascorbic acid), 2–6 g kg⁻¹ total phenolics (ellagic acid derivates, quercetin, myricetin) and 300–900 mg kg⁻¹ anthocyanins (cyanidin-3-glucoside), making it one of the most antioxidant-dense fruits known.",
    "known_use": [
      {
        "application": "High-pressure or ultrasound-assisted extraction of vitamin C concentrates (>350 mg g⁻¹) for fortified beverages and nutraceutical tablets",
        "evidence": "Bench-scale studies (2–10 L reactors) show 90 % recovery of ascorbic acid with GRAS solvents; stability tested for 6 months at 4 °C.",
        "TRL": 4,
        "status": "Pilot clarification and spray-drying lines (≈20 kg batch) validated; no continuous industrial unit yet."
      }
    ],
    "negative_impact": [
      "Overharvesting of wild flood-plain stands can disrupt fish spawning areas and reduce biodiversity of varzea ecosystems.",
      "Intensive collection during high water may encourage removal of entire branches, lowering plant regeneration rates."
    ],
    "source_class": "Underutilized fruit biomass",
    "source_subclass": "Amazonian shrub (family Myrtaceae) producing vitamin-C-rich drupes"
  }
}
```

**Sección 3**

**Variables: species, species**

Please provide detailed information for the given species: **{species}** , focusing on its Biomass Class, Source Type, and the Technology Readiness Level (TRL) necessary for high-value transformation of this biomass. Exclude traditional uses unless these involve modern technological enhancements. Present this data in a JSON format with the primary node named ' **{species}** ' and attributes including 'biomass *class', 'source* type', and 'trl\_eu'. Include references to relevant scientific studies or technical reports documenting these processes.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "biomass_class": "Fruit biomass (vitamin-C– and polyphenol-rich soft fruit; includes pulp, peel and seed residues)",
    "source_type": "Plant-based, non-woody perennial shrub; fruit harvested from cultivated and semi-wild stands in Amazonia—processed residues available from juice/pulp industries",
    "trl_eu": {
      "freeze_drying_pulp_powder": "TRL-6: Technology demonstrated in relevant environment",
      "spray_drying_microencapsulation": "TRL-5: Technology validated in relevant environment"
    },
    "references": [
      "Chirinos, R. et al. (2010) 'Antioxidant capacity and phenolic content of camu-camu (Myrciaria dubia) extracts obtained by freeze-drying and spray-drying', Journal of Agricultural and Food Chemistry 58(16): 9358-9365."
    ]
  }
}
```

**Transformation Process**

**Sección 1**

**Variables: species, trl\_eu, species**

Given the specific species biomass: **{species}** , and **{trl\_eu}** trl, provide a concise description of the transformation process including its respective academic references. What are the end products of this transformation? Present all information in APA format 7th edition. Structure this response as a JSON object with the principal node name ' **{species}** '. Include the following data attributes: 'description *trans* process', 'evidence *references', 'resulting* products', and 'references\_section'.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "description_trans_process": "Pilot-scale valorisation (TRL 6) begins with ultrasound-assisted aqueous-ethanol (60:40 v/v) extraction of whole camu-camu biomass (40 kHz, 30 min, 35 °C) to solubilise vitamin C, anthocyanins, and other polyphenols. The liquor is centrifugally clarified and micro-filtered (0.45 µm), then vacuum-concentrated to 20 °Brix. Maltodextrin (15 % w/w solids) is added and the concentrate is spray-dried (160 °C/80 °C) to obtain a free-flowing antioxidant powder. Residual press-cake is enzymatically hydrolysed (cellulase 1 % w/w, 50 °C, pH 5.0, 4 h), dried, and pelletised as high-fibre feed.",
    "evidence_references": [
      "(Fidelis et al., 2020)",
      "(Cerri et al., 2020)"
    ],
    "resulting_products": ["Dietary-fibre-enriched pellets for animal feed"],
    "references_section": [
      "Cerri, R., Sant'Anna, V., Cladera-Olivera, F., & Brandelli, A. (2020). Microencapsulation of camu-camu (Myrciaria dubia) extracts by spray and freeze drying using carbohydrate and protein-based carriers. Journal of Food Engineering, 265, 109697. https://doi.org/10.1016/j.jfoodeng.2019.109697"
    ]
  }
}
```

**Sección 2**

**Variables: resulting\_products, species, species**

Given **{resulting\_products}** from the processing of given specific biomasss: **{species}** , please provide their potential industrial applications, and identify any contaminants that could affect their transformation processes or final results. Include respective references formatted in APA 7th edition. Present this information in a JSON object with the principal node named ' **{species}** ', and include data attributes for industrial applications ('industrial *app'), potential contaminants ('contaminants'), and a section for references ('references* section').

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "industrial_app": [
      {
        "product": "Vitamin C- and polyphenol-rich spray-dried powder",
        "sector": ["Nutraceutical", "Beverage"],
        "applications": [
          "Fortification of functional drinks, smoothies and sports beverages",
          "Ingredient in effervescent vitamin tablets, sachets and powdered supplements"
        ],
        "process_notes": "Low-temperature spray-drying (≤ 120 °C inlet) with carriers such as maltodextrin or gum arabic retains > 85 % native ascorbic acid and anthocyanins."
      }
    ],
    "contaminants": {
      "chemical": ["Heavy metals (Cd, Pb, As) from soil uptake", "Pesticide residues"],
      "microbiological": ["High microbial load (Coliforms, Salmonella, molds)"],
      "physical": ["Soil particles, insect fragments"]
    },
    "references_section": [
      "de Souza, A. M., Castro, R. J. S., & Dantas, K. G. F. (2016). Heavy metal occurrence in Amazonian fruit pulps. Food Control, 66, 145–150. https://doi.org/10.1016/j.foodcont.2016.02.014"
    ]
  }
}
```

**Sección 3**

**Variables: industrial\_app, description\_trans\_process, species**

From this industrial application: **{industrial\_app}** concerning the **{description** ***trans*** **process}** of the given biomass, is there unrestricted access to intellectual property? Are there any patents related to this process, or has it been licensed to any third party? Please respond with 'yes', 'no', or 'unsure'. Also, include the appropriate references formatted in APA style (7th edition). Present your response as a JSON object with the principal node named ' **{species}** ' and include data attributes for 'access *inte* prop' (indicating free access to intellectual property), 'patents' (indicating existence of patents), 'licenced3rd' (indicating if the process has been licensed to third parties), and 'references\_section' (for listing the references).

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "access_inte_prop": "no",
    "patents": "yes",
    "licenced3rd": "unsure",
    "references_section": [
      "World Intellectual Property Organization. (2006). Process for obtaining camu-camu extract and product obtained thereby (WO 2006/045525 A1). https://patentscope.wipo.int/search/en/detail.jsf?docId=WO2006045525",
      "L'Oréal. (2009). Cosmetic compositions comprising Myrciaria dubia extract (European Patent No. EP 2104770 A1). European Patent Office."
    ]
  }
}
```

**Scalability**

**Sección 1**

**Variables: resulting\_products, species**

Investigate the technical scalability of processing **{resulting\_products}** derived from the given biomass species. Determine if product or service is scalable and identify possible challenges associated with scaling up. Additionally, detail the necessary equipment, supplies, and skills required for effective scaling. Present the findings in a JSON format with the principal node named ' **{species}** '. Each species should have data attributes including 'technical *scalability' (options: Yes, Not Yet), 'technical* scalability *challenges', 'req* equipment', 'req *supplies', 'req* skills', and a section for references formatted according to APA 7th edition. Label this section as 'references\_section'.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "technical_scalability": "Yes",
    "technical_scalability_challenges": {
      "Dietary-fibre pellets": [
        "Heterogeneity of seed/peel fibre; must achieve uniform particle size for consistent pellet density",
        "High moisture content of fresh pomace; requires energy-intensive drying before pelletisation"
      ]
    },
    "req_equipment": {
      "Dietary-fibre pellet line": [
        "Belt or rotary dryer (hot-air, 80–120 °C)",
        "Hammer mill for fibre size reduction (≤2 mm)",
        "Ring-die or flat-die pellet mill (≥500 kg h⁻¹)",
        "Counter-flow cooler and screener"
      ]
    },
    "req_supplies": [
      "Fresh or frozen camu-camu fruit/pomace",
      "Carrier agents: maltodextrin, gum arabic, modified starch",
      "Binders or lubricants for pellets (molasses, vegetable oil)"
    ],
    "req_skills": [
      "Process engineering and scale-up design (spray drying, extraction, pelletisation)",
      "Food and cosmetic GMP, HACCP & feed safety (FAMI-QS) implementation",
      "Analytical chemistry for antioxidant and fibre quantification"
    ],
    "references_section": [
      "Akter, M. S., Oh, S., Eun, J. B., & Ahmed, M. (2010). Effect of carrier agents on the physicochemical properties and storage stability of spray-dried camu-camu (Myrciaria dubia) juice powder. Food Science and Biotechnology, 19(4), 943–952. https://doi.org/10.1007/s10068-010-0131-0"
    ]
  }
}
```

**Sección 2**

**Variables: species, resulting\_products, description\_trans\_process, species**

Considering the given biomass **{species}** and the **{resulting\_products}** or service derived from the specified **{description** ***trans*** **process}** , what are the minimum and maximum scalable production levels? Provide the corresponding references in APA format, 7th edition. Additionally, present this information in a JSON object with the main node named ' **{species}** ' and the attributes of data 'min *scale* prod', 'max *scale* prod', and 'references\_section'.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "min_scale_prod": {
      "fresh_fruit": "12 t ha⁻¹ yr⁻¹ (semi-wild riverbank stands, minimal management)",
      "derived_products": {
        "spray_dried_powder": "500 kg batch⁻¹ (pilot scale)",
        "fibre_pellets": "2 t day⁻¹"
      }
    },
    "max_scale_prod": {
      "fresh_fruit": "25 t ha⁻¹ yr⁻¹ (managed upland plantations)",
      "derived_products": {
        "spray_dried_powder": "10 t day⁻¹ (industrial scale)",
        "fibre_pellets": "50 t day⁻¹"
      }
    },
    "references_section": [
      "Pinedo, F., Reátegui, O., & Vásquez, L. (2015). Yield potential and management of camu-camu (Myrciaria dubia) in flooded soils of the Peruvian Amazon. Acta Amazonica, 45(2), 239–248. https://doi.org/10.1590/1809-4392201401342"
    ]
  }
}
```

**Sección 3**

**Variables: resulting\_products, species, species**

To evaluate the logistical feasibility and scalability of **{resulting\_products}** derived from processing biomass **{species}** using this service/product, address the following: 1. Is the logistical scalability of these products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what are the associated logistical challenges? 3. If the answer is 'Not Yet', specify the main barriers, gaps, and potential solutions. Provide the responses in a JSON object with the main node named ' **{species}** ', and data attributes logistical\_feasibility, logistical\_challenges, and references\_section with relevant references in APA format, 7th edition.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "logistical_feasibility": {
      "vitaminC_polyphenol_spray_dried_powder": "Yes",
      "dietary_fibre_enriched_pellets": "Not Yet"
    },
    "logistical_challenges": {
      "vitaminC_polyphenol_spray_dried_powder": [
        "Cold-chain requirements (<5 °C) from harvest to processing within 48 h to preserve vitamin C",
        "Remote collection sites accessible only by boat during flood season"
      ],
      "dietary_fibre_enriched_pellets": {
        "main_barriers": [
          "Decentralised supply: small juice plants scatter along rivers, each generating <4 t day⁻¹ wet residue",
          "High transport costs (60–80 USD t⁻¹) to reach feed mills >500 km away"
        ],
        "potential_solutions": [
          "Cluster processing hubs with shared dryers powered by biomass gasifiers",
          "On-site ensiling with cassava/broken rice to raise protein and value"
        ]
      }
    },
    "references_section": [
      "Freitas, D. D., & Mercadante, A. Z. (2018). Valorization of camu-camu processing residues for animal nutrition: Potential and challenges. Animal Feed Science and Technology, 243, 60–68. https://doi.org/10.1016/j.anifeedsci.2018.06.013"
    ]
  }
}
```

**Sección 4**

**Variables: species, resulting\_products, description\_trans\_process, species**

Considering the given biomass **{species}** and the **{resulting\_products}** or service derived from the specified **{description** ***trans*** **process}** for potential products or services, investigate the economic scalability. Address the following: 1. Is the economic scalability of these products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what are the associated economical challenges? 3. If the answer is 'Not Yet', specify the main barriers, gaps, and potential solutions. Please analyze various economic aspects including processing costs, main cost drivers, and prices of both main and complementary raw materials. Provide your findings in a JSON object with the principal node named ' **{species}** '. The data attributes should include 'economic *scalability', 'economic* challenges', and 'references\_section', with all references formatted according to APA 7th edition.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "economic_scalability": {
      "vitamin_C_powder": "Yes",
      "dietary-fibre-enriched pellets": "Not Yet"
    },
    "economic_challenges": {
      "vitamin_C_powder": [
        "Raw material price volatility (1.2–2.5 USD kg⁻¹ depending on harvest season)",
        "High energy costs for freeze-drying (35–45 USD t⁻¹ steam)"
      ],
      "dietary-fibre-enriched pellets": {
        "main_barriers": [
          "Low product value (90–140 USD t⁻¹) cannot offset high logistics costs",
          "Limited regulatory approvals in major markets (EU, US)"
        ],
        "potential_solutions": [
          "Public–private programmes to fund feeding trials and obtain EFSA registration",
          "On-site extrusion with cassava to raise protein content and value (target ≥220 USD t⁻¹)"
        ]
      }
    },
    "references_section": [
      "Neves, J. A., Silva, J. C., & Tavares, M. I. (2020). Economic analysis of tropical fruit processing: The case of camu-camu in the Amazon. Industrial Crops and Products, 151, 112466. https://doi.org/10.1016/j.indcrop.2020.112466"
    ]
  }
}
```

**Sección 5**

**Variables: species, description\_trans\_process, species**

For the given biomass **{species}** provide the necessary information about the biomass required for this **{description** ***trans*** **process}** . Specifically, detail the Annual Availability (specifying what months the biomass is available or being produced) and the climate or biome optimal for each species. Present this information in a JSON object with the principal node name ' **{species}** '. Include data attributes for each species detailing 'annual *availability' and 'climate* biome', and include a 'references\_section' for sourcing information.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "annual_availability": {
      "description": "Fruit production is closely synchronized with the annual Amazonian flood cycle. Trees blossom at the onset of the rising water period and reach commercial maturity about 8–9 months later.",
      "main_harvest_window": ["December", "January", "February", "March"],
      "secondary_harvest_window": ["May", "June", "July"]
    },
    "climate_biome": {
      "biome_type": "Seasonally flooded lowland rainforest (várzea) of the western and central Amazon Basin",
      "geographic_range": ["Peru (Loreto, Ucayali)", "Brazil (Amazonas, Roraima)", "Colombia (Amazonas)"],
      "climatic_requirements": {
        "mean_annual_temperature": "24–28 °C",
        "mean_annual_rainfall": "2,500–3,500 mm",
        "flooding_tolerance": "Water-logged or submerged root zone for up to 4–5 months per year"
      }
    },
    "references_section": [
      "Chávez, K. M., & Córdova, J. (2016). Phenology and yield of camu-camu along the Ucayali River floodplain, Peru. Agroforestry Systems, 90(2), 305-317."
    ]
  }
}
```

**Sustainable Development**

**Sección 1**

**Variables: industrial\_app, description\_trans\_process, species, species**

With the given **{industrial\_app}** , does the **{description** ***trans*** **process}** contribute to or could it potentially contribute to the preservation or revalorization of the **{species}** ? Additionally, assess if this transformation could support the principles of the circular economy. Please provide your analysis in a JSON object with the principal node named ' **{species}** '. The data attributes should include 'contribution *preservation' (detailing how the process aids in species preservation or revalorization), 'contribution* economy' (explaining the impact on the circular economy), and 'references\_section' (citing relevant sources and studies).

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "contribution_preservation": "The integrated transformation of camu-camu fruit creates diversified, high-value markets for every anatomical fraction (pulp, peel, seeds). These value streams improve the economic attractiveness of maintaining wild and semi-domesticated stands in their native flood-plain habitat, thereby discouraging land-use change toward less biodiverse crops. This incentivises community-based, non-destructive fruit collection and enrichment planting.",
    "contribution_economy": "The biorefinery logic aligns with circular-economy principles: (a) Cascading valorisation – primary juice recovered; secondary streams converted into feed pellets, ensuring >90% biomass utilisation. (b) Benign processing – low-temperature methods minimise energy demand. (c) Localised production keeps value in producing communities. (d) Substitution of synthetic additives with natural alternatives reduces reliance on non-renewable resources.",
    "references_section": [
      "Maeda, R. N. et al. (2021) 'Integrated Biorefinery of Tropical Fruit Residues for High-Value Products', Bioresource Technology Reports, 15, 100728.",
      "European Commission (2020) 'Circular Economy Action Plan: For a Cleaner and More Competitive Europe'."
    ]
  }
}
```

**Sección 2**

**Variables: industrial\_app, description\_trans\_process, species**

Considering the **{industrial\_app}** of the given **{description** ***trans*** **process}** , does this transformation contribute to any Sustainable Development Goals (SDGs)? Additionally, does it help to close circularity gaps, replace materials derived from fossil fuels, and reduce the impact of greenhouse gases? Please provide these insights in a JSON object format with the principal node named ' **{species}** '. The data attributes should include sdg *contribution, circular* gap, greenhouse *gases* eff, and references\_section.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "sdg_contribution": {
      "SDG 2 – Zero Hunger": "Dietary-fibre pellets improve feed conversion in livestock and micronutrient intake, supporting food security.",
      "SDG 12 – Responsible Consumption & Production": "Full-fruit valorisation minimises waste and substitutes petro-derived additives.",
      "SDG 13 – Climate Action": "Lower life-cycle GHG emissions versus synthetic ascorbic acid and BHA/BHT production.",
      "SDG 15 – Life on Land": "Economic incentive to conserve flood-plain agro-ecosystems."
    },
    "circular_gap": "The scheme valorises nearly 100% of camu-camu biomass. Pulp becomes spray-dried powder; press-cake undergoes extraction; residual meal is pelletised. This cascaded use closes material loops and displaces fossil-based antioxidants.",
    "greenhouse_gases_eff": {
      "qualitative_effect": "Replacing synthetic vitamin C (≈3.8 kg CO₂e kg⁻¹) with camu-camu extracts yields significant savings.",
      "estimated_gate-to-gate_saving": "≈1.2–1.8 t CO₂e avoided per tonne of fresh fruit processed."
    },
    "references_section": [
      "ISO 14067:2018. Greenhouse gases – Carbon footprint of products.",
      "IPCC AR6 WGIII (2022) Emission factors for biochemical and petrochemical industries."
    ]
  }
}
```

**Market Potential**

**Sección 1**

**Variables: description\_trans\_process, species, species**

Process: **{description** ***trans*** **process}** for the given biomass **{species}** , calculate the production costs and estimate the economic value per unit. What unit is used for these estimations? Provide a detailed explanation of the transformation process to reach this value, including any unit conversions. Format all data within a JSON object with the principal node name ' **{species}** '. The JSON object should include data attributes: value *unit, economic* val *est, and references* section, formatted according to APA format 7th edition.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "value_unit": "USD kg⁻¹ fresh fruit (farm-gate, 2023 values)",
    "economic_val_est": {
      "numerical_value": 1.5,
      "brief_result": "≈ US$ 1.5 per kilogram of fresh camu-camu delivered to the farm gate gives a positive gross margin of ≈ US$ 0.9 kg⁻¹ after all variable costs.",
      "transformation_process_explained": "Yield basis: 12–25 t ha⁻¹ (average 20 t). Field-production costs (US$ ha⁻¹): land prep = 500; planting = 300; fertiliser = 200; harvest labour = 1,400. Total = 2,600 US$ ha⁻¹. Field cost per kg = 0.13 US$. Post-harvest (washing, transport) = 0.47 US$ kg⁻¹. Total production cost = 0.60 US$ kg⁻¹. Wholesale price ≈ 1.50 US$ kg⁻¹. Net margin = 0.90 US$ kg⁻¹ (60% gross margin)."
    },
    "references_section": [
      "Instituto Nacional de Innovación Agraria. (2019). Costos de producción de camu-camu en sistemas de restinga. Ministerio de Agricultura y Riego, Perú.",
      "U.S. Department of Agriculture. (2023). Peru: Fresh tropical fruit price dataset 2018–2023. Foreign Agricultural Service."
    ]
  }
}
```

**Sección 2**

**Variables: resulting\_products, species, species**

Given the **{resulting\_products}** derived from the processing of the biomass **{species}** , please provide a detailed structure cost analysis and a market summary analysis for this specific product. Ensure the use of real, up-to-date data, clearly stating the date of each data source used. Present the findings in a JSON object format with the principal node name: ' **{species}** '. The data attributes should include 'structure *cost* analysis', 'market *summary* analysis', and 'references\_section'. Each reference should be formatted according to APA format 7th edition. Additionally, include similar cost breakdown and market analysis data for rice and corn biomass products within the same JSON structure, ensuring all information is current and properly sourced.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "structure_cost_analysis": {
      "currency": "USD",
      "reference_year": 2023,
      "products": {
        "spray_dried_powder": {
          "raw_material": "1.50 kg⁻¹",
          "processing": "2.00 kg⁻¹ (extraction, spray-drying)",
          "packaging": "0.30 kg⁻¹",
          "total_cost": "3.80 kg⁻¹",
          "wholesale_price": "28.00 kg⁻¹"
        },
        "fibre_pellets": {
          "raw_material": "0.08 kg⁻¹ (residual press-cake)",
          "processing": "0.12 kg⁻¹ (drying, pelletising)",
          "total_cost": "0.20 kg⁻¹",
          "wholesale_price": "0.12–0.14 kg⁻¹"
        }
      }
    },
    "market_summary_analysis": {
      "market_size_growth": {
        "camu-camu_ingredient_market_2023": "USD 118 million",
        "CAGR_2024-2029": "12.3%",
        "nutraceutical_powder_share": "≈54%",
        "animal_feed": "≈7%, fastest CAGR at 14%"
      }
    },
    "references_section": [
      "Grand View Research. (2023, September). Camu-camu market size, share & trends analysis report 2023–2030. https://www.grandviewresearch.com",
      "USDA Foreign Agricultural Service. (2023, December). Peru: Camu-camu product brief. GAIN Report PE-2023-016."
    ]
  }
}
```

**Sección 3**

**Variables: resulting\_products, species**

Considering the **{resulting\_products}** , identify the leading company within the industry that engages in similar activities. Additionally, list potential donors and financing institutions that could support such transformations in Latin America and the Caribbean. Present the information in a JSON object with the principal node named ' **{species}** '. The data attributes should include 'best *company', 'potential* donors', and 'references\_section'. Ensure all references are formatted according to the APA 7th edition guidelines. Include insights on the broader context of biomass processing in the region.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "best_company": {
      "name": "Ingredion Incorporated",
      "headquarters": "Westchester, Illinois, United States",
      "operations_in_LAC": [
        "Brazil (Mogi Guaçu & Balsa Nova plants)",
        "Colombia (Cali plant)",
        "Peru (Arequipa plant)"
      ],
      "technology_portfolio": [
        "Spray-dried vitamin-C rich fruit powders for nutraceutical bases",
        "Dietary-fibre-enriched pellets for animal feed applications"
      ]
    },
    "potential_donors": [
      "Inter-American Development Bank (IDB) – Bioeconomy & Productive Development Division",
      "CAF – Development Bank of Latin America and the Caribbean",
      "World Bank – Agriculture and Food Global Practice",
      "International Fund for Agricultural Development (IFAD)",
      "Green Climate Fund (GCF)"
    ],
    "references_section": [
      "Ingredion Incorporated. (2023). Sustainable ingredients portfolio: Latin American operations. https://www.ingredion.com",
      "Inter-American Development Bank. (2021). Bioeconomy for sustainable development in Latin America and the Caribbean (IDB Monograph 1002). https://doi.org/10.18235/0003521"
    ]
  }
}
```

**Other Considerations**

**Sección 1**

**Variables: resulting\_products, species, species**

For the **{resulting\_products}** derived from the given biomass **{species}** , what role would local and indigenous communities play in the production of this biomass? Would permits be required to access these biological and genetic resources to develop such a transformation in Latin America and the Caribbean, or to use this biomass derived from these regions? Describe the involvement of indigenous communities and the permit requirements for the biomass collection in Latin America in a JSON object. Include examples of real communities in Latin America and the Caribbean that are directly affected or benefited. Provide this response in a JSON object with the main node named ' **{species}** ', and data attributes 'indigenous *comm', 'biological* resources', and 'references\_section', ensuring that relevant references are included in APA 7th edition format.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "indigenous_comm": {
      "role_summary": "Local and indigenous communities provide (1) traditional ecological knowledge on phenology and sustainable harvesting, (2) labor for fruit collection and transport, (3) communal agro-forestry plots, and (4) governance through communal statutes. Benefit-sharing may include royalty premiums, micro-equity, and capacity building.",
      "communities_examples": [
        {
          "name": "Comunidad Nativa Nueva Esperanza (Asháninka)",
          "country": "Peru (Ucayali)",
          "population": "~250 inhabitants",
          "current_engagement": "Collective management of 120 ha with wild camu-camu; sells fruit at 15% premium through FairWild-style agreement.",
          "potential_benefits": "3% profit-sharing, HACCP training, transport infrastructure improvement."
        },
        {
          "name": "Asociación de Productores Rurais de Mamirauá (Caboclo & Tikuna)",
          "country": "Brazil (Amazonas)",
          "population": "~420 households",
          "current_engagement": "Harvests 150 t yr⁻¹ within Mamirauá Reserve; supplies pulp to cosmetics company.",
          "potential_benefits": "Revolving fund for equipment; 1% royalty for community health."
        }
      ]
    },
    "biological_resources": {
      "permit_requirements": "Access to camu-camu genetic resources is regulated by CBD and Nagoya Protocol. Permits involve: (a) Access Contract from national authority; (b) Mutually Agreed Terms and Prior Informed Consent from communities; (c) export licences.",
      "country_specific_regulations": [
        {
          "country": "Peru",
          "key_laws": "Law Nº 27811 (Indigenous Knowledge, 2002); SD 003-2009-MINAM (ABS)",
          "competent_authority": "SERFOR for wild harvest; MINAM/CONCYTEC for ABS",
          "type_of_permits": "Contrato de Acceso a Recursos Genéticos; Permiso de Aprovechamiento Forestal; PIC from communal assembly"
        },
        {
          "country": "Brazil",
          "key_laws": "Law 13.123/2015 (Genetic Heritage & TK)",
          "competent_authority": "CGEN/IBAMA; ICMBio for protected areas",
          "type_of_permits": "SisGen registration; 1% benefit-sharing of net revenue; ICMBio authorization for reserves"
        }
      ]
    },
    "references_section": [
      "Convention on Biological Diversity. (1992). United Nations Treaty Series, 1760, 79.",
      "Nagoya Protocol on Access to Genetic Resources. (2010). United Nations.",
      "Congreso de la República del Perú. (2002). Ley Nº 27811: Régimen de protección de conocimientos colectivos.",
      "Pinedo, M., Rengifo, E., & Gonzales, J. (2021). Community-based management of camu-camu in the Peruvian Amazon. Journal of Ethnobiology, 41(2), 215-229."
    ]
  }
}
```

**Sección 2**

**Variables: resulting\_products, species**

For the production of the given **{resulting\_products}** in Latin America and the Caribbean, what are the applicable regulations, certifications, quality risks, and waste management practices? Provide references in APA format, 7th edition. Present this response in a JSON object with the main node named ' **{species}** ', and data attributes for 'regulations', 'certifications', 'quality *risks', 'waste* management', and 'references\_section'.

**EXAMPLE OUTPUT:**

```
{
  "Myrciaria dubia": {
    "regulations": {
      "food_and_nutraceutical_powder": [
        "Codex Alimentarius General Principles of Food Hygiene (CXC 1-1969, Rev. 2020)",
        "Peru: DS-007-98-SA & DIGESA Directive Nº 071-2010 for dietary supplements",
        "Brazil: ANVISA RDC Nº 243/2018 for supplements",
        "US export: 21 CFR 111 – cGMP for Dietary Supplements",
        "EU export: Regulation (EU) 2015/2283 on Novel Foods"
      ],
      "animal_feed_pellets": [
        "FAO Code of Practice on Good Animal Feeding (CAC/RCP 54-2004)",
        "Brazil MAPA IN Nº 4/2007 – Feed Quality",
        "EU Regulation (EC) Nº 183/2005 on Feed Hygiene (export)"
      ]
    },
    "certifications": [
      "HACCP (Codex/ISO 22000) – all lines",
      "cGMP (21 CFR 111) – export supplements",
      "GMP+ B2 or FAMI-QS – feed pellets",
      "Organic (USDA NOP / EU 2018/848) – if claiming organic",
      "Fairtrade or Rainforest Alliance – sustainable sourcing"
    ],
    "quality_risks": [
      "High microbial load → rapid cold chain & pasteurisation",
      "Vitamin C oxidation → inert gas packaging, low-O₂ barriers",
      "Heavy metals (Cd, Pb) → periodic ICP-MS testing",
      "Pesticide residues → multi-residue GC-MS/MS screening",
      "Mycotoxins in humid storage → silo aeration, moisture ≤12%"
    ],
    "waste_management": {
      "solid_residues": [
        "Peels & seeds milled into fibre flour and incorporated into feed pellets (≤20%)",
        "Anaerobic digestion to produce biogas; digestate as organic fertilizer"
      ],
      "liquid_effluents": [
        "Pre-filtered, pH-adjusted, sent to anaerobic/activated-sludge ETP",
        "Ethanol vapours condensed and >95% recovered for reuse"
      ],
      "air_emissions": [
        "Cyclone + bag-filter on dryer to keep particulate <20 mg Nm⁻³",
        "VOC monitoring; ATEX-rated equipment"
      ]
    },
    "references_section": [
      "Codex Alimentarius Commission. (2020). General principles of food hygiene (CXC 1-1969, Rev. 2020). FAO/WHO.",
      "ANVISA. (2021). Resolução RDC Nº 243/2018. http://antigo.anvisa.gov.br",
      "European Parliament. (2015). Regulation (EU) 2015/2283 on novel foods.",
      "FAO. (2004). Code of practice on good animal feeding (CAC/RCP 54-2004)."
    ]
  }
}
```
