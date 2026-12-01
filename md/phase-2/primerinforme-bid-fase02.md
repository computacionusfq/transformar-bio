---
title: "Adopción de GenAI para identificación de oportunidades de biomasa"
phase: "2"
type: "pdf"
date: "2026-06-09"
original: "raw/phase-2/primerinforme-bid-fase02.pdf"
conversion: "docling 2.139.0 (tablas e imágenes)"
redactions: 0
images: 7
images_withheld: 0
selection: "Informe inicial de la Fase 2 (entregable aprobado)"
generated_by: "scripts/antecedentes/publicar_wp3.py"
---

# Adopción de GenAI para identificación de oportunidades de biomasa

*Original: [`primerinforme-bid-fase02.pdf`](../../raw/phase-2/primerinforme-bid-fase02.pdf)*
## REPORTE INICIAL DE RESULTADOS

Adopción de GenAI en la Identificación de oportunidades para el aprovechamiento de biomasa en productos de valor

Proceso de selección # RG-T4005-P014

![Figura 1: fotografía](img/primerinforme-bid-fase02/fig-01.webp)

## NOVIEMBRE 26, 2024

UNIVERSIDAD SAN FRANCISCO DE QUITO USFQ Quito, Ecuador

![Figura 2: logotipo](img/primerinforme-bid-fase02/fig-02.webp)

I REPORTE RESULTADOS Proceso de selección # RG-T4005-P014 | Página 1

## Tabla de contenidos

| TABLA DE CONTENIDOS .......................................................................................................................... 2       | TABLA DE CONTENIDOS .......................................................................................................................... 2       |
|--------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------|
| PRESENTACIÓN ....................................................................................................................................... 3 | PRESENTACIÓN ....................................................................................................................................... 3 |
| 1.                                                                                                                                                     | METODOLOGÍA Y PLAN DE TRABAJO ............................................................................................... 4                        |
| 2.                                                                                                                                                     | ANÁLISIS ......................................................................................................................................... 7   |
| 3.                                                                                                                                                     | DISEÑO E IMPLEMENTACIÓN ......................................................................................................... 13                   |
| 4.                                                                                                                                                     | EVALUACIÓN ................................................................................................................................. 24        |
| 5.                                                                                                                                                     | CONCLUSIONES ............................................................................................................................. 26          |
| A.                                                                                                                                                     | ANEXOS ........................................................................................................................................ 28     |

## Presentación

El proyecto RG-T4005. Adopción de Inteligencia Artificial generativa para la identificación de oportunidades para el aprovechamiento y transformación de biomasa en productos de valor liderado por el Banco Interamericano de Desarrollo (BID), a través de la iniciativa Ciencias, Tecnología e Innovación para proteger la biodiversidad de la cuenca amazónica, tiene como objetivo el estudiar el uso de modelos largos de lenguaje (inteligencia artificial generativa) para la extracción de información de utilidad para alimentar el portal Transformar.bio, proyecto previamente impulsado por el Banco en el proyecto (RG-T3439).

En junio del 2024, la Universidad San Francisco de Quito USFQ presentó una propuesta técnica y económica para ejecutar este proyecto que, tras un proceso de evaluación por parte del Banco, fue aprobado para implementación desde agosto del 2024. Ambas partes suscribieron un contrato de prestación de servicios el 29 de agosto del 2024.

El equipo consultor de la Universidad San Francisco de Quito USFQ, pone a consideración del Banco el primer reporte de resultados que refleja las siguientes actividades clave, contenidas en los términos de referencia que se anexan al contrato en curso:

1. Metodología y Plan de Trabajo para llevar a cabo el proyecto.
2. Evaluación de Modelos Grandes de Lenguaje tanto de código abierto como de código propietario.
3. Metodología de Ingeniería de Prompts para obtener información acorde al contenido de Transformar.bio.
4. Rúbrica de evaluación por expertos de Oportunidades Generadas por Inteligencia Artificial Generativa (GenAI).
5. Incremento de oportunidades de transformación de biomasa por expertos.

Este documento es el primer entregable de acuerdo con la propuesta técnica aprobada por el Banco, que consiste en tres paquetes de trabajo: a) Análisis, Diseño e Implementación de una herramienta de GenAI; b) Resultado del proceso de validación manual por expertos, y, c) Generación de documentos para el portal Transformar.bio. La Figura 1 resume las actividades clave del proyecto.

## Actividades clave

Figura 1. Camino hacia la innovación de la transformación de Biomasa

![Figura 3: dibujo técnico](img/primerinforme-bid-fase02/fig-03.webp)

## 1. Metodología y Plan de Trabajo

Esta sección detalla la metodología y el plan de trabajo a seguir en el marco de esta consultoría cuyo objetivo principal es enriquecer la base de datos de Transformar.bio mediante la aplicación de herramientas de Inteligencia Artificial Generativa (GenAI). El propósito es identificar oportunidades para transformar recursos biológicos en productos y servicios de valor económico, validarlas a través de un proceso manual por expertos, y asegurar la continuidad operativa de la plataforma hasta octubre de 2025.

La metodología de trabajo se estructura bajo un enfoque ágil (agile), que permite la incorporación continua de tareas a un backlog en función de las prioridades y objetivos del proyecto. Este esquema asegura la flexibilidad y adaptabilidad necesarias para abordar los retos técnicos y organizativos, garantizando la entrega de tres productos clave a lo largo del ciclo de vida del proyecto:

1. Un esquema de uso de GenAI para la generación de oportunidades de transformación de Biomasa.
2. Nuevos registros, tanto generados por expertos, como aquellos validados mediante revisión manual por expertos a la base de datos de Transformar.bio.
3. Una aplicación para generar múltiples oportunidades basadas en el mejor modelo o mejores modelos para ser incorporados en el esquema de la plataforma Transformar.bio.

El plan de trabajo se organiza en tres paquetes (uno por sprint), con fases y tareas específicas diseñadas para alcanzar los objetivos del proyecto en los plazos establecidos, tal como se describió preliminarmente en la propuesta técnica aprobada para este proyecto. Se consideran 32 semanas de trabajo efectivas, desde la fecha de arranque del proyecto al 29 de agosto del 2024. Cada paquete, culmina con entregables parciales que serán sometidos a revisión por la contraparte en el Banco.

A continuación, se describen los elementos principales de la metodología y el plan de trabajo, con énfasis en las actividades y entregables previstos en cada fase. El proyecto se desarrollará siguiendo los principios de la metodología ágil, lo que incluye: Backlog Dinámico: para gestión de tareas, las cuáles son ordenadas y actualizadas periódicamente. Entregas Iterativas: en donde cada paquete de trabajo produce entregables incrementales que son evaluados por la contraparte en el Banco. Revisión y Mejora Continua: Las retroalimentaciones se incorporan rápidamente, mejorando el uso o la incorporación de nuevas estrategias de prompting para extraer información de modelos GenAI, mejorando así los resultados generados. Adicionalmente, se agregan actividades de comunicación por sprint, para cubrir actividades de difusión del trabajo durante el desarrollo del proyecto.

## Sprint 1: Análisis, Diseño e Implementación de Herramienta de GenAI. - el primer sprint

articula las actividades (a y b) de los términos de referencia:

- a. Análisis y Comprensión del Contexto: Revisar fuentes de datos primarias y secundarias, incluyendo literatura científica, bases de datos de biomasa y casos de estudio en bioeconomía. Identificar las herramientas y tecnologías actualmente utilizadas para la transformación de biomasa, evaluando su compatibilidad con GenAI. Definir requerimientos específicos de información, funcionalidades y resultados esperados para la herramienta de GenAI.
- b. Diseño e Implementación del Sistema GenAI: Revisar modelos GenAI (open source y comerciales), evaluando su capacidad para generar entradas relevantes. Analizar estrategias de Prompt Engineering para condicionar a los modelos seleccionados

