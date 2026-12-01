# data/

Respaldo **anonimizado** de la base de datos del portal Transformar.bio
(PostgreSQL 14, base `biomassdb`): la estructura completa del portal, las 19
oportunidades publicadas en sus tres idiomas, los catálogos y el flujo
editorial, sin datos personales.

El respaldo íntegro, con los datos de las personas usuarias, **no está aquí**:
se entrega cifrado al BID por un canal aparte.

| Archivo | Contenido |
|---|---|
| `transformar-bio.sql` | Volcado completo (esquema + datos), SQL plano de `pg_dump` |
| `schema.sql` | Solo la estructura: 27 tablas, 15 vistas, 3 funciones, claves y secuencias |
| `data-dictionary.md` | Diccionario de datos: cada tabla y columna, su tipo, sus claves y su significado |
| `row-counts.csv` | Filas por tabla, para comprobar una restauración |
| `SHA256SUMS` | Sumas de integridad → `shasum -a 256 -c SHA256SUMS` |
| `verify.sh` | Verificación completa (ver abajo) |

Las descripciones del diccionario van también **dentro de la base**, como
`COMMENT ON`: tras restaurarla, `\d+ "BasicInformation"` en psql las muestra.

## Restaurar

La arquitectura del portal y cómo encaja esta base en ella están en la
[guía de despliegue](../wiki/portal-architecture.md).

```bash
createdb transformar
psql -v ON_ERROR_STOP=1 -d transformar -f transformar-bio.sql
psql -d transformar -c 'select id_transformation, id_language from "PublishedTransformation"'
```

Funciona en PostgreSQL 14 o posterior y no requiere extensiones. Sin dueño ni
permisos: los objetos quedan a nombre de quien restaura.

La vista `PublishedTransformation` devuelve cada oportunidad publicada, por
idioma, como un único JSON. Es lo que exponía la API del portal y la fuente de
`raw/portal-export/`.

## Verificar

```bash
bash data/verify.sh
```

Comprueba, contra cualquier PostgreSQL 14 o posterior (variables `PG*` habituales),
que los archivos coinciden con `SHA256SUMS`, que el volcado se restaura sin errores en
una base vacía, que cada tabla tiene las filas de `row-counts.csv`, que toda tabla,
vista, columna y función lleva su descripción y que no queda ningún correo fuera de
`example.invalid`. Crea una base temporal y la borra al terminar. El workflow
[`data.yml`](../.github/workflows/data.yml) lo ejecuta en cada cambio de esta carpeta.

## Qué se anonimizó

**Criterio:** queda lo que el portal publicaba y todo lo necesario para que la
estructura funcione. De las personas solo quedan datos agregables: rol, idioma
y año de alta. El país y el mes de alta se retiraron el 29-nov-2026: combinados con
el rol, 72 de 102 combinaciones correspondían a una sola persona.

| Tabla | Tratamiento |
|---|---|
| Oportunidades, sus seis secciones y los catálogos | **Íntegras**: es el contenido público del portal. Solo se quitaron los tokens de sesión institucional (`casa_token`) de los enlaces a evidencias |
| `User` (230 cuentas) | **Seudonimizada**: `user-001`… por orden de alta, con correo `user-NNN@example.invalid`. Se vacían el nombre, la foto, la institución, el cargo, la afiliación, la provincia, la ciudad, el teléfono, las redes y la biografía. Se conservan el rol, el idioma y el año de alta. La cuenta `transformarai` no es una persona sino el pipeline de IA generativa de la Fase 2, y conserva su nombre |
| `UserTransformationOBJ` (contribuciones) | Solo las **19 publicadas**. Las 82 que nunca se publicaron (borradores, en curación, con cambios pedidos) son trabajo no publicado de sus autores y se excluyen |
| `TransformationOBJCuration` (rondas de curación) | Las 32 rondas de las contribuciones publicadas, con su fecha y su decisión; **sin los comentarios** de quienes curaron |
| `CuratorApplication` (postulaciones a curador) | Las 24, con su resultado; **sin la motivación** y con la fecha truncada al año |
| `UserTransformationCrowdSourcingLike` (valoraciones) | Las 84, con el seudónimo de quien valora y la fecha truncada al día |
| `TransformationMetadata` | Solo las imágenes de las oportunidades publicadas |

Los seudónimos son coherentes en todas las tablas: el mismo `user-NNN` es la
misma persona en la autoría, la curación y las valoraciones. No hay una tabla de
correspondencia con las identidades reales.

**Verificación.** Cada generación busca en estos archivos todos los valores
personales originales: correos, identificadores de autenticación, nombres de
usuario, nombres, teléfonos, redes, biografías, comentarios de curación y
motivaciones. Si encuentra alguno, falla. También falla si queda un correo fuera
de `example.invalid`, un enlace de gravatar (que deriva del correo) o un token de
sesión. Además, restaura el volcado en una base vacía y compara los conteos.
Dos valores coinciden con el contenido público y se dan por buenos: una empresa
que contribuyó con su propio nombre y se nombra en sus oportunidades, y un
nombre de usuario igual a un nombre de columna.

## Lo que hay que saber

- **Las imágenes** (`TransformationMetadata.picture`) apuntan al dominio
  `transformar.bio`, que vence el 13-dic-2026. Hay copia en
  `raw/portal-export/<fecha>/img/`.
- **Traducción automática.** En `TransformationLanguage`, `original = false`
  marca las versiones que tradujo el portal sin revisión humana.
- **El significado de los campos** del diccionario se redactó a partir del esquema,
  de los datos y del frontend, antes de recuperar el backend. El código original
  ([`code/portal/backend/src/db/`](../code/portal/backend/src/db/)) define el mismo
  esquema y sus validaciones, y es la referencia cuando haya duda.
- **No se garantiza un despliegue.** Esto es la base del portal, no el portal: el
  código para levantarlo de nuevo está en [`code/portal/`](../code/portal/README.md),
  pero es de 2022–2023 y requiere actualizar sus entornos de ejecución.
