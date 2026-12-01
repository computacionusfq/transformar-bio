*Esta herramienta digital forma parte del catálogo de herramientas del **Banco Interamericano de Desarrollo**. Puedes conocer más sobre la iniciativa del BID en [https://knowledge.iadb.org/es/codigo-para-el-desarrollo](https://knowledge.iadb.org/es/codigo-para-el-desarrollo)*

<h1 align="center">Transformar.bio</h1>
<p align="center">Acervo abierto de oportunidades de transformación de biomasa de América Latina y el Caribe</p>
<p align="center"><img src="site/static/brand/imagotype_green.svg" alt="Transformar.bio" width="320"/></p>

> **Dónde vive Transformar.bio tras el cierre.** Este repositorio de la USFQ guarda el
> acervo completo (corpus, documentación, wiki, datos anonimizados y código) y publica el
> sitio de archivo en **<https://computacionusfq.github.io/transformar-bio/>**, al que
> apunta `transformar.bio` mientras el dominio esté vigente. El código y la documentación
> técnica se publican además en el catálogo *Código para el Desarrollo* del BID, en la
> organización `EL-BID` de GitHub.

## Tabla de contenidos:
---

- [Badges o escudos](#badges-o-escudos)
- [Descripción y contexto](#descripción-y-contexto)
- [Guía de usuario](#guía-de-usuario)
- [Guía de instalación](#guía-de-instalación)
- [Cómo contribuir](#cómo-contribuir)
- [Código de conducta](#código-de-conducta)
- [Autor/es](#autores)
- [Información adicional](#información-adicional)
- [Licencia](#licencia)
- [Limitación de responsabilidades](#limitación-de-responsabilidades)

## Badges o escudos
---
[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=EL-BID_transformar-bio&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=EL-BID_transformar-bio)
![corpus](https://img.shields.io/badge/oportunidades-22%20×%203%20idiomas-2e7d32)
![documentos](https://img.shields.io/badge/documentos-Fases%201%20y%202-1565c0)
![estado](https://img.shields.io/badge/estado-archivado%202026-lightgrey)

## Descripción y contexto
---
**Transformar.bio** fue un portal web, diseñado y financiado por el Banco
Interamericano de Desarrollo (BID) y desarrollado por la Universidad San Francisco de
Quito (USFQ), que catalogó **oportunidades de aprovechamiento de la biomasa** de la
biodiversidad: qué especie o residuo, mediante qué proceso, para obtener qué producto,
con qué madurez tecnológica, mercado y marco regulatorio. Cada oportunidad la proponía
una persona investigadora o emprendedora y la revisaba un especialista antes de
publicarse en inglés, español y portugués.

El problema que abordaba es la dispersión del conocimiento sobre bioeconomía: los
resultados de investigación sobre usos de la biomasa quedan en artículos, tesis y
proyectos sin un formato común que permita compararlos y llevarlos a la inversión.

El proyecto tuvo tres fases:

| Fase | Años | Qué se hizo |
|---|---|---|
| 1 | 2022–2023 | Construcción del portal y primeras oportunidades curadas por especialistas. Presentación pública el 28 de marzo de 2023 |
| 2 | 2024–2026 | Experimento con IA generativa: un pipeline con modelos de lenguaje propuso oportunidades nuevas para que los especialistas las evaluaran |
| 3 | 2026 | Cierre ordenado del portal y preservación de su legado en este repositorio |

**Este repositorio es el hogar permanente del acervo** tras el cierre del portal
dinámico. Contiene:

- **El corpus**: 22 oportunidades curadas por especialistas (8 países), una página
  Markdown por oportunidad y por idioma, con sus referencias comprobadas (DOI y copias
  archivadas). 19 se publicaron en el portal; las otras 3 la curación las devolvió con
  cambios pedidos que no llegaron antes del cierre, y se conservan aparte con esas
  correcciones, como edición experta no publicada en el portal
  ([`opportunities/expert-edited/`](opportunities/expert-edited/index.csv)).
- **La documentación de las Fases 1 y 2**: 40 documentos públicos (informes,
  guías de curación, diseños, presentaciones) en su formato original y convertidos a
  Markdown.
- **El código**: los cuatro repositorios originales del portal (frontend, API,
  carga de catálogos y documentación de despliegue) y el pipeline de IA generativa
  de la Fase 2.
- **Los datos**: un respaldo anonimizado de la base de datos del portal, con su
  esquema y su diccionario.
- **Un sitio estático de archivo**, publicado en GitHub Pages
  (<https://computacionusfq.github.io/transformar-bio/>), que reemplaza al portal.

## Guía de usuario
---
**Para consultar el catálogo** no hace falta instalar nada: el sitio de archivo
presenta el proyecto, su historia y metodología, y las oportunidades con buscador y
filtros en los tres idiomas. Se construye desde [`site/`](site/).

**Para leer el acervo en GitHub**, cada carpeta tiene su propio README:

| Carpeta | Contenido |
|---|---|
| [`opportunities/`](opportunities/) | Una página por oportunidad en inglés (`en/`), español (`es/`) y portugués (`pt/`), e [`index.csv`](opportunities/index.csv) con una fila por oportunidad |
| [`raw/`](raw/) | Fuentes originales inmutables: la exportación del portal en JSON y los documentos de las Fases 1 y 2, con su [`MANIFEST.csv`](raw/MANIFEST.csv) |
| [`md/`](md/) | Los documentos de las Fases 1 y 2 convertidos a Markdown, con tablas e imágenes |
| [`wiki/`](wiki/) | Páginas sobre la historia y las fases, la metodología de curación, el pipeline de IA, las lecciones aprendidas y la [arquitectura y despliegue del portal](wiki/portal-architecture.md) |
| [`code/`](code/) | El frontend del portal ([`code/portal/`](code/portal/)) y el pipeline de IA ([`code/genai-pipeline/`](code/genai-pipeline/)) |
| [`data/`](data/) | Respaldo anonimizado de la base de datos, esquema y [diccionario de datos](data/data-dictionary.md) |
| [`site/`](site/) | Generador del sitio de archivo |
| [`index.md`](index.md) · [`log.md`](log.md) | Catálogo de páginas y bitácora del cierre |

**Cómo leer una oportunidad.** Cada página empieza con un front-matter YAML (especie,
material, productos, país, nivel de madurez tecnológica TRL, Objetivos de Desarrollo
Sostenible, procedencia) seguido de las seis secciones del formulario del portal:
biomasa, transformación, escalabilidad, sostenibilidad, mercado y regulación, con su
evidencia documental. Las versiones marcadas `translation: "automatic"` son
**traducciones automáticas del portal que ningún especialista revisó**.

**Como base de conocimiento.** El repositorio sigue el patrón *LLM Wiki*: puede
abrirse como vault de [Obsidian](https://obsidian.md/) o cargarse en un asistente de
IA, y sus convenciones están en [`CLAUDE.md`](CLAUDE.md). Todo es Markdown, CSV y SQL
estándar, legible sin herramientas especiales.

## Guía de instalación
---
El acervo no requiere instalación para leerse. Las herramientas que lo generan y
verifican necesitan:

| Requisito | Versión probada | Para qué |
|---|---|---|
| Python | 3.12 y 3.13 | Corpus, verificación y sitio (solo biblioteca estándar; Pillow opcional para reducir imágenes) |
| PostgreSQL | 14 | Restaurar el respaldo de [`data/`](data/) |
| Python + `requirements.txt` | 3.13 | El pipeline de IA, con las versiones exactas con que se ejecutó (requiere claves propias de los proveedores de modelos) |
| Node.js | 16 (original) | Construir o volver a desplegar el portal; ver [`code/portal/`](code/portal/) |

**Corpus y sitio**

```bash
python3 opportunities/build.py      # genera opportunities/{en,es,pt}/ desde raw/portal-export/
python3 opportunities/check.py      # verifica el corpus (lo ejecuta también la CI)
python3 site/build.py               # genera el sitio en site/_site/
python3 -m http.server -d site/_site 8000
```

**Base de datos**

```bash
cd data && shasum -a 256 -c SHA256SUMS
createdb transformar && psql -d transformar -f transformar-bio.sql
```

**Pipeline de IA**: instrucciones en [`code/genai-pipeline/README.md`](code/genai-pipeline/README.md).

**Despliegue**: la [guía de despliegue](wiki/portal-architecture.md) describe la arquitectura
del portal, cómo restaurar su base y cómo volver a desplegarlo.

**Código del portal**: los cuatro repositorios originales, con la infraestructura declarada
como código (Serverless Framework sobre AWS) y el contrato de la API, en
[`code/portal/README.md`](code/portal/README.md). Es código de 2022–2023: un despliegue
nuevo requiere actualizar sus entornos de ejecución.

**Pruebas.** `opportunities/check.py` verifica los criterios del corpus (tres idiomas,
front-matter, procedencia, enlaces, imágenes, ausencia de datos personales, sumas de la
instantánea). Los workflows de [`.github/workflows/`](.github/workflows/) lo ejecutan en
cada cambio, publican el sitio y corren el análisis de SonarQube.

### Dependencias

El inventario completo de dependencias de terceros, con su versión y licencia, está en
[`THIRD-PARTY-LICENSES.md`](THIRD-PARTY-LICENSES.md) (y en formato CSV en
[`third-party-licenses.csv`](third-party-licenses.csv)). Todas son de código abierto:
MIT, Apache 2.0 y BSD en su gran mayoría.

## Cómo contribuir
---
El portal está cerrado y el acervo se conserva como archivo, pero las correcciones y
mejoras son bienvenidas. Las páginas del corpus se generan y no se editan a mano, y las
fuentes de `raw/` son inmutables. Detalles en [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Código de conducta
---
Este proyecto sigue el [Código de Conducta](CODE_OF_CONDUCT.md) de la iniciativa
Código para el Desarrollo, adaptado del Contributor Covenant 1.4.

## Autor/es
---
- **Banco Interamericano de Desarrollo**: diseño, financiamiento y supervisión del
  proyecto en sus tres fases.
- **Universidad San Francisco de Quito**: desarrollo y operación del portal (Fase 1),
  el pipeline de IA generativa (Fase 2) y el cierre (Fase 3), con equipos de su Unidad
  de Investigación en Ingeniería de Procesos (Ingeniería Química) y de su grupo de
  investigación en procesamiento de señales y aprendizaje automático (ASPROMAL).
- **La comunidad del portal**: las personas investigadoras y emprendedoras que
  contribuyeron oportunidades y los especialistas que las curaron.

Los documentos del acervo identifican a las personas por su rol, no por su nombre.

## Información adicional
---
- La iniciativa [Código para el Desarrollo](https://knowledge.iadb.org/es/codigo-para-el-desarrollo) del BID.
- El artículo del blog del BID que presentó el portal en 2023, en su
  [copia del Internet Archive](https://web.archive.org/web/20231001154243/https://blogs.iadb.org/innovacion/es/biomasa-en-que-se-puede-transformar-y-quien-sabe-como/).
- La cooperación técnica del BID [**RG-T3439**](https://www.iadb.org/en/project/RG-T3439),
  *Bioeconomía: explorando el potencial de las biotecnologías emergentes*, de la que
  nace el portal.
- La operación del BID [**RG-T4005**](https://www.iadb.org/en/project/RG-T4005), *Ciencia, tecnología e innovación para proteger la
  biodiversidad de la cuenca amazónica*, en cuyo marco se hizo la Fase 2.
- Los cuatro repositorios originales del portal en `EL-BID` (`transformar-webapp`,
  `transformar-backend`, `transformar-resource-uploader`, `transformar-docs`) se
  conservan archivados; su contenido está en [`code/portal/`](code/portal/).

## Licencia
---
- **Código** (`code/`, los scripts de `opportunities/` y `site/`): [Licencia de
  Software de Código Abierto del BID](LICENSE.md) ([versión en inglés](LICENSE-en.md)).
- **Documentación de soporte y uso, corpus, documentos y datos** (`opportunities/`,
  `raw/`, `md/`, `wiki/`, `data/` y los README): [Creative Commons Atribución 4.0
  Internacional (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/deed.es), según
  la cláusula 1 de la licencia del BID.
- **Componentes de terceros**: cada uno conserva su licencia; ver
  [`THIRD-PARTY-LICENSES.md`](THIRD-PARTY-LICENSES.md). La tipografía Plus Jakarta Sans
  se distribuye bajo la [SIL Open Font License 1.1](site/static/fonts/OFL.txt).
- **Logotipos** del BID, de la USFQ y de Transformar.bio: marcas de sus titulares, que
  no cubre ninguna de las licencias anteriores.

## Limitación de responsabilidades
---
El BID no será responsable, bajo circunstancia alguna, de daño ni indemnización, moral o patrimonial; directo o indirecto; accesorio o especial; o por vía de consecuencia, previsto o imprevisto, que pudiese surgir:

i. Bajo cualquier teoría de responsabilidad, ya sea por contrato, infracción de derechos de propiedad intelectual, negligencia o bajo cualquier otra teoría; y/o

ii. A raíz del uso de la Herramienta Digital, incluyendo, pero sin limitación de potenciales defectos en la Herramienta Digital, o la pérdida o inexactitud de los datos de cualquier tipo. Lo anterior incluye los gastos o daños asociados a fallas de comunicación y/o fallas de funcionamiento de computadoras, vinculados con la utilización de la Herramienta Digital.

## Acknowledgments / Reconocimientos

**Copyright © 2022–2026. Inter-American Development Bank ("IDB"). Authorized Use.**  
The procedures and results obtained based on the execution of this software are those programmed by the developers and do not necessarily reflect the views of the IDB, its Board of Executive Directors or the countries it represents.

**Copyright © 2022–2026. Banco Interamericano de Desarrollo ("BID"). Uso Autorizado.**  
Los procedimientos y resultados obtenidos con la ejecución de este software son los programados por los desarrolladores y no reflejan necesariamente las opiniones del BID, su Directorio Ejecutivo ni los países que representa.

### Support and Usage Documentation / Documentación de Soporte y Uso

**Copyright © 2022–2026. Inter-American Development Bank ("IDB").** The Support and Usage Documentation is licensed under the Creative Commons License CC-BY 4.0 license. The opinions expressed in the Support and Usage Documentation are those of its authors and do not necessarily reflect the opinions of the IDB, its Board of Executive Directors, or the countries it represents.

**Copyright © 2022–2026. Banco Interamericano de Desarrollo (BID).** La Documentación de Soporte y Uso está licenciada bajo la licencia Creative Commons CC-BY 4.0. Las opiniones expresadas en la Documentación de Soporte y Uso son las de sus autores y no reflejan necesariamente las opiniones del BID, su Directorio Ejecutivo ni los países que representa.

### AI-Powered Services Disclaimer / Exención de responsabilidad por Servicios Impulsados por IA

*Aplica al pipeline de IA generativa de [`code/genai-pipeline/`](code/genai-pipeline/) y a los documentos de la Fase 2 generados por modelos de lenguaje.*

The Software may include features which use, are powered by, or are an artificial intelligence system (“AI-Powered Services”), and as a result, the services provided via the Software may not be completely error-free or up to date. Additionally, the User acknowledges that due to the incorporation of AI-Powered Services in the Software, the Software may not dynamically (in “real time”) retrieve information and that, consequently, the output provided to the User may not account for events, updates, or other facts that have occurred or become available after the Software was trained. Accordingly, the User acknowledges that the use of the Software, and that any actions taken or reliance on such products, are at the User’s own risk, and the User acknowledges that the User must independently verify any information provided by the Software.

El Software puede incluir funciones que utilizan, están impulsadas por o son un sistema de inteligencia artificial (“Servicios Impulsados por IA”) y, como resultado, los servicios proporcionados a través del Software pueden no estar completamente libres de errores ni actualizados. Además, el Usuario reconoce que, debido a la incorporación de Servicios Impulsados por IA en el Software, este puede no recuperar información dinámicamente (en “tiempo real”) y que, en consecuencia, la información proporcionada al Usuario puede no reflejar eventos, actualizaciones u otros hechos que hayan ocurrido o estén disponibles después del entrenamiento del Software. En consecuencia, el Usuario reconoce que el uso del Software, y que cualquier acción realizada o la confianza depositada en dichos productos, se realiza bajo su propio riesgo, y reconoce que debe verificar de forma independiente cualquier información proporcionada por el Software.