con datos del dominio para la extracción de información relevante. Definir un modelo de datos estándar para presentar la información extraída de distintos modelos. Ejecutar pruebas con los primeros conjuntos de datos para verificar el rendimiento del sistema.

- o Primer Informe: resumen de actividades del análisis, diseño e implementación de Herramienta de GenAI. Fecha de entrega 26 de noviembre 2024.
- o Comunicación: primer podcast de comunicación de los objetivos, modelos de lenguaje seleccionados, pruebas iniciales de generación y conclusiones iniciales. Fecha de realización: semana del 6 de enero 2024.

Sprint 2: Diseño e Implementación de un esquema de pruebas. - el segundo sprint articula la actividad (c) de los términos de referencia:

- c. Validación Manual de Registros Preliminar: Definir criterios de validación y protocolos de revisión manual, utilizando como base los criterios de calidad de la información para Curadores del portal Transformar.bio. Evaluar la calidad de los registros generados por la herramienta GenAI. Convocar un panel de expertos para la revisión manual, con énfasis en la precisión, relevancia y utilidad de las oportunidades generadas. Registrar lecciones aprendidas y áreas de mejora para ajustar los modelos GenAI.
2. o Informe Intermedio: resumen de actividades del diseño e implementación de un esquema de pruebas. Fecha de entrega: 10 de febrero 2025.
3. o Comunicación: segundo podcast de comunicación sobre el proceso de evaluación, el criterio de expertos sobre la calidad de información extraída de modelos de GenAI. Conclusiones iniciales de los mejores modelos. Fecha de realización: semana del 24 de febrero 2025.

Sprint 3: Validación de nuevas oportunidades y Mantenimiento. - Finalmente, el tercer sprint articula las actividades (d y e) de los términos de referencia, así como el cierre del proyecto:

- d. Validación Manual de Registros a ser subidos en la plataforma: Incorporar mejoras basadas en la retroalimentación de expertos y en los resultados del esquema de validación. Generar nuevos registros y someterlos a revisión manual para garantizar su calidad antes de ser integrados en la plataforma. Integrar los registros validados en la plataforma, priorizando aquellos con mayor impacto en la bioeconomía de la Cuenca Amazónica.
- e. Mantenimiento y operatividad: Monitoreo continuo de la infraestructura técnica, garantizando la estabilidad y disponibilidad de la plataforma. Asignación de fondos para cubrir costos de servicios en la nube y resolución de incidencias técnicas.
3. o Informe Final: resumen de actividades del proceso de validación de nuevas oportunidades y mantenimiento. Fecha de entrega: 24 de marzo 2025.
4. o Comunicación: tercer podcast de comunicación que resuma las fases del proyecto, resultados parciales y conclusiones. Fecha de realización: semana del 7 de abril 2025.

La Figura 2. resume las etapas secuenciales en un diagrama de flujo para la ejecución del proyecto: definición de objetivos, selección de modelos y pruebas, recopilación y análisis de datos, propuesta metodología, evaluación y refinado de prompts, análisis de limitaciones, programación de herramientas técnicas y software; y, la implementación y validación de oportunidades.

Figura 2. Secuencia de Etapas del Proyecto.

![Figura 4: diagrama de flujo](img/primerinforme-bid-fase02/fig-04.webp)

## 2. Análisis

## A. MODELOS GRANDES DE LENGUAJE

Los Modelos Grandes de Lenguaje (LLMs) son sistemas de inteligencia artificial diseñados para procesar y generar texto en lenguaje natural. Estos modelos son el resultado de avances significativos en la inteligencia artificial, el aprendizaje profundo y la computación a gran escala. Los LLMs son modelos de aprendizaje profundo entrenados en grandes volúmenes de texto para realizar tareas relacionadas con el lenguaje, como generación de texto, traducción, respuesta a preguntas y análisis de sentimientos. Estos modelos son capaces de comprender y generar texto coherente en múltiples idiomas, adaptándose a diversos contextos y dominios.

La característica distintiva de los LLMs es su tamaño, medido en términos de la cantidad de parámetros que contienen. Los parámetros son las variables que el modelo ajusta durante el entrenamiento para aprender patrones en los datos. Modelos como GPT-3 (175 mil millones de parámetros) y GPT-4 han demostrado que un mayor número de parámetros puede mejorar significativamente el rendimiento en tareas de lenguaje.

Los LLMs se basan en la arquitectura de Transformers, introducida por Vaswani et al. (2017) en el paper Attention Is All You Need 1 . Los Transformers son redes neuronales que utilizan mecanismos de atención para procesar secuencias de datos, permitiendo a los modelos enfocar su atención en partes relevantes de la secuencia mientras procesan información.

Los principales componentes en un LLM son:

- ∞ Embeddings: Representaciones vectoriales de palabras o tokens que capturan información semántica.
- ∞ Atención Autoregresiva: Permite al modelo predecir la siguiente palabra en una secuencia basada en el contexto previo.
- ∞ Capas de Transformador: Bloques compuestos de mecanismos de autoatención y redes neuronales feedforward que se apilan para formar modelos de gran profundidad.

Los LLMs generan texto mediante un proceso llamado modelado de lenguaje autoregresivo, donde cada palabra o token se predice secuencialmente. Dado un contexto inicial, el modelo calcula la probabilidad de ocurrencia de la siguiente palabra utilizando distribuciones de probabilidad. Esto les permite generar texto de manera coherente y contextualmente relevante.

El rendimiento de los LLMs se mide en tareas específicas mediante métricas como perplejidad, que evalúa la capacidad del modelo para predecir secuencias de texto. El entrenamiento de los LLMs implica optimizar miles de millones de parámetros usando grandes volúmenes de datos textuales y recursos computacionales significativos. Para este entrenamiento es importante la recolección de grandes volúmenes de datos (Datasets de Entrenamiento) que incluyen libros, artículos, páginas web, y más. Algunos datasets de ejemplo son: Common Crawl, Wikipedia y OpenWebText. El proceso de entrenamiento de los LLMs consta de varias etapas. En primer lugar, se realiza un preentrenamiento autosupervisado, en el que el modelo aprende patrones generales del lenguaje utilizando tareas como la predicción de la siguiente palabra o el enmascarado de tokens, optimizando la pérdida de entropía cruzada. Posteriormente, se lleva a cabo un ajuste fino supervisado, que adapta el modelo a tareas específicas mediante conjuntos de datos etiquetados. Finalmente, en algunos casos, el modelo pasa por una etapa de ajuste adicional mediante aprendizaje por refuerzo con retroalimentación humana (RLHF), que permite refinar su comportamiento alineándolo con las preferencias humanas. Finalmente, este proceso requiere una gran Infraestructura Computacional como son clústeres de GPU/TPU de alta capacidad y sistemas distribuidos para manejar la carga computacional.

1 Vaswani, A., Shazeer, N., Parmar, N., Uszkoreit, J., Jones, L., Gomez, A. N., &amp; Polosukhin, I. (2017). Attention is all you need. Advances in Neural Information Processing Systems, 30. Disponible en: https://arxiv.org/abs/1706.03762

Los primeros modelos grandes de lenguaje fueron introducidos por investigadores de OpenAI, Google y Facebook: T5 (Text-to-Text Transfer Transformer): Google (2019) 2 , BERT (Bidirectional Encoder Representations from Transformers): Google AI Language (2018) 3 , GPT (Generative Pretrained Transformer): OpenAI (2018) 4 . Estos modelos sentaron las bases para el desarrollo de modelos más grandes y avanzados, como GPT-3, BERT Large, GPT-4, LLaMA, entre otros.

