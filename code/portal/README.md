# code/portal/

Código de la aplicación web de transformar.bio, el portal donde personas expertas y
colaboradoras registraban oportunidades de transformación de biomasa, especialistas las
curaban y el público las consultaba en tres idiomas (2022–2026).

Son los **cuatro repositorios originales** del portal, completos:

| Carpeta | Repositorio original | Contenido |
|---|---|---|
| [`webapp/`](webapp/) | `EL-BID/transformar-webapp` (rama `develop`) | **Frontend**: React 18 (Create React App con CRACO), Semantic UI, AWS Amplify para la sesión; se publicaba como sitio estático en S3 |
| [`backend/`](backend/) | `EL-BID/transformar-backend` (rama `develop`) | **API**: TypeScript sobre AWS Lambda, desplegada con Serverless Framework; PostgreSQL 14 en RDS; usuarios en Cognito; correo con SES; traducción automática con Amazon Translate |
| [`resource-uploader/`](resource-uploader/) | `EL-BID/transformar-resource-uploader` (rama `master`) | Script de carga inicial de los catálogos (países, monedas, climas, ODS, TRL, clases y tipos de fuente) en un despliegue nuevo |
| [`docs/`](docs/) | `EL-BID/transformar-docs` (rama `master`) | Documentación de desarrollo y despliegue del frontend y del backend (sitios MkDocs) |
| [`API.md`](API.md) | — | Contrato de la API, **generado** desde `backend/serverless.yml`: 70 rutas, su autorización, la función que las atiende y qué parte del frontend las usa |

## Procedencia

El portal se desarrolló en 2022–2023 en estos cuatro repositorios de la organización
`EL-BID` de GitHub. Fueron públicos hasta al menos mayo de 2023 y después se archivaron
como privados. El BID facilitó una copia de los cuatro el **20 de noviembre de 2026**,
como descargas ZIP de las ramas indicadas; **entran sin historial de git** (decisión R7).

**Correspondencia con lo que estuvo en producción.** Antes de recibir esta copia, el
frontend se había reconstruido desde los *source maps* que el portal publicaba
(julio de 2026): los 284 archivos de código de esa reconstrucción coinciden byte a byte
con `webapp/src/` de la rama `develop`. Y las 45 tablas, vistas y funciones que define
`backend/src/db/sql/` son exactamente las de la base de producción (ver
[`data/schema.sql`](../../data/schema.sql)). Es, por tanto, el código que estaba
desplegado al cierre.

**Qué se dejó fuera.** Los retratos del equipo de desarrollo de 2022
(`webapp/src/assets/avatars/`, seis fotografías con nombre de pila): solo los usaba el
componente `components/home/HomeTeam.jsx`, que la aplicación no importa, y son datos
personales (guía de publicación del BID). El componente se conserva; sin esas imágenes
no compila, pero tampoco se compila nada que lo use. Las imágenes de perfil por defecto
(`webapp/public/static/img/users/`) son ilustraciones del proyecto y sí se publican.

**Revisión antes de publicar.** Ningún archivo contiene claves: los `.env.sample` traen
los nombres de las variables sin valores, y `gitleaks` pasa limpio. Los únicos correos
son genéricos (`info@`, `no-reply@transformar.bio`, `code@iadb.org`) y los de ejemplo de
los formularios. La importación la hace `scripts/repo/importar_portal.py` del taller de
cierre, que se niega a copiar si encuentra correos personales o nombres de la lista de
personas a proteger.

**Cada repositorio conserva sus propios archivos auxiliares** (`.github/workflows/`,
`sonar-project.properties`, `LICENSE`). Son parte del original y documentan cómo se
construía y desplegaba; GitHub no ejecuta flujos de trabajo fuera de la raíz del
repositorio, de modo que aquí no se activan.

## Arquitectura

```
navegador ── webapp (React, S3) ──HTTPS──▶ API Gateway (HTTP API) ──▶ Lambda (una por ruta)
                 │                               │ autorizador JWT          │
                 └── Cognito (registro, sesión) ◀┘                          ├──▶ PostgreSQL 14 (RDS, red privada)
                         │ disparadores: preSignUp, postConfirmation,       ├──▶ SES (correos de curación)
                         │ customMessage (Lambda)                           └──▶ Translate (traducción automática)
                                                    EventBridge: aviso semanal a curadores, limpieza diaria
```

