# Licencias de terceros

Componentes de terceros que usa el código de este repositorio, con su licencia.
La tabla completa, legible por máquina, está en
[`third-party-licenses.csv`](third-party-licenses.csv). Se genera con un script del
taller de cierre que consulta los registros de npm y PyPI.

**Cómo se determinaron las versiones.** Las del portal son las que fijan los
`package-lock.json` originales de [`code/portal/`](code/portal/) (frontend, backend y
carga de catálogos) y los `requirements.txt` de su documentación. Se listan las
dependencias directas; las transitivas, con su versión exacta, están en cada lockfile.
Las marcadas *(desarrollo)* solo se usan para construir, probar o desplegar. Las del pipeline
de IA son las de su `requirements.txt`, fijadas con el entorno con que se ejecutó.

**Qué no se incluye.** Salvo la tipografía del sitio, ninguna biblioteca de
terceros está copiada en el repositorio: todas se instalan desde su registro.

## Resumen

| Licencia | Paquetes |
|---|---|
| MIT | 112 |
| BSD-3-Clause | 29 |
| Apache-2.0 | 22 |
| BSD-2-Clause | 5 |
| (CC-BY-4.0 AND MIT) | 2 |
| ISC | 2 |
| Apache-2.0 OR BSD-2-Clause | 2 |
| PSF-2.0 | 2 |
| MIT-CMU | 2 |
| MPL-2.0 | 1 |
| MIT-0 | 1 |
| 0BSD | 1 |
| Apache-2.0 OR BSD-3-Clause | 1 |
| LGPL-3.0-only | 1 |
| BSD-3-Clause AND 0BSD AND MIT AND Zlib AND CC0-1.0 | 1 |
| LGPL-3.0-or-later | 1 |
| Apache-2.0 AND CNRI-Python | 1 |
| MPL-2.0 AND MIT | 1 |
| OFL-1.1 | 1 |

Ninguna dependencia tiene licencia privativa o comercial. Las de copyleft débil (LGPL, MPL) se usan como bibliotecas instaladas, sin modificarlas ni incluirlas en el repositorio, lo que es compatible con cualquier licencia del código propio.

## code/portal/webapp (frontend)

| Paquete | Versión usada | Licencia | Observación |
|---|---|---|---|
| `@fortawesome/fontawesome-svg-core` | 6.1.2 | MIT |  |
| `@fortawesome/free-brands-svg-icons` | 6.1.2 | (CC-BY-4.0 AND MIT) | iconos: exige atribución, que esta tabla cumple |
| `@fortawesome/free-solid-svg-icons` | 6.1.2 | (CC-BY-4.0 AND MIT) | iconos: exige atribución, que esta tabla cumple |
| `@fortawesome/react-fontawesome` | 0.2.0 | MIT |  |
| `@hookform/resolvers` | 2.9.7 | MIT |  |
| `@tanstack/react-query` | 4.0.10 | MIT |  |
| `@tanstack/react-query-devtools` | 4.0.10 | MIT |  |
| `@testing-library/jest-dom` | 5.16.5 | MIT |  |
| `@testing-library/react` | 13.3.0 | MIT |  |
| `@testing-library/user-event` | 13.5.0 | MIT |  |
| `aws-amplify` | 4.3.30 | Apache-2.0 |  |
| `axios` | 0.27.2 | MIT |  |
| `history` | 5.3.0 | MIT |  |
| `intl-messageformat` | 10.1.1 | BSD-3-Clause |  |
| `joi` | 17.6.0 | BSD-3-Clause |  |
| `joi-password` | 4.0.0 | ISC |  |
| `js-cookie` | 3.0.1 | MIT |  |
| `lodash.omit` | 4.5.0 | MIT |  |
| `md5` | 2.3.0 | BSD-3-Clause |  |
| `object-path` | 0.11.8 | MIT |  |
| `prop-types` | 15.8.1 | MIT |  |
| `react` | 18.2.0 | MIT |  |
| `react-country-flag` | 3.0.2 | MIT |  |
| `react-dom` | 18.2.0 | MIT |  |
| `react-faq-component` | 1.3.4 | MIT |  |
| `react-hook-form` | 7.34.0 | MIT |  |
| `react-infinite-scroll-component` | 6.1.0 | MIT |  |
| `react-router-dom` | 6.3.0 | MIT |  |
| `react-scripts` | 5.0.1 | MIT |  |
| `sass` | 1.54.3 | MIT |  |
| `semantic-ui-less` | 2.5.0 | MIT |  |
| `semantic-ui-react` | 2.1.3 | MIT |  |
| `web-vitals` | 2.1.4 | Apache-2.0 |  |
| `@babel/core` *(desarrollo)* | 7.18.10 | MIT |  |
| `@babel/eslint-parser` *(desarrollo)* | 7.18.9 | MIT |  |
| `@babel/preset-react` *(desarrollo)* | 7.18.6 | MIT |  |
| `@craco/craco` *(desarrollo)* | 5.9.0 | Apache-2.0 |  |
| `@semantic-ui-react/craco-less` *(desarrollo)* | 2.0.2 | MIT |  |
| `@types/object-path` *(desarrollo)* | 0.11.1 | MIT |  |
| `babel-eslint` *(desarrollo)* | 10.1.0 | MIT |  |
| `cross-env` *(desarrollo)* | 7.0.3 | MIT |  |
| `dotenv` *(desarrollo)* | 16.0.1 | BSD-2-Clause |  |
| `dotenv-expand` *(desarrollo)* | 8.0.3 | BSD-2-Clause |  |
| `eslint` *(desarrollo)* | 7.32.0 | MIT |  |
| `eslint-config-greencoast` *(desarrollo)* | 0.0.2 | MIT |  |
| `eslint-plugin-flowtype` *(desarrollo)* | 7.0.0 | BSD-3-Clause |  |
| `eslint-plugin-import` *(desarrollo)* | 2.26.0 | MIT |  |
| `eslint-plugin-jsx-a11y` *(desarrollo)* | 6.6.1 | MIT |  |
| `eslint-plugin-react` *(desarrollo)* | 7.30.1 | MIT |  |
| `eslint-plugin-react-hooks` *(desarrollo)* | 4.6.0 | MIT |  |
| `esm` *(desarrollo)* | 3.2.25 | MIT |  |
| `prettier` *(desarrollo)* | 2.7.1 | MIT |  |
| `serverless` *(desarrollo)* | 3.21.0 | MIT |  |
| `serverless-deployment-bucket` *(desarrollo)* | 1.6.0 | MIT |  |
| `serverless-plugin-scripts` *(desarrollo)* | 1.0.2 | MIT |  |
| `serverless-s3-deploy` *(desarrollo)* | 0.10.1 | MIT |  |

