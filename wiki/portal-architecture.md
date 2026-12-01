---
title: "Arquitectura del portal y guía de despliegue"
type: guide
summary: "Cómo estaba construido transformar.bio, qué se conserva de cada pieza y cómo restaurar su base de datos y reutilizar su código."
period: "2022–2026"
sources:
  - code/portal/README.md
  - code/portal/API.md
  - code/portal/backend/serverless.yml
  - code/portal/docs/backend/docs/deployment/aws-deploy.md
  - data/README.md
  - data/data-dictionary.md
  - md/phase-1/anexo-7-priorizacion-de-requerimientos-funcionales.md
updated: 2026-11-20
---

# Arquitectura del portal y guía de despliegue

Transformar.bio fue una aplicación web de tres capas sobre Amazon Web Services: un
frontend en React servido como sitio estático, una API en TypeScript con una función
Lambda por ruta detrás de Amazon API Gateway y una base de datos PostgreSQL, con la
autenticación delegada en Amazon Cognito. Al cierre del proyecto se conserva **todo
el código**: los cuatro repositorios originales, con la infraestructura declarada como
código, más la **base de datos** en un respaldo anonimizado. Esta página describe la
arquitectura y explica cómo restaurar la base y volver a desplegar el código, que es
de 2022–2023 y necesita actualizar sus entornos de ejecución.

## Arquitectura

```
             navegador
                 │
                 ▼
   ┌───────────────────────────┐        ┌─────────────────────────┐
   │ Frontend (React 18, CRA)  │──────▶ │ Amazon Cognito          │
   │ sitio estático en S3      │ sesión │ registro, sesión, token │
   └─────────────┬─────────────┘        └────────────┬────────────┘
                 │ HTTPS · Bearer <token> | GUEST    │ valida el token (JWT);
                 ▼                                   │ disparadores Lambda
   ┌───────────────────────────┐                     │ al registrarse
   │ API HTTP (API Gateway v2) │◀────────────────────┘
   │ 70 rutas → 70 Lambda (TS) │──▶ SES (correos) · Translate (traducción)
   │ us-east-1                 │◀── EventBridge (avisos semanales, limpieza diaria)
   └─────────────┬─────────────┘
                 ▼  red privada (VPC)
   ┌───────────────────────────┐   ┌──────────────────────────────┐
   │ PostgreSQL 14             │   │ Imágenes en el dominio       │
   │ base `biomassdb` (RDS)    │   │ transformar.bio/static/…     │
   └───────────────────────────┘   └──────────────────────────────┘
```

| Pieza | Tecnología | Qué se conserva | Dónde |
|---|---|---|---|
| Frontend | React 18 (Create React App con CRACO), Semantic UI, TanStack Query, react-hook-form con joi, AWS Amplify para Cognito | Repositorio completo: código, `package.json` y *lockfile*, `public/` (imágenes, PDF), flujos de despliegue | [`code/portal/webapp/`](../code/portal/webapp/) |
| API | TypeScript sobre AWS Lambda y Amazon API Gateway (HTTP API), desplegada con Serverless Framework | Repositorio completo: 70 rutas y 10 funciones sin ruta (disparadores de Cognito, tareas programadas, invocación manual), con sus pruebas | [`code/portal/backend/`](../code/portal/backend/) · [contrato](../code/portal/API.md) |
| Infraestructura | VPC, RDS, Cognito, API Gateway, S3, como código | Declarada completa en los `serverless.yml`; sin valores de la cuenta | [`backend/serverless.yml`](../code/portal/backend/serverless.yml) · [`webapp/serverless.yml`](../code/portal/webapp/serverless.yml) |
| Base de datos | PostgreSQL 14 (Amazon RDS): 27 tablas, 15 vistas, 3 funciones | Esquema (también en el código) y datos anonimizados, con diccionario | [`data/`](../data/README.md) · [`backend/src/db/sql/`](../code/portal/backend/src/db/sql/) |
| Carga inicial de catálogos | `transformar-resource-uploader` (Node.js) | Repositorio completo, con los catálogos en CSV y JSON | [`code/portal/resource-uploader/`](../code/portal/resource-uploader/) |
| Imágenes de las oportunidades | Archivos en el propio dominio | En el frontend (`public/static/img/`) y en la instantánea exportada | `raw/portal-export/<fecha>/img/` |
| Documentación de desarrollo y despliegue | Sitios MkDocs (`transformar-docs`) | Repositorio completo | [`code/portal/docs/`](../code/portal/docs/) |