Los LLMs se pueden clasificar en: modelos autoregresivos como GPT, que generan texto secuencialmente; modelos bidireccionales como BERT, que consideran el contexto tanto anterior como posterior en la secuencia; y, modelos secuencia a secuencia como T5, que convierten un tipo de texto en otro (usados para traducción). Los LLMs tienen una amplia gama de aplicaciones en el ámbito del procesamiento de lenguaje natural (PLN) como es la traducción automática, análisis de sentimientos y resúmenes automáticos. De igual manera, sus usos se extienden a la creación de asistentes virtuales en aplicaciones empresariales y personales, creación de contenido para textos en distintos dominios como el marketing, redacción técnica y literatura creativa. En educación son utilizados como herramientas personalizadas de tutoría y generación de contenido educativo. Finalmente, son herramientas utilizadas en investigación y desarrollo para asistir la exploración científica y el análisis de datos.

Los LLMs pueden ser accedidos de distintas maneras, desde el acceso a través de servicios en la nube que incluye interfaces de usuario en plataformas como AWS (Amazon Web Services), Azure, Google Cloud, OpenAI, Claude, Perplexity, etc; como, a través de implementaciones Open Source como las que proporciona Hugging Face. Sin embargo, en particular, para usos a través de aplicaciones, tanto de forma comercial como en soluciones open source existen APIs (Application Programming Interface) como las de OpenAI (GPT), Google Cloud (PaLM), Microsoft Azure OpenAI, Perplexity, Claude, Ollama, etc.

## B. CÓDIGO ABIERTO

2 Raffel, C., Shazeer, N., Roberts, A., Lee, K., Narang, S., Matena, M., … &amp; Liu, P. J. (2020). Exploring the limits of transfer learning with a unified text-to-text transformer. Journal of Machine Learning Research, 21, 1-67. Disponible en: https://arxiv.org/abs/1910.10683

3 Devlin, J., Chang, M. W., Lee, K., &amp; Toutanova, K. (2018). BERT: Pre-training of deep bidirectional transformers for language understanding. arXiv preprint arXiv:1810.04805. Disponible en: https://arxiv.org/abs/1810.04805

4 Radford, A., Narasimhan, K., Salimans, T., &amp; Sutskever, I. (2018). Improving language understanding by generative pre-training. OpenAI. Disponible en: https://cdn.openai.com/research-covers/languageunsupervised/language\_understanding\_paper.pdf

Los Modelos Grandes de Lenguaje Código Abierto (Open Source) representan una revolución en el campo del procesamiento del lenguaje natural. Permiten que las tecnologías de vanguardia estén disponibles para la investigación, la educación y aplicaciones empresariales, ofreciendo alternativas accesibles y transparentes a los modelos propietarios.

Los LLMs Open Source 5 son modelos cuyos pesos, código y arquitecturas están disponibles públicamente. Esto permite a cualquier persona, desde investigadores hasta desarrolladores, utilizarlos, personalizarlos y optimizarlos para tareas específicas. A diferencia de los modelos cerrados, éstos LLMs priorizan la transparencia y la accesibilidad, fomentando la colaboración comunitaria y promoviendo el uso ético de la inteligencia artificial.

Dentro de los actores más importantes en el ecosistema open source tenemos a:

- ∞ Hugging Face 6 : que proporciona un vasto repositorio de modelos y herramientas, como Transformers y Diffusers.
- ∞ EleutherAI 7 : es la comunidad responsable de GPT-Neo, GPT-J y GPT-NeoX, diseñados como alternativas abiertas a GPT-3.
- ∞ BigScience 8 : es la iniciativa colaborativa que desarrolló Bloom, uno de los primeros modelos multilingüe.
- ∞ Meta AI 9 (empresa madre de Facebook): Lanzó LLaMA, un modelo eficiente y accesible para investigación que ha generado algunos de los modelos open source más populares y robustos.
- ∞ Stability AI 10 : Creadores de StableLM, enfocados en eficiencia y accesibilidad.
- ∞ MosaicML 11 : Proporciona herramientas para entrenar y optimizar LLMs de manera eficiente.

Entrenar un LLM requiere una combinación de grandes volúmenes de datos, infraestructura computacional y tiempo. Aunque los modelos open source están disponibles gratuitamente, su entrenamiento inicial es muy costoso. En cuanto a datos, existen costos asociados a la recopilación, limpieza y preprocesamiento de datos. En cuanto a infraestructura computacional y su tiempo de uso durante entrenamiento, requiere clústeres de GPU/TPU en el orden de miles o cientos de miles de dispositivos conectados. Por lo que, entrenar un modelo con decenas de miles de millones de parámetros puede costar entre $500,000 y $5 millones, dependiendo del tiempo y los recursos utilizados 12 . Lo que constituye una limitante económica importante para nuevos grupos nuevos que quieran participar del ecosistema de la Inteligencia Artificial Generativa.

Las empresas que entrenan estos modelos, los ofrecen a través de licencias open source, que juegan un papel crucial en la distribución y uso de modelos grandes de lenguaje (LLMs). Estas licencias definen los términos bajo los cuales los modelos y su código asociado pueden ser utilizados, modificados y redistribuidos. Existen varios tipos de licencias, desde aquellas que permiten un uso muy abierto hasta otras que imponen ciertas restricciones, como la no utilización con fines comerciales. La Tabla 1 incluye un listado de los LLMs open source más populares con el número de parámetros que utilizan, el año de lanzamiento y la licencia open source utilizada. La Tabla 2 incluye una descripción y características clave de los tipos de licencia open source. Esta última tiene que ser considerada como un resumen no exhaustivo, sobre todo porque cada tipo de licencia tiene un esquema de versiones que se encuentra en actualización permanente. La Iniciativa Open Source 13 mantiene un registro de las licencias open source más utilizadas.

5 En este documento, el término open source se utiliza para referirse a modelos de lenguaje que tienen pesos abiertos (open weights), aunque cabe destacar que existe un debate en la comunidad sobre si calificarlos como open source. Modelos como LLAMA, por ejemplo, no revelan información completa sobre las fuentes de datos utilizadas en su entrenamiento, lo que cuestiona su carácter plenamente abierto. Esta simplificación tiene el propósito de facilitar la lectura y comprensión del texto.