## code/portal/backend (API)

| Paquete | Versión usada | Licencia | Observación |
|---|---|---|---|
| `aws-jwt-verify` | 3.4.0 | Apache-2.0 |  |
| `http-status-codes` | 2.2.0 | MIT |  |
| `joi` | 17.8.4 | BSD-3-Clause |  |
| `pg-promise` | 10.15.4 | MIT |  |
| `safe-json-stringify` | 1.2.0 | MIT |  |
| `@hapi/boom` *(desarrollo)* | 10.0.1 | BSD-3-Clause |  |
| `@redocly/cli` *(desarrollo)* | 1.0.0-beta.124 | MIT |  |
| `@types/aws-lambda` *(desarrollo)* | 8.10.114 | MIT |  |
| `@types/jest` *(desarrollo)* | 29.5.0 | MIT |  |
| `@types/node` *(desarrollo)* | 18.15.3 | MIT |  |
| `@types/safe-json-stringify` *(desarrollo)* | 1.1.2 | MIT |  |
| `@types/to-json-schema` *(desarrollo)* | 0.2.1 | MIT |  |
| `@typescript-eslint/eslint-plugin` *(desarrollo)* | 5.55.0 | MIT |  |
| `@typescript-eslint/parser` *(desarrollo)* | 5.55.0 | BSD-2-Clause |  |
| `aws-sdk` *(desarrollo)* | 2.1338.0 | Apache-2.0 |  |
| `cross-env` *(desarrollo)* | 7.0.3 | MIT |  |
| `dotenv` *(desarrollo)* | 16.0.3 | BSD-2-Clause |  |
| `dotenv-expand` *(desarrollo)* | 8.0.3 | BSD-2-Clause |  |
| `eslint` *(desarrollo)* | 8.36.0 | MIT |  |
| `eslint-config-greencoast` *(desarrollo)* | 0.0.2 | MIT |  |
| `felicity` *(desarrollo)* | 6.0.0 | BSD-3-Clause |  |
| `fork-ts-checker-webpack-plugin` *(desarrollo)* | 7.3.0 | MIT |  |
| `jest` *(desarrollo)* | 29.5.0 | MIT |  |
| `joi-to-json` *(desarrollo)* | 2.6.1 | MIT |  |
| `raw-loader` *(desarrollo)* | 4.0.2 | MIT |  |
| `redoc-cli` *(desarrollo)* | 0.13.21 | MIT |  |
| `serverless` *(desarrollo)* | 3.28.1 | MIT |  |
| `serverless-deployment-bucket` *(desarrollo)* | 1.6.0 | MIT |  |
| `serverless-iam-roles-per-function` *(desarrollo)* | 3.2.0 | MIT |  |
| `serverless-offline` *(desarrollo)* | 12.0.4 | MIT |  |
| `serverless-plugin-scripts` *(desarrollo)* | 1.0.2 | MIT |  |
| `serverless-webpack` *(desarrollo)* | 5.11.0 | MIT |  |
| `source-map-support` *(desarrollo)* | 0.5.21 | MIT |  |
| `to-json-schema` *(desarrollo)* | 0.2.5 | MIT |  |
| `ts-jest` *(desarrollo)* | 29.0.5 | MIT |  |
| `ts-loader` *(desarrollo)* | 9.4.2 | MIT |  |
| `ts-node` *(desarrollo)* | 10.9.1 | MIT |  |
| `tsconfig-paths` *(desarrollo)* | 3.14.2 | MIT |  |
| `tsconfig-paths-webpack-plugin` *(desarrollo)* | 4.0.1 | MIT |  |
| `typescript` *(desarrollo)* | 4.9.5 | Apache-2.0 |  |
| `webpack` *(desarrollo)* | 5.76.2 | MIT |  |
| `webpack-node-externals` *(desarrollo)* | 3.0.0 | MIT |  |
| `yaml` *(desarrollo)* | 2.2.1 | ISC |  |