Los cuatro repositorios originales (`EL-BID/transformar-webapp`, `-backend`,
`-resource-uploader` y `-docs`) fueron públicos hasta al menos mayo de 2023 y después
el BID los archivó como privados. Durante el cierre se recuperó primero el frontend,
desde los *source maps* que el portal publicaba; en noviembre de 2026 el BID facilitó
la copia de los cuatro, que coincide con lo que estaba en producción. La historia está
en [Fase 3 · Cierre y legado](phase-3-closure.md).

### Cómo funcionaba una petición

1. El frontend pedía los datos públicos (oportunidades publicadas, catálogos) con la
   cabecera `Authorization: Bearer GUEST`. Para contribuir o curar, la persona iniciaba
   sesión en Cognito y el frontend enviaba su *token*.
2. La API validaba el *token* (autorizador JWT de API Gateway, o `optionalAuthorizer`
   para las rutas que admiten visitantes), aplicaba los permisos del rol (`GUEST`, `CONTRIBUTOR`,
   `EXPERT`, `ADMINISTRATOR`) y consultaba la base. Las respuestas envolvían el
   contenido en `data`; los listados paginaban con `?page=N`.
3. Muchas respuestas salían casi tal cual de **vistas** de la base que ya construyen
   el JSON: `PublishedTransformation` entrega una oportunidad publicada completa, por
   idioma, con sus seis secciones. Es la fuente de la exportación de
   [`raw/portal-export/`](../raw/README.md) y del corpus.

### El modelo de datos en una línea

Una **oportunidad** (`Transformation`) tiene seis secciones de contenido, cada una en
su tabla y con **una fila por idioma**; los catálogos (tipos de fuente, TRL, ODS,
países, climas, monedas) también se guardan por idioma. Las contribuciones en curso
viven como un JSON del formulario en `UserTransformationOBJ`, con su estado editorial;
la curación, en rondas (`TransformationOBJCuration`). El detalle de cada campo está en
[Qué es una oportunidad](opportunity-model.md) y en el
[diccionario de datos](../data/data-dictionary.md); el ciclo editorial, en
[Metodología de curación](curation-methodology.md).

## Guía de despliegue

### 1. Restaurar la base de datos

Requisitos: PostgreSQL 14 o posterior, sin extensiones.

```bash
cd data
bash verify.sh                      # sumas, restauración de prueba, conteos, diccionario
createdb transformar
psql -v ON_ERROR_STOP=1 -d transformar -f transformar-bio.sql
psql -d transformar -c 'select id_transformation, id_language from "PublishedTransformation"'
```

El respaldo es **anonimizado**: las cuentas son seudónimos (`user-NNN`,
`user-NNN@example.invalid`), las contribuciones no publicadas se excluyeron y los
comentarios de curación se vaciaron. Para explorar el contenido sin el portal:

```sql
-- Una oportunidad completa, en español, como la servía la API
select result from "PublishedTransformation" where id_transformation = 17 and id_language = 2;

-- Las descripciones de cada tabla y columna viajan dentro de la base
\d+ "BasicInformation"
```

El respaldo íntegro, con los datos personales, no es público: se entregó cifrado al
BID ([`data/README.md`](../data/README.md)).

### 2. Volver a desplegar el portal

La guía original, paso a paso, está en la documentación del propio proyecto:
[backend](../code/portal/docs/backend/docs/deployment/aws-deploy.md) y
[frontend](../code/portal/docs/webapp/docs/deployment/aws-deploy.md). En resumen:

