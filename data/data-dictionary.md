# Diccionario de datos

> Página generada desde los comentarios de la base (`COMMENT ON`), que viajan también dentro de `transformar-bio.sql`: `\d+ "Tabla"` en psql muestra lo mismo. No editar a mano.

Base `biomassdb` del portal Transformar.bio (PostgreSQL 14), respaldo anonimizado del 2026-11-29. 27 tablas, 15 vistas y 3 funciones en el esquema `public`.

Las tablas de contenido y los catálogos llevan **una fila por idioma** (`id_language`: 1 inglés, 2 español, 3 portugués). Las de personas están **seudonimizadas**; ver [README](README.md) para el criterio.

## Tablas

| Tabla | Filas | Descripción |
|---|---:|---|
| **Oportunidades** | | |
| [`Transformation`](#transformation) | 19 | Oportunidad de transformación publicada. Una fila por oportunidad; su contenido, en una fila por idioma en las seis tablas de sección. |
| [`TransformationLanguage`](#transformationlanguage) | 57 | Idiomas en que existe cada oportunidad y cuál es el original; los demás son traducción automática del portal, sin revisión humana. |
| [`TransformationMetadata`](#transformationmetadata) | 19 | Recursos no textuales de una oportunidad o contribución. |
| **Secciones de contenido** | | |
| [`BasicInformation`](#basicinformation) | 57 | Sección 1 — la biomasa: especie, material orgánico, clasificación de la fuente, ubicación y madurez tecnológica. |
| [`TransformationProcess`](#transformationprocess) | 57 | Sección 2 — el proceso de transformación: tecnologías, productos, aplicaciones y propiedad intelectual. |
| [`DocumentaryEvidence`](#documentaryevidence) | 138 | Evidencias bibliográficas de un proceso de transformación (comunes a sus tres idiomas). |
| [`Scalability`](#scalability) | 57 | Sección 3 — escalabilidad técnica, logística y económica, insumos y disponibilidad. |
| [`Sustainability`](#sustainability) | 57 | Sección 4 — sostenibilidad y contribución a la economía circular. |
| [`SustainabilityDevelopmentGoal`](#sustainabilitydevelopmentgoal) | 192 | ODS a los que contribuye cada sección de sostenibilidad (relación muchos a muchos). |
| [`Market`](#market) | 57 | Sección 5 — mercado: valor estimado de producción y económico, costos, referentes y financiadores. |
| [`Regulations`](#regulations) | 57 | Sección 6 — regulación, permisos, certificaciones, calidad y residuos. |
| **Personas y flujo editorial (seudonimizado)** | | |
| [`User`](#user) | 230 | Cuentas del portal (autenticación con Amazon Cognito). SEUDONIMIZADA: user-NNN por orden de alta; sin nombres, contacto, institución ni perfil. La cuenta transformarai es la del pipeline de IA generativa de la Fase 2. |
| [`UserTransformation`](#usertransformation) | 19 | Autoría de cada oportunidad publicada. |
| [`UserTransformationOBJ`](#usertransformationobj) | 19 | Contribuciones: el formulario completo como JSON y su estado en el flujo editorial (DRAFT → AWAITING_CURATION → IN_CURATION → CHANGES_REQUESTED \| PUBLISHED). En el respaldo público, solo las PUBLISHED; las no publicadas están en el íntegro. |
| [`TransformationOBJCuration`](#transformationobjcuration) | 32 | Rondas de curación de cada contribución. Comentarios de los curadores ELIMINADOS en el respaldo público. |
| [`CuratorApplication`](#curatorapplication) | 24 | Postulaciones para ser curador. Motivación ELIMINADA en el respaldo público. |
| [`UserTransformationCrowdSourcingLike`](#usertransformationcrowdsourcinglike) | 84 | Valoraciones comunitarias de las oportunidades (get_transformation_likes las agrega). |
| **Catálogos** | | |
| [`Language`](#language) | 3 | Idiomas del portal: 1 inglés (por defecto), 2 español, 3 portugués. |
| [`Location`](#location) | 750 | Catálogo de países, traducido. |
| [`SourceType`](#sourcetype) | 36 | Catálogo de tipos de fuente de biomasa (cultivos, residuos agrícolas…), traducido. |
| [`SourceClass`](#sourceclass) | 114 | Catálogo de clases de fuente, traducido. |
| [`SourceSubClass`](#sourcesubclass) | 372 | Catálogo de subclases de fuente, traducido. |
| [`TechnologyReadinessLevel`](#technologyreadinesslevel) | 15 | Catálogo de niveles de madurez tecnológica (TRL 5 a 9, escala de la UE), traducido. |
| [`Climate`](#climate) | 45 | Catálogo de biomas, traducido. |
| [`Currency`](#currency) | 108 | Catálogo de monedas, traducido. |
| [`SustainableDevelopmentGoal`](#sustainabledevelopmentgoal) | 51 | Los 17 Objetivos de Desarrollo Sostenible, traducidos. |
| [`CrowdSourcingLike`](#crowdsourcinglike) | 5 | Tipos de valoración comunitaria: bookmark y viabilidad técnica, económica, ambiental y social. |

## Oportunidades

### Transformation

Oportunidad de transformación publicada. Una fila por oportunidad; su contenido, en una fila por idioma en las seis tablas de sección.

19 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id_transformation` | `integer` | no | PK | Identificador de la oportunidad; es el mismo de su contribución en UserTransformationOBJ. |
| `id_metadata` | `integer` | no | → TransformationMetadata | Imagen de la oportunidad (TransformationMetadata). |
| `status` | `character varying(20)` | no |  | Estado de publicación. En el respaldo, siempre PUBLISHED. |
| `created_at` | `timestamp with time zone` | no |  | Fecha de alta de la contribución de la que procede (se conserva al publicarse). La de publicación es la de su última ronda de curación (TransformationOBJCuration). |

### TransformationLanguage

Idiomas en que existe cada oportunidad y cuál es el original; los demás son traducción automática del portal, sin revisión humana.

57 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id_transformation` | `integer` | no | → Transformation | Oportunidad (Transformation). |
| `id_language` | `integer` | no | → Language | Idioma (Language). |
| `original` | `boolean` | no |  | true en el idioma en que se redactó la contribución. |

### TransformationMetadata

Recursos no textuales de una oportunidad o contribución.

19 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del recurso. |
| `picture` | `character varying(256)` | no |  | URL de la imagen, servida por el portal (dominio transformar.bio, vence el 13-dic-2026). Copia en raw/portal-export/<fecha>/img/. |

## Secciones de contenido

### BasicInformation

Sección 1 — la biomasa: especie, material orgánico, clasificación de la fuente, ubicación y madurez tecnológica.

57 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la fila (una por oportunidad e idioma). |
| `id_transformation` | `integer` | no | → Transformation | Oportunidad (Transformation). |
| `id_language` | `integer` | no | → Location, SourceClass, SourceSubClass, SourceType, TechnologyReadinessLevel | Idioma de esta versión (Language). |
| `id_source_type` | `integer` | no | → SourceType | Tipo de fuente (SourceType). |
| `id_source_class` | `integer` | no | → SourceClass | Clase de fuente (SourceClass). |
| `id_source_sub_class` | `integer` | no | → SourceSubClass | Subclase de fuente (SourceSubClass). |
| `id_location` | `integer` | no | → Location | País (Location). |
| `id_trl_eu` | `integer` | no | → TechnologyReadinessLevel | Nivel de madurez tecnológica, escala de la UE (TechnologyReadinessLevel). |
| `producing_species_name` | `character varying(400)` | no |  | Nombre científico de la especie productora. |
| `common_names` | `character varying(400)[]` | no |  | Nombres comunes. |
| `biomass_class` | `character varying(3)` | no |  | Clase de biomasa: N natural, R residual, P producida. |
| `organic_material_name` | `character varying(400)` | no |  | Material orgánico que se transforma (hoja, semilla, cáscara…). |
| `brief_biomass_description` | `character varying(550)` | no |  | Descripción breve de la biomasa. |
| `current_uses_or_transformations` | `character varying(400)[]` | no |  | Usos o transformaciones actuales. |
| `current_negative_impact` | `character varying(550)` | no |  | Impacto negativo actual de la biomasa (residuo, contaminación…). |

### TransformationProcess

Sección 2 — el proceso de transformación: tecnologías, productos, aplicaciones y propiedad intelectual.

57 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la fila (una por oportunidad e idioma). |
| `id_transformation` | `integer` | no | → Transformation | Oportunidad (Transformation). |
| `id_language` | `integer` | no |  | Idioma de esta versión (Language). |
| `brief_description` | `character varying(550)` | no |  | Descripción breve del proceso. |
| `developed_technologies` | `character varying(400)[]` | no |  | Tecnologías desarrolladas o empleadas. |
| `products_or_services` | `character varying(400)[]` | no |  | Productos o servicios resultantes. |
| `industrial_applications` | `character varying(400)[]` | no |  | Aplicaciones industriales. |
| `associated_pollutants` | `character varying(400)[]` | no |  | Contaminantes asociados al proceso. |
| `patents_associated` | `character varying(3)` | no |  | Hay patentes asociadas: yes · no · idk (no se sabe). |
| `licenses_emitted` | `character varying(3)` | no |  | Se han emitido licencias: yes · no · idk. |
| `free_access` | `character varying(3)` | no |  | La tecnología es de libre acceso: yes · no · idk. |

### DocumentaryEvidence

Evidencias bibliográficas de un proceso de transformación (comunes a sus tres idiomas).

138 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la evidencia. |
| `id_transformation_process` | `integer` | no | → TransformationProcess | Proceso al que respalda (TransformationProcess). |
| `evidence_url` | `character varying(512)` | no |  | Enlace a la publicación. En el respaldo público se quitaron los tokens de sesión (casa_token). |
| `url_description` | `character varying(1600)` | no |  | Referencia o descripción de la evidencia. |
| `publishing_year` | `integer` | no |  | Año de publicación. |

### Scalability

Sección 3 — escalabilidad técnica, logística y económica, insumos y disponibilidad.

57 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la fila (una por oportunidad e idioma). |
| `id_transformation` | `integer` | no | → Transformation | Oportunidad (Transformation). |
| `id_language` | `integer` | no | → Climate | Idioma de esta versión (Language). |
| `id_climate` | `integer` | no | → Climate | Bioma de la biomasa (Climate). |
| `technical_scalability` | `character varying(3)` | no |  | Escalable técnicamente: yes · no · idk. |
| `technical_scalability_challenges` | `text` | no |  | Retos técnicos para escalar. |
| `required_equipment` | `character varying(400)[]` | sí |  | Equipos necesarios. |
| `required_supplies` | `character varying(400)[]` | sí |  | Insumos necesarios. |
| `required_skills` | `character varying(400)[]` | sí |  | Capacidades necesarias. |
| `min_value` | `numeric` | sí |  | Volumen mínimo de biomasa disponible. |
| `min_unit` | `character varying(128)` | sí |  | Unidad de min_value. |
| `max_value` | `numeric` | sí |  | Volumen máximo de biomasa disponible. |
| `max_unit` | `character varying(128)` | sí |  | Unidad de max_value. |
| `logistical_scalability` | `character varying(3)` | no |  | Escalable logísticamente: yes · no · idk. |
| `logistical_scalability_challenges` | `text` | no |  | Retos logísticos. |
| `economical_scalability` | `character varying(3)` | no |  | Escalable económicamente: yes · no · idk. |
| `economical_scalability_challenges` | `text` | no |  | Retos económicos. |
| `geographical_location` | `jsonb` | sí |  | Ubicación geográfica (JSON). Campo deshabilitado en el formulario; sin datos. |
| `annual_availability` | `integer` | sí |  | Meses del año en que hay biomasa, como campo de 12 bits con enero en el bit más significativo (4095 = todo el año; 1920 = febrero a mayo). Ver utils/bitfield.js del frontend. |

### Sustainability

Sección 4 — sostenibilidad y contribución a la economía circular.

57 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la fila (una por oportunidad e idioma). |
| `id_transformation` | `integer` | no | → Transformation | Oportunidad (Transformation). |
| `id_language` | `integer` | no |  | Idioma de esta versión (Language). |
| `contributes_species_preservation` | `character varying(1600)` | no |  | Cómo contribuye a la preservación de la especie. |
| `contributes_circular_economy` | `character varying(1600)` | no |  | Cómo contribuye a la economía circular. |
| `closes_productive_cycle_gap` | `boolean` | no |  | Cierra una brecha del ciclo productivo. |
| `replaces_materials_fossil_origin` | `boolean` | no |  | Sustituye materiales de origen fósil. |
| `reduces_greenhouse_effect_gasses` | `boolean` | no |  | Reduce gases de efecto invernadero. |

### SustainabilityDevelopmentGoal

ODS a los que contribuye cada sección de sostenibilidad (relación muchos a muchos).

192 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la relación. |
| `id_sustainability` | `integer` | no | → Sustainability | Sección de sostenibilidad (Sustainability). |
| `id_sustainable_development_goal` | `integer` | no | → SustainableDevelopmentGoal | Objetivo (SustainableDevelopmentGoal). |
| `id_language` | `integer` | no | → SustainableDevelopmentGoal | Idioma de la fila; con id_sustainable_development_goal forma la clave del ODS. |

### Market

Sección 5 — mercado: valor estimado de producción y económico, costos, referentes y financiadores.

57 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la fila (una por oportunidad e idioma). |
| `id_transformation` | `integer` | no | → Transformation | Oportunidad (Transformation). |
| `id_language` | `integer` | no | → Currency | Idioma de esta versión (Language). |
| `production_estimated_value` | `numeric` | sí |  | Valor estimado de la producción. |
| `production_estimated_currency` | `integer` | sí | → Currency | Moneda de production_estimated_value (Currency). |
| `production_estimated_unit` | `character varying(128)` | sí |  | Unidad de production_estimated_value. |
| `market_analysis` | `text` | sí |  | Análisis de mercado. |
| `economical_estimated_value` | `numeric` | sí |  | Valor económico estimado. |
| `economical_estimated_currency` | `integer` | sí | → Currency | Moneda de economical_estimated_value (Currency). |
| `economical_estimated_unit` | `character varying(128)` | sí |  | Unidad de economical_estimated_value. |
| `structure_costs_analysis` | `text` | sí |  | Análisis de la estructura de costos. |
| `referent_region_businesses` | `character varying(400)[]` | sí |  | Empresas referentes en la región. |
| `donors_financing_institutions` | `character varying(400)[]` | sí |  | Donantes e instituciones de financiamiento. |

### Regulations

Sección 6 — regulación, permisos, certificaciones, calidad y residuos.

57 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la fila (una por oportunidad e idioma). |
| `id_transformation` | `integer` | no | → Transformation | Oportunidad (Transformation). |
| `id_language` | `integer` | no |  | Idioma de esta versión (Language). |
| `indigenous_people_logistics` | `character varying(1600)` | sí |  | Consideraciones sobre pueblos indígenas. |
| `permissions_access_resource` | `character varying(1600)` | sí |  | Permisos de acceso al recurso. |
| `regulations` | `character varying(1600)` | sí |  | Normativa aplicable. |
| `certifications` | `character varying(1600)` | sí |  | Certificaciones. |
| `quality_risks_standards` | `character varying(1600)` | sí |  | Riesgos y estándares de calidad. |
| `waste_management` | `character varying(1600)` | sí |  | Gestión de residuos. |

## Personas y flujo editorial (seudonimizado)

### User

Cuentas del portal (autenticación con Amazon Cognito). SEUDONIMIZADA: user-NNN por orden de alta; sin nombres, contacto, institución ni perfil. La cuenta transformarai es la del pipeline de IA generativa de la Fase 2.

230 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `email` | `character varying(256)` | no | PK | Clave primaria y referencia de todas las tablas de usuario. Seudónimo user-NNN@example.invalid. |
| `sub` | `character varying(256)` | no |  | Identificador de Cognito. Seudónimo anon-user-NNN. |
| `username` | `character varying(20)` | no |  | Nombre de usuario. Seudónimo userNNN. |
| `given_name` | `character varying(45)` | no |  | Nombre. Sustituido por «User» (salvo la cuenta transformarai). |
| `family_name` | `character varying(45)` | no |  | Apellido. Sustituido por el número del seudónimo. |
| `locale` | `character varying(5)` | no |  | Idioma preferido: en · es · pt. |
| `role` | `character varying(45)` | no |  | Rol: CONTRIBUTOR (contribuye), EXPERT (cura), ADMINISTRATOR. |
| `picture` | `character varying(256)` | no |  | Foto de perfil. Vaciada (los gravatar derivan del correo). |
| `created_at` | `timestamp with time zone` | no |  | Alta en el portal, truncada al mes. |
| `email_verified` | `boolean` | no |  | El correo fue verificado. |
| `institution_name` | `character varying(256)` | no |  | Institución. Vaciada. |
| `institution_position` | `character varying(256)` | no |  | Cargo. Vaciado. |
| `professional_affiliation` | `character varying(256)` | no |  | Afiliación profesional (texto libre). Vaciada. |
| `location_country` | `character varying(256)` | no |  | País declarado (texto libre). Vacío en el respaldo público: combinado con el rol y la fecha de alta identificaba a muchas personas. |
| `location_province` | `character varying(256)` | no |  | Provincia. Vaciada. |
| `location_city` | `character varying(256)` | no |  | Ciudad. Vaciada. |
| `phone` | `character varying(45)` | sí |  | Teléfono. Eliminado. |
| `socials_website` | `character varying(256)` | sí |  | Sitio web. Eliminado. |
| `socials_facebook` | `character varying(256)` | sí |  | Facebook. Eliminado. |
| `socials_instagram` | `character varying(256)` | sí |  | Instagram. Eliminado. |
| `socials_twitter` | `character varying(256)` | sí |  | X/Twitter. Eliminado. |
| `socials_linkedin` | `character varying(256)` | sí |  | LinkedIn. Eliminado. |
| `bio` | `character varying(1000)` | sí |  | Biografía. Eliminada. |
| `email_notifications_enabled` | `boolean` | sí |  | Acepta notificaciones por correo. |

### UserTransformation

Autoría de cada oportunidad publicada.

19 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id_user` | `character varying(256)` | no | PK → User | Autor (User.email, seudónimo). |
| `id_transformation` | `integer` | no | PK → Transformation | Oportunidad (Transformation). |
| `log` | `text` | sí |  | Bitácora interna; sin datos. |

### UserTransformationOBJ

Contribuciones: el formulario completo como JSON y su estado en el flujo editorial (DRAFT → AWAITING_CURATION → IN_CURATION → CHANGES_REQUESTED \| PUBLISHED). En el respaldo público, solo las PUBLISHED; las no publicadas están en el íntegro.

19 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id_transformation` | `integer` | no | PK | Identificador de la contribución; al publicarse, es el de Transformation. |
| `id_user` | `character varying(256)` | no | → User | Quien contribuyó (User.email, seudónimo). |
| `created_at` | `timestamp with time zone` | no |  | Alta de la contribución. |
| `transformation_obj` | `jsonb` | no |  | Contenido del formulario en el idioma original, con las seis secciones como claves. |
| `log_description` | `text` | sí |  | Nota de importación (contribuciones cargadas por el pipeline de IA). |
| `status` | `character varying(20)` | no |  | Estado editorial. |
| `id_metadata` | `integer` | no | → TransformationMetadata | Imagen (TransformationMetadata). |

### TransformationOBJCuration

Rondas de curación de cada contribución. Comentarios de los curadores ELIMINADOS en el respaldo público.

32 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la ronda. |
| `id_transformation` | `integer` | no | → UserTransformationOBJ | Contribución curada (UserTransformationOBJ). |
| `id_curator` | `character varying(256)` | no | → User | Curador (User.email, seudónimo). |
| `created_at` | `timestamp with time zone` | no |  | Fecha de la ronda. |
| `comment_basic_information` | `text` | sí |  | Comentario del curador sobre la sección basic_information. Eliminado. |
| `comment_transformation_process` | `text` | sí |  | Comentario del curador sobre la sección transformation_process. Eliminado. |
| `comment_scalability` | `text` | sí |  | Comentario del curador sobre la sección scalability. Eliminado. |
| `comment_sustainability` | `text` | sí |  | Comentario del curador sobre la sección sustainability. Eliminado. |
| `comment_market` | `text` | sí |  | Comentario del curador sobre la sección market. Eliminado. |
| `comment_regulations` | `text` | sí |  | Comentario del curador sobre la sección regulations. Eliminado. |
| `publish` | `boolean` | sí |  | Decisión: true publicar, false pedir cambios. |
| `committed` | `boolean` | no |  | La ronda se cerró (las abiertas caducan: delete_expired_ongoing_curations). |

### CuratorApplication

Postulaciones para ser curador. Motivación ELIMINADA en el respaldo público.

24 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador de la postulación. |
| `id_applicant` | `character varying(256)` | no | → User | Postulante (User.email, seudónimo). |
| `created_at` | `timestamp with time zone` | no |  | Fecha de la postulación, truncada al mes. |
| `description` | `character varying(512)` | no |  | Motivación. Vaciada. |
| `accepted` | `boolean` | sí |  | Resultado: true aceptada, false rechazada, null pendiente. |

### UserTransformationCrowdSourcingLike

Valoraciones comunitarias de las oportunidades (get_transformation_likes las agrega).

84 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `type` | `integer` | no | PK → CrowdSourcingLike | Tipo de valoración (CrowdSourcingLike). |
| `id_user` | `character varying(256)` | no | PK → User | Quien valora (User.email, seudónimo). |
| `id_transformation` | `integer` | no | PK → Transformation | Oportunidad valorada. |
| `created_at` | `timestamp with time zone` | no |  | Fecha, truncada al día. |

## Catálogos

### Language

Idiomas del portal: 1 inglés (por defecto), 2 español, 3 portugués.

3 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id_language` | `integer` | no | PK | Identificador del idioma. |
| `name` | `character varying(40)` | no |  | Nombre del idioma en su propia lengua. |
| `short_name` | `character varying(2)` | no |  | Código ISO 639-1. |
| `default` | `boolean` | no |  | Idioma por defecto del portal. |

### Location

Catálogo de países, traducido.

750 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `name` | `character varying(256)` | no |  | Nombre del país en el idioma de la fila. |
| `short_name` | `character varying(2)` | no |  | Código ISO 3166-1 alfa-2. |

### SourceType

Catálogo de tipos de fuente de biomasa (cultivos, residuos agrícolas…), traducido.

36 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `type` | `character varying(256)` | no |  | Tipo de fuente en el idioma de la fila. |

### SourceClass

Catálogo de clases de fuente, traducido.

114 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `class` | `character varying(256)` | no |  | Clase de fuente en el idioma de la fila. |

### SourceSubClass

Catálogo de subclases de fuente, traducido.

372 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `sub_class` | `character varying(256)` | no |  | Subclase de fuente en el idioma de la fila. |

### TechnologyReadinessLevel

Catálogo de niveles de madurez tecnológica (TRL 5 a 9, escala de la UE), traducido.

15 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `name` | `character varying(256)` | no |  | Nivel y su definición en el idioma de la fila. |

### Climate

Catálogo de biomas, traducido.

45 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `name` | `character varying(256)` | no |  | Bioma en el idioma de la fila. |

### Currency

Catálogo de monedas, traducido.

108 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `name` | `character varying(256)` | no |  | Nombre de la moneda en el idioma de la fila. |
| `unit` | `character varying(3)` | no |  | Código ISO 4217. |

### SustainableDevelopmentGoal

Los 17 Objetivos de Desarrollo Sostenible, traducidos.

51 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `id` | `integer` | no | PK | Identificador del término; se repite en cada idioma. |
| `id_language` | `integer` | no | PK → Language | Idioma del término (Language). |
| `goal` | `character varying(256)` | no |  | Enunciado del objetivo en el idioma de la fila. |

### CrowdSourcingLike

Tipos de valoración comunitaria: bookmark y viabilidad técnica, económica, ambiental y social.

5 filas.

| Columna | Tipo | Nulo | Clave | Descripción |
|---|---|---|---|---|
| `type` | `integer` | no | PK | Identificador del tipo de valoración. |
| `name` | `character varying(50)` | no |  | Clave del tipo: bookmark, technically_viable, economically_viable, environmentally_viable, socially_viable. |

## Vistas

Las usaba la API del backend (`code/portal/backend/`) para servir el portal. Las columnas que solo repiten una de su tabla de origen llevan la descripción de esa columna.

| Vista | Descripción |
|---|---|
| [`AggregatedBasicInformation`](#aggregatedbasicinformation) | BasicInformation con tipo, clase, subclase, TRL y país resueltos a texto. |
| [`AggregatedCurationForUserTransformationOBJ`](#aggregatedcurationforusertransformationobj) | Rondas de curación con la contribución y su autor, como JSON para la API. |
| [`AggregatedCuratorApplication`](#aggregatedcuratorapplication) | Postulaciones a curador con el perfil del postulante (PartialUser). |
| [`AggregatedMarket`](#aggregatedmarket) | Market con las monedas resueltas a nombre y código. |
| [`AggregatedPartialPublishedTransformation`](#aggregatedpartialpublishedtransformation) | PartialPublishedTransformation con su autor (PartialUser), para la API. |
| [`AggregatedPublishedTransformationModel`](#aggregatedpublishedtransformationmodel) | PublishedTransformation con su autor (PartialUser), para la API. |
| [`AggregatedRegulations`](#aggregatedregulations) | Regulations sin su identificador de fila. |
| [`AggregatedScalability`](#aggregatedscalability) | Scalability con el bioma resuelto a texto. |
| [`AggregatedSustainability`](#aggregatedsustainability) | Sustainability con la lista de sus ODS. |
| [`AggregatedTransformationProcess`](#aggregatedtransformationprocess) | TransformationProcess con sus evidencias documentales como JSON. |
| [`AggregatedUserTransformationOBJ`](#aggregatedusertransformationobj) | Contribuciones con su autor e imagen, como JSON para la API. |
| [`PartialPublishedTransformation`](#partialpublishedtransformation) | Resumen de cada oportunidad publicada por idioma (especie, material, imagen) para los listados. |
| [`PartialUser`](#partialuser) | Perfil reducido de usuario para la API. |
| [`PublicUser`](#publicuser) | Perfil de usuario para la API. |
| [`PublishedTransformation`](#publishedtransformation) | Oportunidad publicada completa por idioma, como JSON con sus seis secciones: la fuente de raw/portal-export/. |

### AggregatedBasicInformation

BasicInformation con tipo, clase, subclase, TRL y país resueltos a texto.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma de esta versión (Language). |
| `producing_species_name` | `character varying(400)` | Nombre científico de la especie productora. |
| `common_names` | `character varying(400)[]` | Nombres comunes. |
| `biomass_class` | `character varying(3)` | Clase de biomasa: N natural, R residual, P producida. |
| `organic_material_name` | `character varying(400)` | Material orgánico que se transforma (hoja, semilla, cáscara…). |
| `brief_biomass_description` | `character varying(550)` | Descripción breve de la biomasa. |
| `current_uses_or_transformations` | `character varying(400)[]` | Usos o transformaciones actuales. |
| `current_negative_impact` | `character varying(550)` | Impacto negativo actual de la biomasa (residuo, contaminación…). |
| `source_type` | `character varying(256)` | Tipo de fuente, como texto en el idioma de la fila (SourceType). |
| `source_class` | `character varying(256)` | Clase de fuente, como texto en el idioma de la fila (SourceClass). |
| `source_sub_class` | `character varying(256)` | Subclase de fuente, como texto en el idioma de la fila (SourceSubClass). |
| `trl_eu` | `character varying(256)` | Nivel de madurez tecnológica (TRL, escala de la UE), como texto en el idioma de la fila. |
| `location` | `json` | País, como JSON {name, short_name} en el idioma de la fila (Location). |

### AggregatedCurationForUserTransformationOBJ

Rondas de curación con la contribución y su autor, como JSON para la API.

| Columna | Tipo | Descripción |
|---|---|---|
| `id` | `integer` | Identificador de la ronda. |
| `id_transformation` | `integer` | Contribución curada (UserTransformationOBJ). |
| `id_curator` | `character varying(256)` | Curador (User.email, seudónimo). |
| `created_at` | `timestamp with time zone` | Fecha de la ronda. |
| `committed` | `boolean` | La ronda se cerró (las abiertas caducan: delete_expired_ongoing_curations). |
| `status` | `character varying(20)` | Estado editorial. |
| `result` | `json` | JSON que entrega la vista: Rondas de curación con la contribución y su autor, como JSON para la API. |

### AggregatedCuratorApplication

Postulaciones a curador con el perfil del postulante (PartialUser).

| Columna | Tipo | Descripción |
|---|---|---|
| `id` | `integer` | Identificador de la postulación. |
| `id_applicant` | `character varying(256)` | Postulante (User.email, seudónimo). |
| `created_at` | `timestamp with time zone` | Fecha de la postulación, truncada al mes. |
| `accepted` | `boolean` | Resultado: true aceptada, false rechazada, null pendiente. |
| `result` | `json` | JSON que entrega la vista: Postulaciones a curador con el perfil del postulante (PartialUser). |

### AggregatedMarket

Market con las monedas resueltas a nombre y código.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma de esta versión (Language). |
| `production_estimated_value` | `numeric` | Valor estimado de la producción. |
| `production_estimated_unit` | `character varying(128)` | Unidad de production_estimated_value. |
| `economical_estimated_value` | `numeric` | Valor económico estimado. |
| `economical_estimated_unit` | `character varying(128)` | Unidad de economical_estimated_value. |
| `market_analysis` | `text` | Análisis de mercado. |
| `structure_costs_analysis` | `text` | Análisis de la estructura de costos. |
| `referent_region_businesses` | `character varying(400)[]` | Empresas referentes en la región. |
| `donors_financing_institutions` | `character varying(400)[]` | Donantes e instituciones de financiamiento. |
| `production_estimated_currency` | `json` | Moneda de production_estimated_value (Currency). |
| `economical_estimated_currency` | `json` | Moneda de economical_estimated_value (Currency). |

### AggregatedPartialPublishedTransformation

PartialPublishedTransformation con su autor (PartialUser), para la API.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma (Language). |
| `created_at` | `timestamp with time zone` | Fecha de alta de la contribución de la que procede (se conserva al publicarse). La de publicación es la de su última ronda de curación (TransformationOBJCuration). |
| `result` | `json` | JSON que entrega la vista: PartialPublishedTransformation con su autor (PartialUser), para la API. |

### AggregatedPublishedTransformationModel

PublishedTransformation con su autor (PartialUser), para la API.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma (Language). |
| `result` | `json` | JSON que entrega la vista: PublishedTransformation con su autor (PartialUser), para la API. |

### AggregatedRegulations

Regulations sin su identificador de fila.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma de esta versión (Language). |
| `indigenous_people_logistics` | `character varying(1600)` | Consideraciones sobre pueblos indígenas. |
| `permissions_access_resource` | `character varying(1600)` | Permisos de acceso al recurso. |
| `regulations` | `character varying(1600)` | Normativa aplicable. |
| `certifications` | `character varying(1600)` | Certificaciones. |
| `quality_risks_standards` | `character varying(1600)` | Riesgos y estándares de calidad. |
| `waste_management` | `character varying(1600)` | Gestión de residuos. |

### AggregatedScalability

Scalability con el bioma resuelto a texto.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma de esta versión (Language). |
| `required_equipment` | `character varying(400)[]` | Equipos necesarios. |
| `required_supplies` | `character varying(400)[]` | Insumos necesarios. |
| `required_skills` | `character varying(400)[]` | Capacidades necesarias. |
| `min_value` | `numeric` | Volumen mínimo de biomasa disponible. |
| `min_unit` | `character varying(128)` | Unidad de min_value. |
| `max_value` | `numeric` | Volumen máximo de biomasa disponible. |
| `max_unit` | `character varying(128)` | Unidad de max_value. |
| `logistical_scalability` | `character varying(3)` | Escalable logísticamente: yes · no · idk. |
| `logistical_scalability_challenges` | `text` | Retos logísticos. |
| `economical_scalability` | `character varying(3)` | Escalable económicamente: yes · no · idk. |
| `economical_scalability_challenges` | `text` | Retos económicos. |
| `technical_scalability` | `character varying(3)` | Escalable técnicamente: yes · no · idk. |
| `technical_scalability_challenges` | `text` | Retos técnicos para escalar. |
| `geographical_location` | `jsonb` | Ubicación geográfica (JSON). Campo deshabilitado en el formulario; sin datos. |
| `annual_availability` | `integer` | Meses del año en que hay biomasa, como campo de 12 bits con enero en el bit más significativo (4095 = todo el año; 1920 = febrero a mayo). Ver utils/bitfield.js del frontend. |
| `climate` | `character varying(256)` | Bioma o clima, como texto en el idioma de la fila (Climate). |

### AggregatedSustainability

Sustainability con la lista de sus ODS.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma de esta versión (Language). |
| `contributes_species_preservation` | `character varying(1600)` | Cómo contribuye a la preservación de la especie. |
| `contributes_circular_economy` | `character varying(1600)` | Cómo contribuye a la economía circular. |
| `closes_productive_cycle_gap` | `boolean` | Cierra una brecha del ciclo productivo. |
| `replaces_materials_fossil_origin` | `boolean` | Sustituye materiales de origen fósil. |
| `reduces_greenhouse_effect_gasses` | `boolean` | Reduce gases de efecto invernadero. |
| `sustainable_development_goals` | `json` | Lista JSON de los ODS de la oportunidad, en el idioma de la fila. |

### AggregatedTransformationProcess

TransformationProcess con sus evidencias documentales como JSON.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Oportunidad (Transformation). |
| `id_language` | `integer` | Idioma de esta versión (Language). |
| `developed_technologies` | `character varying(400)[]` | Tecnologías desarrolladas o empleadas. |
| `products_or_services` | `character varying(400)[]` | Productos o servicios resultantes. |
| `industrial_applications` | `character varying(400)[]` | Aplicaciones industriales. |
| `associated_pollutants` | `character varying(400)[]` | Contaminantes asociados al proceso. |
| `patents_associated` | `character varying(3)` | Hay patentes asociadas: yes · no · idk (no se sabe). |
| `licenses_emitted` | `character varying(3)` | Se han emitido licencias: yes · no · idk. |
| `free_access` | `character varying(3)` | La tecnología es de libre acceso: yes · no · idk. |
| `brief_description` | `character varying(550)` | Descripción breve del proceso. |
| `evidences` | `json` | Lista JSON de evidencias documentales: evidence_url, url_description, publishing_year. |

### AggregatedUserTransformationOBJ

Contribuciones con su autor e imagen, como JSON para la API.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Identificador de la contribución; al publicarse, es el de Transformation. |
| `id_user` | `character varying(256)` | Quien contribuyó (User.email, seudónimo). |
| `status` | `character varying(20)` | Estado editorial. |
| `created_at` | `timestamp with time zone` | Alta de la contribución. |
| `result` | `json` | JSON que entrega la vista: Contribuciones con su autor e imagen, como JSON para la API. |

### PartialPublishedTransformation

Resumen de cada oportunidad publicada por idioma (especie, material, imagen) para los listados.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Identificador de la oportunidad; es el mismo de su contribución en UserTransformationOBJ. |
| `id_language` | `integer` | Idioma (Language). |
| `producing_species_name` | `character varying(400)` | Nombre científico de la especie productora. |
| `brief_biomass_description` | `character varying(550)` | Descripción breve de la biomasa. |
| `common_names` | `character varying(400)[]` | Nombres comunes. |
| `organic_material_name` | `character varying(400)` | Material orgánico que se transforma (hoja, semilla, cáscara…). |
| `picture` | `character varying(256)` | URL de la imagen, servida por el portal (dominio transformar.bio, vence el 13-dic-2026). Copia en raw/portal-export/<fecha>/img/. |
| `created_at` | `timestamp with time zone` | Fecha de alta de la contribución de la que procede (se conserva al publicarse). La de publicación es la de su última ronda de curación (TransformationOBJCuration). |

### PartialUser

Perfil reducido de usuario para la API.

| Columna | Tipo | Descripción |
|---|---|---|
| `username` | `character varying(20)` | Nombre de usuario. Seudónimo userNNN. |
| `given_name` | `character varying(45)` | Nombre. Sustituido por «User» (salvo la cuenta transformarai). |
| `family_name` | `character varying(45)` | Apellido. Sustituido por el número del seudónimo. |
| `email` | `character varying(256)` | Clave primaria y referencia de todas las tablas de usuario. Seudónimo user-NNN@example.invalid. |
| `picture` | `character varying(256)` | Foto de perfil. Vaciada (los gravatar derivan del correo). |
| `bio` | `character varying(1000)` | Biografía. Eliminada. |
| `sub` | `character varying(256)` | Identificador de Cognito. Seudónimo anon-user-NNN. |
| `role` | `character varying(45)` | Rol: CONTRIBUTOR (contribuye), EXPERT (cura), ADMINISTRATOR. |
| `socials_linkedin` | `character varying(256)` | LinkedIn. Eliminado. |

### PublicUser

Perfil de usuario para la API.

| Columna | Tipo | Descripción |
|---|---|---|
| `username` | `character varying(20)` | Nombre de usuario. Seudónimo userNNN. |
| `given_name` | `character varying(45)` | Nombre. Sustituido por «User» (salvo la cuenta transformarai). |
| `family_name` | `character varying(45)` | Apellido. Sustituido por el número del seudónimo. |
| `picture` | `character varying(256)` | Foto de perfil. Vaciada (los gravatar derivan del correo). |
| `bio` | `character varying(1000)` | Biografía. Eliminada. |
| `role` | `character varying(45)` | Rol: CONTRIBUTOR (contribuye), EXPERT (cura), ADMINISTRATOR. |
| `created_at` | `timestamp with time zone` | Alta en el portal, truncada al mes. |
| `institution_name` | `character varying(256)` | Institución. Vaciada. |
| `institution_position` | `character varying(256)` | Cargo. Vaciado. |
| `professional_affiliation` | `character varying(256)` | Afiliación profesional (texto libre). Vaciada. |
| `location_country` | `character varying(256)` | País declarado (texto libre). Vacío en el respaldo público: combinado con el rol y la fecha de alta identificaba a muchas personas. |
| `location_province` | `character varying(256)` | Provincia. Vaciada. |
| `location_city` | `character varying(256)` | Ciudad. Vaciada. |
| `email` | `character varying(256)` | Clave primaria y referencia de todas las tablas de usuario. Seudónimo user-NNN@example.invalid. |
| `phone` | `character varying(45)` | Teléfono. Eliminado. |
| `socials_website` | `character varying(256)` | Sitio web. Eliminado. |
| `socials_facebook` | `character varying(256)` | Facebook. Eliminado. |
| `socials_instagram` | `character varying(256)` | Instagram. Eliminado. |
| `socials_twitter` | `character varying(256)` | X/Twitter. Eliminado. |
| `socials_linkedin` | `character varying(256)` | LinkedIn. Eliminado. |

### PublishedTransformation

Oportunidad publicada completa por idioma, como JSON con sus seis secciones: la fuente de raw/portal-export/.

| Columna | Tipo | Descripción |
|---|---|---|
| `id_transformation` | `integer` | Identificador de la oportunidad; es el mismo de su contribución en UserTransformationOBJ. |
| `id_language` | `integer` | Idioma (Language). |
| `result` | `json` | JSON que entrega la vista: Oportunidad publicada completa por idioma, como JSON con sus seis secciones: la fuente de raw/portal-export/. |


## Funciones

| Función | Devuelve | Descripción |
|---|---|---|
| `delete_expired_ongoing_curations(integer)` | `SETOF "TransformationOBJCuration"` | Libera las curaciones abiertas que superan max_age_seconds y devuelve la contribución a AWAITING_CURATION. |
| `get_transformation_likes(integer)` | `jsonb` | Conteo de valoraciones de una oportunidad por tipo (JSON). |
| `get_transformation_user_liked(integer,character varying)` | `jsonb` | Valoraciones que un usuario dio a una oportunidad (JSON de booleanos). |