## code/portal/resource-uploader

| Paquete | Versión usada | Licencia | Observación |
|---|---|---|---|
| `axios` | 1.1.3 | MIT |  |
| `csvdata` | 2.0.0 | MIT |  |
| `minimist` | 1.2.7 | MIT |  |
| `progress` | 2.0.3 | MIT |  |

## code/portal/docs (MkDocs)

| Paquete | Versión usada | Licencia | Observación |
|---|---|---|---|
| `Babel` | 2.12.1 | BSD-3-Clause |  |
| `click` | 8.1.3 | BSD-3-Clause |  |
| `csscompressor` | 0.9.5 | BSD-3-Clause |  |
| `ghp-import` | 2.1.0 | Apache-2.0 |  |
| `gitdb` | 4.0.10 | BSD-3-Clause |  |
| `GitPython` | 3.1.31 | BSD-3-Clause |  |
| `htmlmin2` | 0.1.13 | BSD-3-Clause |  |
| `importlib-metadata` | 6.6.0 | Apache-2.0 |  |
| `Jinja2` | 3.1.2 | BSD-3-Clause |  |
| `jsmin` | 3.0.1 | MIT |  |
| `Markdown` | 3.3.7 | BSD-3-Clause |  |
| `MarkupSafe` | 2.1.2 | BSD-3-Clause |  |
| `mergedeep` | 1.3.4 | MIT |  |
| `mkdocs` | 1.4.3 | BSD-3-Clause |  |
| `mkdocs-git-revision-date-localized-plugin` | 1.2.0 | MIT |  |
| `mkdocs-gitbook` | 0.0.1 | Apache-2.0 |  |
| `mkdocs-minify-plugin` | 0.6.4 | MIT |  |
| `packaging` | 23.1 | Apache-2.0 OR BSD-2-Clause |  |
| `pymdown-extensions` | 9.11 | MIT |  |
| `python-dateutil` | 2.8.2 | Apache-2.0 |  |
| `pytz` | 2023.3 | MIT |  |
| `PyYAML` | 6.0 | MIT |  |
| `pyyaml-env-tag` | 0.1 | MIT |  |
| `six` | 1.16.0 | MIT |  |
| `smmap` | 5.0.0 | BSD-3-Clause |  |
| `watchdog` | 3.0.0 | Apache-2.0 |  |
| `zipp` | 3.15.0 | MIT |  |

## code/genai-pipeline