1. **Backend.** En `code/portal/backend/`, copiar `.env.sample` como `.env` y completar
   la cuenta de AWS, la identidad verificada de SES y las credenciales de Translate.
   `npm run deploy -- --stage prod --region us-east-1` crea la red, la base, Cognito, la
   API y las funciones; al terminar, `firstTimeSetup` crea el esquema de `src/db/sql/`.
   El primer despliegue se repite una vez con los identificadores de Cognito que genera
   (`COGNITO_CLIENT_ID`, `COGNITO_POOL_ID`), que necesita el autorizador opcional.
2. **Datos.** Restaurar sobre esa base el respaldo de [`data/`](../data/README.md), o,
   para una instalación vacía, cargar los catálogos con `code/portal/resource-uploader/`.
3. **Frontend.** En `code/portal/webapp/`, copiar `.env.sample` como `.env` con la URL
   de la API y los identificadores de Cognito que dio el paso 1, y desplegar con
   `npm run deploy -- --stage prod --region us-east-1`, que sube la compilación al bucket S3.

**Lo que hay que actualizar antes.** El código se escribió para Node.js 16 y las
funciones usan el entorno `nodejs14.x`, que AWS ya no admite: hay que subir el
entorno de ejecución en `serverless.yml` y probar las dependencias, fijadas en los
`package-lock.json`. Las cuentas de usuario no se recuperan: vivían en Cognito, que no
exporta contraseñas, y el respaldo público está anonimizado.

Los textos de la interfaz en los tres idiomas están en
`code/portal/webapp/src/i18n/strings/`, y son reutilizables aunque no se despliegue
nada.

### 3. La API

[`code/portal/API.md`](../code/portal/API.md) lista, generadas desde
`backend/serverless.yml`, las 70 rutas de la API con su autorización, la función que
las atiende y el servicio del frontend que las llama, y las 10 funciones sin ruta:

- los disparadores de Cognito, que validan el registro, crean la cuenta en la tabla
  `User` y envían los correos personalizados;
- dos tareas programadas: el aviso semanal a los curadores con oportunidades en espera
  y la liberación diaria de curaciones vencidas (`delete_expired_ongoing_curations`);
- tres funciones de invocación manual para la administración.

La traducción automática de las oportunidades publicadas la hacía Amazon Translate
(`backend/src/common/aws/translate/`). La documentación de cada ruta, con sus esquemas,
está en `backend/documentation/`.

### 4. Alternativa sin servidor: el sitio de archivo

Para **consultar** el catálogo no hace falta nada de lo anterior. El sitio estático de
[`site/`](../site/README.md) se genera con Python desde la instantánea exportada y se
publica en GitHub Pages, sin base de datos ni API. Es la vía con la que el acervo
sobrevive al cierre de la infraestructura y al vencimiento del dominio.

## Alcance

Con este material se puede volver a desplegar el portal en una cuenta propia de AWS,
con el trabajo de actualizar sus entornos de ejecución y sus dependencias. El cierre
del proyecto entrega el material y su documentación, no un portal funcionando.

## Fuentes

- [`code/portal/README.md`](../code/portal/README.md): procedencia y contenido de los cuatro repositorios.
- [`code/portal/API.md`](../code/portal/API.md): contrato de la API, generado desde `backend/serverless.yml`.
- [`code/portal/backend/serverless.yml`](../code/portal/backend/serverless.yml): la infraestructura como código.
- Guías de despliegue originales: [backend](../code/portal/docs/backend/docs/deployment/aws-deploy.md) y [frontend](../code/portal/docs/webapp/docs/deployment/aws-deploy.md).
- [`data/README.md`](../data/README.md) y [`data/data-dictionary.md`](../data/data-dictionary.md): la base y su anonimización.
- [Priorización de requerimientos funcionales](../md/phase-1/anexo-7-priorizacion-de-requerimientos-funcionales.md) de la Fase 1.

## Véase también

- [Fase 1 · Construcción del portal](phase-1-portal.md)
- [Fase 3 · Cierre y legado](phase-3-closure.md)
- [Qué es una oportunidad](opportunity-model.md)
- [Metodología de curación](curation-methodology.md)
- [Lecciones aprendidas](lessons-learned.md)