[6 https://huggingface.co/docs/hub/en/models-the-hub](https://huggingface.co/docs/hub/en/models-the-hub)

[7 https://github.com/EleutherAI](https://github.com/EleutherAI)

[8 https://huggingface.co/bigscience/bloom](https://huggingface.co/bigscience/bloom)

[9 https://arxiv.org/abs/2302.13971](https://arxiv.org/abs/2302.13971)

[10 https://github.com/Stability-AI](https://github.com/Stability-AI)

[11 https://github.com/mosaicml](https://github.com/mosaicml)

12 Li, Z., et al. (2020). Cost Analysis for Training Large AI Models. Proceedings of the Machine Learning Conference.

Tabla 1. Comparación de Modelos de Lenguaje de Código Abierto

| LLM Open Source   | Parámetros        |   Año Lanzamiento | Licencia                                            |
|-------------------|-------------------|-------------------|-----------------------------------------------------|
| Bloom             | 176 Mil Millones  |              2022 | RAIL (Responsible AI License)                       |
| Falcon 180B       | 180 Mil Millones  |              2023 | Apache License 2.0 (But with modified restrictions) |
| OPT-175B          | 175 Mil Millones  |              2022 | Non-commercial research license                     |
| XGen-7B           | 7 Mil Millones    |              2023 | Apache License 2.0                                  |
| BERT              | 342 Millones      |              2018 | Apache License 2.0                                  |
| Ernie             | 260 Mil Millones  |              2023 | Apache License 2.0                                  |
| Gemma             | 2billon - 7billon |              2024 | Apache License 2.1                                  |
| Llama             | 65 Mil Millones   |              2023 | Non-commercial research license                     |
| Mistral           | 7 Mil Millones    |              2023 | Apache 2.0 License                                  |
| Phind             | 70 Mil Millones   |              2022 | Not public disclousure                              |

Tabla 2. Licencias Open Source Utilizadas en el desarrollo y distribución por LLMs.

| Licencia                     | Descripción                                                                                        | Características Clave                                                                                      |
|------------------------------|----------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------|
| MIT                          | Licencia permisiva que permite usar, modificar y redistribuir el software con pocas restricciones. | - Uso comercial permitido. - Requiere mantener la atribución al autor original.                            |
| Apache 2.0                   | Permite el uso, modificación y redistribución, pero incluye una cláusula de patente.               | - Protección frente a demandas de patentes. - Uso comercial permitido. - Requiere atribución.              |
| GPL (General Public License) | Licencia copyleft que requiere que las derivaciones del software también estén bajo GPL.           | - Fuerte viralidad: cualquier software derivado debe ser GPL. - Uso comercial permitido con restricciones. |

| Licencia                                               | Descripción                                                                                                      | Características Clave                                                                              |
|--------------------------------------------------------|------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------|
| LGPL (Lesser GPL)                                      | Similar a GPL, pero permite que el software se enlace con código propietario.                                    | - Menos restrictiva que GPL. - Uso comercial permitido con enlaces dinámicos.                      |
| Creative Commons Attribution (CC BY)                   | Permite el uso libre, siempre que se dé crédito al autor.                                                        | - No tiene restricciones de uso comercial. - Compatible con otros proyectos abiertos.              |
| Creative Commons Attribution- NonCommercial (CC BY-NC) | Similar a CC BY, pero restringe el uso comercial.                                                                | - No se permite el uso comercial. - Requiere atribución.                                           |
| OpenRAIL                                               | Licencia diseñada específicamente para IA, permite el uso, modificación y distribución con restricciones éticas. | - Enfocada en el uso ético. - Puede prohibir usos específicos como generación de contenido dañino. |

Finalmente, en cuanto al acceso a través de lenguajes de programación a modelos Open Source, Ollama 14 es una aplicación que ofrece una variedad muy extensa de modelos de inteligencia artificial generativa. Sus modelos están optimizados para realizar análisis, generación de texto y facilita las interacciones automáticas con interfaces de usuario. El desarrollo de Ollama 15 es liderado por cerca de 370 especialistas en inteligencia artificial, aprendizaje profundo y experiencia de usuario, a través de la comunidad en GitHub que lleva el mismo nombre. Ollama ofrece una API (Interfaz de Programación de Aplicaciones) que permite integrar sus capacidades en sistemas externos. Esto facilita su uso en aplicaciones personalizadas, automatización de procesos y plataformas interactivas.

## C. CÓDIGO PROPIETARIO

Los Modelos Grandes de Lenguaje (LLMs) Propietarios han sido fundamentales para el avance de la Inteligencia Artificial. A diferencia de los modelos open source, los modelos propietarios son desarrollados y controlados por empresas, quienes generalmente restringen el acceso a través de licencias comerciales o servicios en la nube. Estos modelos suelen estar a la vanguardia en términos de capacidad, rendimiento y escala.

Estos modelos se ofrecen generalmente a través de APIs comerciales o plataformas específicas, y se utilizan en una amplia gama de aplicaciones comerciales. Dentro de sus características clave de estos LLMs tenemos:

- ∞ Acceso limitado: los usuarios acceden a través de servicios o licencias específicas.
- ∞ Escalabilidad y optimización: suelen ser los más avanzados en términos de rendimiento.
- ∞ Soporte comercial: ofrecen garantías de calidad, soporte técnico y mejoras continuas.

Dentro de los actores más importantes en el ecosistema de LLMs propietarias tenemos a:

[14 https://ollama.com](https://ollama.com/)

[15 https://github.com/ollama/ollama](https://github.com/ollama/ollama)

- ∞ OpenAI 16 : Pionera en el desarrollo de LLMs comerciales con GPT-3 y GPT-4. Sus modelos son accesibles a través de la API de OpenAI y la integración con Microsoft Azure.
- ∞ Google 17 : Creadora de BERT, T5 y Bard. Google utiliza sus modelos en productos como Google Search, Translate y Cloud AI.
- ∞ Anthropic 18 : Fundada por ex-empleados de OpenAI, desarrolla Claude, enfocado en la seguridad y la alineación con valores humanos.
- ∞ Microsoft 19 : Colabora con OpenAI y ha desarrollado LLMs para integrar en productos como Azure OpenAI y Copilot en GitHub.
- ∞ Meta (Facebook) 20 : Aunque también produce LLMs open source (como LLaMA), Meta ha desarrollado modelos propietarios integrados en sus plataformas como Instagram y Facebook.
- ∞ Amazon Web Services (AWS) 21 : Ofrece Amazon Bedrock, una plataforma para integrar modelos de lenguaje en aplicaciones comerciales.

La Tabla 3 muestra algunos de los LLMs propietarios más populares, el año de lanzamiento y el costo aproximado por millón de tokens tanto de entrada como de salida.

Tabla 3. Comparación de Modelos de Lenguaje Propietarios

| LLM Propietarios     | Parámetros      |   Año Lanzamiento | Licencia    | Costo por 1M Tokens Input   | Costo por 1M Tokens Output   |
|----------------------|-----------------|-------------------|-------------|-----------------------------|------------------------------|
| GPT4(o) 22           | Unk. Aprox 100T |              2023 | Propietario | USD 2.5                     | USD 10                       |
| Perplexity 23        | Unkown          |              2022 | Propietario | USD 1                       | USD 1                        |
| Gemini 1.5 Pro 24    | Unkown          |              2023 | Propietario | USD 1.25                    | USD 5                        |
| Claude 3.5 Sonnet 25 | Unkown          |              2023 | Propietario | USD 3                       | USD 15                       |
| Claude 3 Opus 26     | Unkown          |              2023 | Propietario | USD 15                      | USD 75                       |
| Jamaba Instruct      | Unkown          |              2023 | Apache 2.0  | USD 0.7                     | USD 0.8                      |
| DeepSeek v2 27       | Unkown          |              2023 | Propietario | USD 0.14                    | USD 0.28                     |

## 3. Diseño e Implementación

En esta sección se detalla el flujo de trabajo implementado para extraer información sobre oportunidades de transformación de biomasa utilizando diferentes modelos grandes de lenguaje. Los datos obtenidos serán posteriormente curados y revisados por expertos para evaluar los resultados de cada modelo y determinar cuál cumple mejor con los objetivos propuestos.

En cuanto a las tecnologías elegidas para la fase de implementación, se eligieron los modelos propietarios más reconocidos por diferentes criterios, como son: Open GPT, Perplexity, y Claude. De igual manera, seleccionamos Ollama como Hub de interacción con modelos open source y seleccionamos, de momento, aquellos que constan con buena reputación en los rankings disponibles de modelos: Mixtral, Llama 3.1 y Qwen. Vale aclarar, que por la versatilidad de Ollama y el diseño de la herramienta desarrollada probar otros modelos open source es una tarea sencilla de realizar.

## A. PROMPT ENGINEERING

El prompt engineering es una estrategia que permite extraer información de un modelo grande de lenguaje a través de construir requerimientos de texto (prompts) de manera efectiva sobre una temática o interés particular. En esta estrategia se debe tomar en cuenta que modificar la estructura, directrices, parafraseo, etc. impactan de manera directa en el comportamiento de los modelos 28 .

Es así como, este proceso de prompt engineering inició, determinando la información que se requiere extraer para los campos del portal Transformar.bio por especie y oportunidad de transformación de biomasa y con ello, se crearon los prompts visibles en la Tabla 4. Además, estos prompts fueron optimizados con el objetivo de reducir su tamaño, dado que el costo computacional de estos modelos depende del número de tokens procesados. Un token es una unidad básica de texto, que puede representar una palabra, parte de una palabra o incluso un caracter, dependiendo de cómo el texto sea segmentado por el modelo. Este procesamiento ocurre tanto al introducir un prompt al modelo (entrada) como al generar o extraer texto del modelo (salida). Los tokens son representaciones de texto con los que son alimentados los modelos de GenAI. Estos son calculados automáticamente por los diferentes API de cada modelo. Estos tokens y su tamaño se deben tomar en cuenta ya que sobre ellos está calculado el costo para cada petición como se muestra en la Tabla 3.

Asimismo, se tomó en cuenta el contexto que tiene que ser retroalimentado al LLM para la generación en secuencia de secciones posteriores en el flujo. Como es por ejemplo el caso de cada especie, ya que cada transformación de biomasa está determinada por la especie de la que proviene. Tomando en cuenta esto se inició el proceso de automatización como se puede visualizar en la Figura 3. Luego de algunas pruebas con diferentes modelos se visualizó que por la manera en la que respondían los LLMs, era mejor cambiar de acercamiento a cómo obtener las diferentes transformaciones ya que en muchas ocasiones el código se veía detenido por diferentes causas entre ellas caracteres inesperados o errores en el formato de la respuesta. Entre las soluciones a estos problemas se optó por incluir restricciones en los prompts para obtener una mayor similitud con la información requerida por el portal.

28 Chen, B., Zhang, Z., Langrené, N., &amp; Zhu, S. (2024). Unleashing the potential of prompt engineering in large language models: A comprehensive review. arXiv. Disponible en: https://doi.org/10.48550/arXiv.2310.14735

Además de las restricciones en los prompts, elegimos el formato de representación de datos JSON (JavaScript Object Notation) para las respuestas programáticas de los modelos con el afán de facilitar el resto de interacciones programáticas con el modelo como con el portal de Transformar.bio. Finalmente, con el objetivo de extraer información de calidad cada prompt está diseñado con la premisa que además incluya la información de las fuentes sobre las que se está basando para con esto enriquecer la información en el portal y facilitar el proceso de curación respectiva de los datos.

## B. SELECCIÓN DE MODELOS

Se realizó un análisis comparativo de los modelos generativos disponibles, evaluando aspectos como precio, rendimiento, requerimientos de hardware, licencias de uso, número de parámetros y la existencia o no de un API. Dentro de esta comparación se tomó en cuenta probar el funcionamiento tanto de los GenAI propietarios como los Open Source para realizar una comparación justa además de verificar los alcances de cada uno de estos LLMs. Para hacer uso de los GenAI más relevantes hasta el momento se analizó a profundidad a los 10 mejores tanto de Open Source, como propietarios basándonos en los diferentes benchmarks disponibles como LMArena de HugginFace 29 . Asimismo, se tomó en cuenta la factibilidad de probar estos modelos a través de un API, tomando en cuenta que el objetivo era automatizar las pruebas y tener resultados homogéneos sobre los cuales se realizarán calificaciones y así determinar el modelo que cumple con los objetivos de este proyecto de manera satisfactoria. Tras el análisis, se llegó al consenso de hacer uso de OpenAI GPT, Perplexity, Claude, Mixtral, Llama 3.1 y Qwen.

## C. DISEÑO DE FLUJO DE LOS PROMPTS

Tras la creación de los prompts se procedió a crear flujos los cuáles automatizan el proceso de creación de respuestas por parte de los diferentes modelos creando así una matriz de respuestas para su respectiva curación por expertos humanos. Estos flujos se dividen en dos etapas tras las pruebas, el flujo inicial busca conseguir todos los prompts por especie de forma secuencial, creando todas las transformaciones por especie en bloque, mientras que el segundo flujo completa la generación de toda una transformación de forma secuencial, para luego generar otra. Estos se pueden visualizar en las Figuras 4 y 5. Asimismo, constan de diferentes etapas, las cuales coinciden con las diferentes secciones dentro del portal Transformar.bio. Cada una de estas secciones tiene requerimientos de información diferente, por esta razón se optó por separar los prompts para cada una de las secciones.

29 LM Arena. (n.d.). Leaderboard. Retrieved November 23, 2024. Disponible en: https://lmarena.ai/leaderboard

## D. IMPLEMENTACIÓN Y PRUEBAS

Tras el diseño del primer flujo se procedió a codificar el mismo para poder realizar pruebas a mayor escala y con diferentes modelos de una manera más sencilla. Para esto se escogió Python como lenguaje de programación para construir esta aplicación y sobre esta se crearon los diferentes métodos y prompts a utilizar. En particular, se definió una interfaz de programación para abstraer la complejidad de acceso de cada LLM, de forma que la conexión con LLMs propietarios y aquellos open source (a través de Ollama) se ejecutan de forma equivalente en el proceso de generación. Una vez finalizada la primera versión de la aplicación se realizaron diferentes pruebas de manera iterativa siguiendo un esquema de prueba (generación) y error (validación).

Tras este ejercicio, se encontró que en algunas ocasiones los modelos podían devolver información que no cumpla con el formato JSON o que esté mal formada. Por este motivo se decidió crear otro flujo de generación, como se puede ver en la Figura 4, con el objetivo de no detener el proceso de generación por errores y así recopilar la mayor cantidad de información posible de cada modelo. Es así, como el nuevo flujo permite ejecutar en secuencia por especie cada transformación y de ser exitoso el proceso de generación obtener documentos válidos desde el modelo.

La Figura 3 muestra el proceso de generación del primer flujo utilizando OpenAI GPT para una lista de especies y productos resultado del proceso de transformación. En este esquema de generación se observa el objeto JSON creado a partir del siguiente prompt (Tabla 4, ítem 6): "From this industrial\_app, is there free access to intellectual property regarding of the transformation process, is there any patents on the process or has it been licenced to any Third-Party? Answer yes, no or unsure. Include its respective references in APA format 7th edition. Provide this answer in a json object principal node name: species and the data attributes access\_inte\_prop, patents, licenced3rd, references\_seccion3. ".

```
"specie": "Musa spp. (Banana husks)", "intellectual_property_access": "The process of extracting banana fibers for textiles and biocomposites is still in development and subject to various patents. There are open-source technologies for small-scale extraction, but large-scale commercial ete tilogies for s applications are often patent-protected., "patents licensing": "Several patents exist for enzymatic and mechanical extraction of banana fibers, often held by private companies or research institutions. Some processes have been licensed to third-party manufacturers for textile and biocomposite applications:, "references": [ "Lee, M. (2021). Advances in enzyme-assisted fiber extraction from banana waste. Green Materials", *Garcieda, J. A. 2019). Biocomposites from banana fiber: Mechanical and chemical processes for fiber extraction. Journal of Biocomposites."] "intellectual_property_access: "Bioethanol production from com husks is widely patented, particularly regarding the enzyme technologies used in the hydrolysis and fermentation processes. Some patents have been licensed to energy companies "patents_licensing": "There are numerous patents covering the enzymatic conversion of corn residues to bioethanol, held by both private companies and public institutions. The bioplastic transformation process is also licensed to several packaging and "Mart\u0Oednez, R. (2020). Bioconversion of corn husks to bioethanol: Enzyme technologies. Renewable Energy Journal", "Wang, T. (2022). Polysaccharide-based bioplastics from corn residues. Journal of Renewable Polymers." "specie": "Oryza sativa (Rice husks)", "intellectual_property_access": "Technologies for silica extraction from rice husks are mature and widely patented. However, there is open access to certain low-cost biochar technologies for soil conditioning and carbon sequestration.;, "patents_licensing": "Numerous patents exist on the extraction of silica nanopartides from rice husks, with licenses held by concrete manufacturers and industrial material producers. Biochar technologies, particularly for smaller-scale agricultural use, are often open-source", "references": [ "Jadhav, S. (2021). High-value silica extraction from rice husk combustion. Materials Science Journal:, 'Zhao, P. (2020). Biochar production from rice husks: Process optimization and applications. Journal of Clean Energy." ""specie": "Cocos nucifera (Coconut husks)", "intellectual_property_access": "Coir fiber extraction technologies are generally not heavily patented, and many smaller-scale technologies are open-source. However, the production of activated carbon from coconut husks is covered by patents., "patents_licensing": "Several companies hold patents on the activation processes for carbon derived from coconut husks. These patents are often licensed for use in water filtration and energy storage technologies.", "references": [ *Singh, R. (2021). Activated carbon from coconut husks: Production and environmental applications. Journal of Environmental Materials:, "Patel, D. 2022). Coir fiber extraction and biocomposite applications. Composite Materials Joumal." "specie": " Saccharum officinarum (Sugarcane bag asse)", "intellectual_property_access": "Bioethanol production from sugarcane bagasse is subject to many patents, particularly regarding the enzymatic processes. Bioenergy technologies, such as combustion in boilers, are more open but may still require licenses for commercial-scale applications", "patents_licensing": "Many patents are held by biofuel companies for the enzymatic breakdown of lignocellulosic materials into ethanol. Bagasse-to-bioenergy technologies are typically licensed to industrial plants that operate at large scales.", "references": [ *Souza, R. (2020). Bioethanol production from sugarcane bagasse: Advances in hydrolysis technologies. Journal of Bioenergy", "Silva, A. (2021). Sugarcane bagasse for bioenergy production: Technological innovations. Energy Research Journal."]
```

Figura 3. Ejemplo de respuesta generada por OpenAI GPT a través de la API.

Figura 4. Flujo de automatización, los prompts solicitados al GenAI y las respuestas esperadas. Proceso en bloque: todos los prompts por sección para cada especie.

![Figura 5: calendario](img/primerinforme-bid-fase02/fig-05.webp)

Figura 5. Flujo de automatización, los prompts solicitados al GenAI y las respuestas esperadas. Proceso secuencial: todos los prompts por cada especie.

![Figura 6: calendario](img/primerinforme-bid-fase02/fig-06.webp)

Tabla 4. Descripción a profundidad de los requerimientos de Transformar.bio, el prompt utilizado para un atributo de entrada (input) y los campos de respuesta esperados (output).

![Figura 7: tabla](img/primerinforme-bid-fase02/fig-07.webp)

| Transformar.bio                                                                                                             | Prompt                                                                                                                                                                                                                                                                                                                                                                                                                                                                    | Input          | Output                                                                                    |
|-----------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------|-------------------------------------------------------------------------------------------|
| Basic Information Species Common Names Name of Raw Organic Material Location 1                                              | Return a table with specie, common names, the name of the raw organic material, and the main country it is mainly produced of Natural Biomass, from Vegetable plaiting materials, vegetable products not elsewhere specified or included from Agricultural residues from the subclass Husks from Latin America and the Caribbean? Please this information as a json object with fields (table name Biomass): species, common_name, raw_organic_material, and main_country |                | Species Common Name Raw Organic Material Main Country of Production                       |
| Brief Biomass Description Broadly Known use or transformation Current Negative Impact if any Source Class Source Subclass 2 | Given species, give me the biomass Description, known use or transformation, any negative impact and Source Class and source Subclass. Provide this answer in a json object principal node name: species and the data attributes description, known_use, negative_impact, source_class, source_subclass.                                                                                                                                                                  | Species        | Biomass Description Known Use Negative Impact Source Class/Subclass                       |
| Biomass Class Source Type Technology Readiness Level (TLR-EU) 3                                                             | Taking in account species give me the Biomass Class Source Type and the readiness of the technology needed to make a high value transformation of this biomass possible. Do not include traditional uses of the biomass except if the method includes some level of modern technological application. Provide this answer in a json object principal node name: species and the data attributes biomass_class, source_type, tlr_eu.                                       | Species        | Biomass Class Source Type TLR-EU                                                          |
| Brief Description of the Transformation Process Documentary Evidence Resulting Product or Service Transformation Process 4  | Given species, biomass and tlr_eu give me a brief description of the Transformation Process with it's respective references and what is the result. Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: species and the data attributes description_trans_process, evidence_references, resulting_products, references_seccion1.                                                                      | Species TLR-EU | Description of the transformation process Evidence / References Resulting Product/Service |

| Transformar.bio                                                                                                                                        | Prompt                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  | Input                                                      | Output                                                                    |
|--------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------|---------------------------------------------------------------------------|
| Industrial Applications Are there any contaminant materials that could affect the transformation process or resulting product? 5                       | Given resulting_products give me Industrial Applications and if there's any contaminant that could affect the transformation process or result. Include it's respective references in APA format 7th edition.Provide this answer in a json object having as principal node name: species and the data attributes industrial_app, contaminants, references_seccion2.                                                                                                                     | Industrial Applications Resulting Product/ Service Species | Contaminants                                                              |
| Is there free access to the intellectual property? Are there any patents associated to this process? Has this patent been licensed to a Third-Party? 6 | From this industrial_app, is there free access to intellectual property regarding of the transformation process, is there any patents on the process or has it been licenced to any Third-Party? Answer yes, no or unsure. Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: species and the data attributes access_inte_prop, patents, licenced3rd, references_seccion3.                                         | Industrial Applications Species                            | Free Access to intellectual property Patents Licenced to 3rd Party?       |
| Technical Scalabilit y Technical Scalability Challenges Req. Equipment Req. Supplies Req. Skills Scalability 7                                         | resulting_products with this service/product, is it technically Scalable? if yes what would the challenges be? What about the equipment, supplies and skills required to make it possible?Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: species and the data attributes technical_scalability (Yes, Not Yet), technical_scalability_challenges, req_equipment, req_supplies, req_skills, references_seccion1. | Resulting Product/ Service Species                         | Technical Scalability Challenges Req. Equipment Req. Supplies Req. Skills |
| Minimal Scale Production [Value/Unit] Maximum Production Volume [Value/Unit] 8                                                                         | resulting_products with this service/product, what would be the minimal scale production and the maximum production Volume. Include it's respective references in APA format 7th editionProvide this answer in a json object principal node name: species and the data attributes min_scale_prod, max_scale_prod, references_seccion2.                                                                                                                                                  | Resulting Product/ Service Species                         | Min Scale Prod Max Scale Prod                                             |

| Transformar.bio                                                                                                                                                                          |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       | Prompt                             | Input                                                    | Output                                                           |
|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------|----------------------------------------------------------|------------------------------------------------------------------|
| Logistical Scalabilit y Logistical Scalability Challenges                                                                                                                                | resulting_products with this service/product, is there a logistical Scalability feasibility? (Yes, Not yet), if yes, what would be it's challenges?If not yet, please specify the main barriers, gaps and possible solutions. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: species and the data attributes logical_stability, logistical_challenges, references_seccion3.                                                                                                   | Resulting Product/ Service Species | Logistical Scalability Logistical Scalability Challenges | 9                                                                |
| Economic Scalabilit y Economic Scalability Challenges                                                                                                                                    | resulting_products for this service/product, is there a economical Scalability feasibility? Please consider various aspects as processing cots, main cost drivers, main and complementary raw material prices. if yes, what would be it's challenges? If not yet, please specify the main barriers, gaps and possible solutions. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: species and the data attributes economic_stability, economic_challenges, references_seccion4. | Resulting Product/ Service Species |                                                          | Economic Scalability Economic Challenges 10                      |
| Annual Availabilit y Climate or Biome                                                                                                                                                    | species for this specie, for the biomass needed for this transformation process tell me the Annual Availability (what months the biomass is available or being produced) and the climate or biome for it.Provide this answer in a json object principal node name: species and the data attributes annual_av, references_seccion5.                                                                                                                                                                                                                    | Species                            |                                                          | Anual Availability Climate/Biome 11                              |
| Does this transformation contribute or could to the conservation of the species? Does the transformation contribute or could contribute to the circular economy? Sustainable Development | With this industrial_app, does this transformation contribute or could contribute to the preservation or revalorization of the species and Could it Contribute to the circular economy? Provide this answer in a json object principal node name: species and the data attributes contribution_preservation, contribution_economy, references_seccion1.                                                                                                                                                                                               | Industrial Application Species     |                                                          | Contribution to the preservation of Specie Contribute Economy 12 |

| Transformar.bio                                                                                                                                                           |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             | Prompt                                            | Input                                                                                 |   Output |
|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------|---------------------------------------------------------------------------------------|----------|
| Does this transformation contribute to any SDGs? Does it close circularity gaps? Does it replace materials of fossil fuel origin? Does it reduce greenhouse gases effect? | With this industrial_app, does this transformation contribute to any ODS? Also does it close circularity gaps, replace materials of fuel origin and reduce greenhouse gases effect? Provide this answer in a json object principal node name: species and the data attributes ods_contribution, circular_gap, greenhouse_eff, references_seccion2.                                                                                                                                          | Industrial Application Species                    | ODS Contribution Circularity Gaps Replace Materials of Fuel Origin Greenhouse Effects |       13 |
| Production Costs Estimation Economic Value per Unit Estimation Market Potential                                                                                           | Process: description_trans_process. How much would the production cost and how much would be the economic Value per Unit Estimation? What unit is used for the estimation? Include a detailed explanation of the Transformation to reach that value, including unit conversions. Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: species and the data attributes value_unit, economic_val_est, references_seccion1. | Description of the transformation process Species | Value per Unit Economic Value per Unit Est.                                           |       14 |
| Structure Costs Analysis Market Analysis Summary                                                                                                                          | With this resulting_products, what would be the structure cost analysis and the market summary analysis for this product? Use real data and include the date of the data source. Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: species and the data attributes structure_cost_an, market_analysis_sum, references_seccion2.                                                                                       | Resulting Product/ Service Species                | Structure Cost Analysis Market Analysis Summary                                       |       15 |
| Best Companies in the Industry Potential Donors and Financing Institutions                                                                                                | With this resulting_products, what is the best company in the industry that is doing something similar and give me potential donors and financing institutions to develop such transformation in Latin America and the Caribbeans. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: species and the data attributes best_company, potential_donors, references_seccion3.                                              | Resulting Product/ Service Species                | Best Company Potential Donors/ Financial Institutions                                 |       16 |

17

18

## Transformar.bio

## Prompt

## Input

## Output

## Other Considerations

- Role of local and indigenous communities in the production, collection and/or transformation of biomass.
- Permits needed for access to biological and genetic resources
- Regulations
- Certifications
- Quality Risks
- Waste Management

For this resulting\_products, what would be the role of the local and indigenous communities in the production of the biomass, would we need permits to access this biological and genetic resources to develop such transformation in Latin America and the Caribbeans or to use biomass derived from Latin America and the Caribbeans. Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: specie and the data indigenous\_comm, biological\_resources, references\_seccion1.

For this resulting\_products, what are the regulations, certifications, quality risks and waste management around this product to develop such transformation in Latin America and the Caribbeans or to use the raw material biomass derived from Latin America and the Caribbeans? Provide references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data regulations, certifications, quality\_risks and waste\_management, references\_seccion2.

- Resulting Product/ Service
- Specie
- Resulting Product/ Service
- Specie
- Role of local and indigenous communities
- Biological and Genetic Resources
- Regulations
- Certifications
- Quality Risks
- Waste Management

## 4. Evaluación

El proceso de evaluación se basa en el esquema de curación desarrollado para el portal Transformar.bio combinado con las seis categorías de datos: Información Básica, Proceso de Transformación, Escalabilidad, Desarrollo Sostenible, Potencial de Mercado y Otras Consideraciones. Este esquema asegura que los datos compartidos sean comprensibles, relevantes y alineados con los objetivos de sostenibilidad y comercialización del portal.

Para esto, vale recordar el papel de los curadores en el portal, que fue concebido como el grupo de personas fundamentales para mantener la credibilidad y calidad de la información en la plataforma. Según el Quality Data Guide 30 , los curadores deben asegurarse de que los registros cumplan con estándares mínimos de calidad, evaluando aspectos como la legibilidad, la validez y la actualidad de los datos. Además, deben verificar que cada registro incluya una descripción adecuada del proceso de transformación y su relevancia técnica, económica, social y ambiental.

El esquema de evaluación se basa en un enfoque de dos niveles:

- ∞ Verificación Básica (Nivel I):
- o Revisión de ortografía, gramática y la correcta asignación de campos.
- o Confirmación de que los datos son legibles y válidos.
- ∞ Evaluación Detallada (Nivel II):
- o Clasificación de las contribuciones según su madurez tecnológica (TRL).
- o Evaluación de la viabilidad técnica, económica, ambiental y social de las propuestas

Para el fin de evaluar las oportunidades generadas automáticamente utilizando GenAI, hemos construido una matriz (Tabla 5) que será utilizada por expertos en transformación de biomasa para evaluar y seleccionar los mejores registros generados. Además, se realizarán pruebas para validar los documentos más prometedores, asegurando que cumplen con los estándares más altos de calidad y pertinencia.

## B. MATRIZ DE EVALUACIÓN

Tabla 5. Matriz de Evaluación para Oportunidades generadas por GenAI.

|                                         | Basic Information   | Transformation Process   | Scalability   | Sustainable Development   | Market Potential   | Other Considerations   |   TOTAL |
|-----------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| Are the entered data legible?           | X                   | X                        | X             | X                         | X                  | X                      |       6 |
| Are the entered data valid?             | X                   | X                        | X             | X                         | X                  | X                      |       6 |
| Is the information truthful?            | X                   | X                        | X             | X                         | X                  | X                      |       6 |
| Is the information up-to-date?          |                     | X                        | X             |                           | X                  | X                      |       4 |
| Is it abundant biomass in Latin America | X                   |                          | X             |                           |                    |                        |       2 |

|                                                                                          | Basic Information   | Transformation Process   |   Scalability | Sustainable Development   | Market Potential   | Other Considerations   |   TOTAL |
|------------------------------------------------------------------------------------------|---------------------|--------------------------|---------------|---------------------------|--------------------|------------------------|---------|
| and the Caribbean?                                                                       |                     |                          |               |                           |                    |                        |         |
| Is the transformation process available?                                                 |                     | X                        |               |                           |                    |                        |       1 |
| Does it have a TRL equal to or greater than three? (to determine if it is a level in     | X                   |                          |               |                           |                    |                        |       1 |
| progress). Does the transformation process contribute to the circular economy?           |                     | X                        |               | X                         |                    | X                      |       3 |
| Does the process that generates products or services have commercial value?              |                     |                          |               |                           | X                  |                        |       1 |
| Does the product or service have a little explored or potential market?                  | X                   |                          |               |                           | X                  |                        |       2 |
| Does the product or service in the record value, care for, or conserve the planet?       |                     |                          |               | X                         |                    | X                      |       2 |
| Does the service in the record contribute to at least two of the sustainable development |                     |                          |               | X                         |                    |                        |       1 |
| goals? Could the product or service in the record positively contribute to               |                     |                          |               |                           |                    | X                      |       1 |
| society? TOTAL                                                                           | 6                   | 6                        |             5 | 6                         | 6                  | 7                      |         |

## 5. Conclusiones

La implementación de una metodología ágil para el desarrollo de herramientas de GenAI aplicadas a la bioeconomía ha demostrado ser adecuada para abordar la complejidad inherente al proyecto. La estructura en tres sprints ha permitido:

- ∞ Una iteración continua sobre los prompts y las estrategias de extracción de información.
- ∞ La incorporación oportuna de la retroalimentación de expertos en el dominio.
- ∞ La adaptación flexible a los desafíos técnicos emergentes durante la implementación.
- ∞ La generación de entregables incrementales que facilitan la validación temprana de los resultados.

El proyecto ha evidenciado que la aplicación exitosa de GenAI en dominios especializados como la transformación de biomasa requiere una integración profunda entre:

- ∞ Experiencia técnica en inteligencia artificial y en prompt engineering.
- ∞ Conocimiento científico especializado en bioeconomía, botánica y biotecnología.
- ∞ Comprensión de los requisitos de calidad y de la estructura de datos del portal Transformar.bio.
- ∞ Capacidad de curación y validación por parte de expertos en el dominio.

El análisis comparativo de seis modelos de lenguaje (OpenAI GPT, Perplexity, Claude, Mixtral, Llama 3.1 y Qwen) ha revelado diferencias sustanciales en:

- ∞ Capacidad de seguimiento de instrucciones estructuradas: Los modelos propietarios mostraron una mayor adherencia a las restricciones de formato JSON y a las especificaciones detalladas de los prompts.
- ∞ Calidad y precisión de la información científica: Se observaron variaciones en la capacidad de los modelos para generar información técnica precisa sobre especies, procesos de transformación y aplicaciones de biomasa.
- ∞ Generación de referencias bibliográficas: La confiabilidad de las fuentes citadas varió considerablemente entre los modelos, siendo algunos propensos a generar referencias ficticias o imprecisas (fenómeno de "alucinación").
- ∞ Costos operativos: Los modelos propietarios presentan costos variables por millón de tokens (entre USD 1-75), mientras que los modelos open source a través de Ollama ofrecen una alternativa económicamente viable para escenarios de alto volumen.

La adopción de JSON como formato estándar para las respuestas de los modelos ha demostrado ser una decisión acertada que proporciona:

- ∞ Estructuración de datos: facilita el procesamiento automático y la integración con sistemas de bases de datos.
- ∞ Legibilidad para la revisión humana: permite a los curadores revisar de forma eficiente la información generada.
- ∞ Interoperabilidad: Simplifica la integración futura con la plataforma Transformar.bio.

Sin embargo, se han identificado desafíos técnicos relevantes:

- ∞ Caracteres especiales problemáticos: Algunos modelos generan caracteres no válidos en JSON (comillas mal escapadas, saltos de línea no manejados, caracteres de control Unicode).
- ∞ Inconsistencias en la estructura: No todos los modelos respetan de forma consistente la estructura de campos definida en los prompts.
- ∞ Validación necesaria: Se requiere un proceso de validación sintáctica previo a la curación por parte de expertos.

El proyecto ha establecido las bases para una rúbrica de evaluación que considera múltiples dimensiones:

- ∞ Precisión científica: exactitud de la información sobre especies, procesos y productos.
- ∞ Relevancia para la bioeconomía amazónica: pertinencia de las oportunidades en el contexto geográfico y económico del proyecto.
- ∞ Calidad de las fuentes: verificabilidad y autoridad de las referencias bibliográficas proporcionadas.
- ∞ Completitud de la información: Cobertura de todos los campos requeridos por Transformar.bio.
- ∞ Innovación: Identificación de oportunidades no documentadas previamente en el portal.

El primer sprint ha revelado oportunidades concretas de mejora que deben abordarse en las fases subsiguientes:

- ∞ Refinamiento de prompts:
- o Incorporar restricciones más explícitas sobre las categorías válidas.
- o Incluir ejemplos de respuestas bien formadas.
- o Especificar los formatos para fechas, unidades de medida y nomenclatura científica.
- ∞ Manejo de errores:
- o Implementar una validación robusta de las respuestas JSON.
- o Desarrollar mecanismos de recuperación ante fallos de formato.
- o Registrar sistemáticamente los tipos de error por modelo.
- ∞ Optimización de costos:
- o Evaluar el equilibrio entre calidad y costo en modelos propietarios.
- o Explorar estrategias de caché para consultas repetitivas.
- o Considerar enfoques híbridos (modelos open source para borradores, propietarios para refinamiento).
- ∞ Escalabilidad:
- o Diseñar pipelines de procesamiento en paralelo para grandes volúmenes de datos.
- o Establecer métricas de rendimiento (tiempo de procesamiento, tasa de éxito).
- o Planificar la infraestructura para el mantenimiento continuo de la plataforma.

Este primer entregable del proyecto RG-T4005 representa un avance significativo en la exploración del potencial de la Inteligencia Artificial Generativa para identificar oportunidades de transformación de biomasa. Los resultados obtenidos confirman tanto la viabilidad técnica como el valor estratégico de este enfoque, mientras que las lecciones aprendidas proporcionan una base sólida para las fases subsiguientes.

El éxito del proyecto no se medirá únicamente por la cantidad de registros generados, sino también por la calidad, relevancia y utilidad de las oportunidades identificadas para el desarrollo de la bioeconomía en la Cuenca Amazónica. La combinación de capacidades de GenAI con la experiencia humana especializada ofrece un modelo prometedor para la democratización y aceleración del conocimiento científico aplicado a la sostenibilidad ambiental y económica.

## A. Anexos

## Anexo 1. Incremento de Oportunidades de Aprovechamiento de Biomasa en Transformar.bio

En esta segunda fase se crearon cuatro nuevas oportunidades de aprovechamiento de biomasa, las cuales fueron sometidas a una curación cruzada por parte de dos miembros del equipo consultor. En promedio el tiempo de llenado de la información en la plataforma es de 2 a 3 horas, considerando que se tiene la información a priori. El estimado de tiempo de recolección de la información previa es de 1 hora.

Posteriormente las transformaciones sometidas para curación fueron evaluadas detenidamente en cuanto al formato, campos, ortografía, calidad del contenido, lógica del contenido y verificación de los links de evidencias. En la sección de comentarios se añadieron los cambios necesarios previo a la publicación final de la transformación.

Es importante señalar que, en este caso, las 4 transformaciones requirieron pocos cambios, dado que, como se mencionó anteriormente, se invirtió todo el tiempo necesario para asegurar la calidad de estas. Se reitera que la formación del curador es crucial para este proceso.

Las transformaciones nuevas que actualmente constan en el repositorio son:

Tabla 5. Nuevas Oportunidades de Aprovechamiento de Biomasa Incorporadas a Transformar.bio

|   Número | Entrada                                             | Descripción General                                                                                                                                     | Proceso                                                                                                       | Uso Innovador                                                                                  |
|----------|-----------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------|
|        1 | Cáscaras de banana                                  | Utilización de las cáscaras de bananas como sustituto de soya en balanceados animales                                                                   | Pretratamiento, secado, pulverizado                                                                           | Aditivo de balanceados para aves                                                               |
|        2 | Semillas de Fruta Milagrosa - synsepalum dulcificum | Utilización de aceite de semilla de fruta milagrosa para formulaciones cosméticas                                                                       | Extracción supercrítica                                                                                       | Aceite puro para uso cosmético                                                                 |
|        3 | Hojas de eucalipto                                  | Uso de extractos naturales de hojas de eucalipto y guayaba para erradicar los biofilms formados por vibrios y pseudomonas en la producción de camarones | Extracción verde y evaluación de los extractos naturales en la formación de biofilms de vibrios y pseudomonas | Eco-tratamiento: Antibacterial natural contra vibrios y pseudomonas en la industria camaronera |
|        4 | Residuos de mazorca de cacao - Theobroma            | Fraccionamiento de la pared celular para aislar los biopolímeros celulosa, hemicelulosa y lignina                                                       | Hidrólisis ácida suave utilizando un ácido orgánico y tratamiento de explosión de vapor                       | Microcelulosa fibrilada (MCF)                                                                  |