| Paquete | Versión usada | Licencia | Observación |
|---|---|---|---|
| `annotated-types` | 0.7.0 | MIT |  |
| `anthropic` | 0.67.0 | MIT |  |
| `anyio` | 4.10.0 | MIT |  |
| `certifi` | 2025.8.3 | MPL-2.0 | copyleft débil por archivo: solo obliga si se modifican sus propios archivos |
| `cffi` | 2.0.0 | MIT-0 |  |
| `chardet` | 5.2.0 | 0BSD |  |
| `charset-normalizer` | 3.4.3 | MIT |  |
| `colorama` | 0.4.6 | BSD-3-Clause |  |
| `cryptography` | 45.0.7 | Apache-2.0 OR BSD-3-Clause |  |
| `defusedxml` | 0.7.1 | PSF-2.0 |  |
| `distro` | 1.9.0 | Apache-2.0 |  |
| `et_xmlfile` | 2.0.0 | MIT |  |
| `exceptiongroup` | 1.3.0 | MIT |  |
| `filelock` | 3.19.1 | MIT |  |
| `fonttools` | 4.60.1 | MIT |  |
| `fpdf2` | 2.8.4 | LGPL-3.0-only | copyleft débil: se usa como dependencia instalada, sin modificarla ni incluirla |
| `fsspec` | 2025.9.0 | BSD-3-Clause |  |
| `h11` | 0.16.0 | MIT |  |
| `h2` | 4.3.0 | MIT |  |
| `hf-xet` | 1.1.10 | Apache-2.0 |  |
| `hpack` | 4.1.0 | MIT |  |
| `httpcore` | 1.0.9 | BSD-3-Clause |  |
| `httpx` | 0.28.1 | BSD-3-Clause |  |
| `huggingface-hub` | 0.34.4 | Apache-2.0 |  |
| `hyperframe` | 6.1.0 | MIT |  |
| `idna` | 3.10 | BSD-3-Clause |  |
| `jiter` | 0.10.0 | MIT |  |
| `numpy` | 2.3.3 | BSD-3-Clause AND 0BSD AND MIT AND Zlib AND CC0-1.0 |  |
| `openai` | 1.107.2 | Apache-2.0 |  |
| `openpyxl` | 3.1.5 | MIT |  |
| `packaging` | 25.0 | Apache-2.0 OR BSD-2-Clause |  |
| `pandas` | 2.3.2 | BSD-3-Clause |  |
| `pandas-stubs` | 2.3.2.250827 | BSD-3-Clause |  |
| `pillow` | 11.3.0 | MIT-CMU |  |
| `psycopg2-binary` | 2.9.11 | LGPL-3.0-or-later | copyleft débil: se usa como dependencia instalada, sin modificarla ni incluirla |
| `pycparser` | 2.23 | BSD-3-Clause |  |
| `pydantic` | 2.11.9 | MIT |  |
| `pydantic_core` | 2.33.2 | MIT |  |
| `pyOpenSSL` | 25.1.0 | Apache-2.0 |  |
| `PySocks` | 1.7.1 | BSD-3-Clause |  |
| `python-dateutil` | 2.9.0.post0 | Apache-2.0 |  |
| `python-dotenv` | 1.1.1 | BSD-3-Clause |  |
| `pytz` | 2025.2 | MIT |  |
| `PyYAML` | 6.0.2 | MIT |  |
| `regex` | 2025.9.1 | Apache-2.0 AND CNRI-Python |  |
| `requests` | 2.32.5 | Apache-2.0 |  |
| `six` | 1.17.0 | MIT |  |
| `sniffio` | 1.3.1 | Apache-2.0 |  |
| `tokenizers` | 0.22.0 | Apache-2.0 |  |
| `tqdm` | 4.67.1 | MPL-2.0 AND MIT | copyleft débil por archivo: solo obliga si se modifican sus propios archivos |
| `types-pytz` | 2025.2.0.20250809 | Apache-2.0 |  |
| `typing-inspection` | 0.4.1 | MIT |  |
| `typing_extensions` | 4.15.0 | PSF-2.0 |  |
| `tzdata` | 2025.2 | Apache-2.0 |  |
| `urllib3` | 2.5.0 | MIT |  |
| `xlrd` | 2.0.2 | BSD-3-Clause |  |

## site (workflow de Pages)

| Paquete | Versión usada | Licencia | Observación |
|---|---|---|---|
| `pillow` | 11.1.0 | MIT-CMU |  |

## site

| Paquete | Versión usada | Licencia | Observación |
|---|---|---|---|
| `Plus Jakarta Sans` | — | OFL-1.1 | tipografía: se distribuye con su licencia (site/static/fonts/OFL.txt) |

## Marcas y contenidos que no cubre la licencia del repositorio

- Los logotipos del Banco Interamericano de Desarrollo, de la Universidad San Francisco
  de Quito y de Transformar.bio son marcas de sus titulares. Se reproducen para
  identificar el proyecto y no se licencian para otros usos.
- Las referencias bibliográficas de las oportunidades enlazan a obras de terceros; el
  acervo reproduce solo su cita y su enlace.