Toda la infraestructura está declarada en
[`backend/serverless.yml`](backend/serverless.yml) (VPC con subredes privadas, RDS,
Cognito con su dominio y cliente, API y funciones con sus permisos) y en
[`webapp/serverless.yml`](webapp/serverless.yml) (bucket S3 del sitio). Al desplegarse,
la función `firstTimeSetup` crea las tablas, vistas y funciones de
`backend/src/db/sql/` y carga `init_data.sql`.

| Carpeta | Contenido |
|---|---|
| `webapp/src/pages/` | Una carpeta por pantalla: inicio, exploración, ficha de oportunidad, formulario de contribución, curación, perfil, administración de catálogos y de solicitudes de curador |
| `webapp/src/components/` | Componentes de interfaz; `forms/` contiene los formularios de contribución y de curación, el núcleo editorial |
| `webapp/src/services/api/` | Cliente de la API (axios), un servicio por recurso |
| `webapp/src/i18n/strings/` | Todos los textos de la interfaz en inglés, español y portugués; `webapp/scripts/auto-translate/` los traducía |
| `webapp/public/static/` | Imágenes de las transformaciones, imágenes de perfil por defecto, recursos de los correos y los PDF de preguntas frecuentes y de la guía de calidad de datos |
| `backend/src/handlers/` | Punto de entrada de cada función Lambda (validación y respuesta HTTP) |
| `backend/src/functions/` | Lógica de cada operación, incluidos los disparadores de Cognito, las tareas programadas y las de invocación manual |
| `backend/src/db/` | Esquema (`sql/`), modelos, validación (joi) y servicios de acceso a la base |
| `backend/src/common/aws/` | Integraciones con Cognito, Lambda, RDS, SES (y sus plantillas de correo) y Translate |
| `backend/documentation/` | Especificación de cada ruta, de la que se generaba la documentación de la API |

**Roles.** `GUEST` (visitante: consulta), `CONTRIBUTOR` (propone oportunidades y
puede solicitar ser curador), `EXPERT` (especialista: cura, en rondas) y
`ADMINISTRATOR` (catálogos y solicitudes de curador). El ciclo de una oportunidad es
`DRAFT` → `AWAITING_CURATION` → `IN_CURATION` → `PUBLISHED`, o `CHANGES_REQUESTED`
de vuelta a quien la propuso.

## Cómo reconstruirlo

La [guía de despliegue](../../wiki/portal-architecture.md) de la wiki reúne esta
información con la restauración de la base de datos; la guía original, paso a paso, está
en [`docs/backend/docs/deployment/aws-deploy.md`](docs/backend/docs/deployment/aws-deploy.md)
y [`docs/webapp/docs/deployment/aws-deploy.md`](docs/webapp/docs/deployment/aws-deploy.md).

Se entrega el material, no un despliegue en funcionamiento (decisión R1 del cierre). Lo
que hay que tener en cuenta:

1. **Versiones.** El código es de 2022–2023: Node.js 16 para construir y `nodejs14.x`
   como entorno de las funciones, que AWS ya no admite. Un despliegue nuevo requiere
   subir el entorno de ejecución en `backend/serverless.yml` y probar las dependencias.
2. **Configuración.** Copiar `backend/.env.sample` y `webapp/.env.sample` como `.env`
   y completar la cuenta de AWS, la identidad verificada de SES y las credenciales de
   Translate. Ningún valor real se conserva.
3. **Datos.** El despliegue crea la base vacía. Para recuperar el contenido del portal,
   restaurar el respaldo anonimizado de [`data/`](../../data/) en lugar de la carga
   inicial; los catálogos ya vienen en él, de modo que `resource-uploader/` solo hace
   falta para una instalación desde cero.
4. **Usuarios.** Las cuentas vivían en Cognito, que no exporta contraseñas. El respaldo
   anonimizado no contiene datos personales: una instalación nueva empieza sin usuarios
   con acceso.

La documentación de desarrollo local (base PostgreSQL en Docker, `serverless offline`)
está en `docs/backend/docs/development/` y `docs/webapp/docs/development/`.

## Licencia

Los cuatro repositorios se publicaron con la licencia de software del BID (AM-331-A3),
que conserva el archivo `LICENSE` de cada uno; es la misma del resto del repositorio
(ver [`LICENSE.md`](../../LICENSE.md)). Las dependencias de terceros y sus licencias están
en [`THIRD-PARTY-LICENSES.md`](../../THIRD-PARTY-LICENSES.md).
