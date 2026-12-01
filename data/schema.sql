--
-- PostgreSQL database dump
--


-- Dumped from database version 14.24 (Homebrew)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: TransformationOBJCuration; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."TransformationOBJCuration" (
    id integer NOT NULL,
    id_transformation integer NOT NULL,
    id_curator character varying(256) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    comment_basic_information text,
    comment_transformation_process text,
    comment_scalability text,
    comment_sustainability text,
    comment_market text,
    comment_regulations text,
    publish boolean,
    committed boolean NOT NULL
);


--
-- Name: TABLE "TransformationOBJCuration"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."TransformationOBJCuration" IS 'Rondas de curación de cada contribución. Comentarios de los curadores ELIMINADOS en el respaldo público.';


--
-- Name: COLUMN "TransformationOBJCuration".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".id IS 'Identificador de la ronda.';


--
-- Name: COLUMN "TransformationOBJCuration".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".id_transformation IS 'Contribución curada (UserTransformationOBJ).';


--
-- Name: COLUMN "TransformationOBJCuration".id_curator; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".id_curator IS 'Curador (User.email, seudónimo).';


--
-- Name: COLUMN "TransformationOBJCuration".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".created_at IS 'Fecha de la ronda.';


--
-- Name: COLUMN "TransformationOBJCuration".comment_basic_information; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".comment_basic_information IS 'Comentario del curador sobre la sección basic_information. Eliminado.';


--
-- Name: COLUMN "TransformationOBJCuration".comment_transformation_process; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".comment_transformation_process IS 'Comentario del curador sobre la sección transformation_process. Eliminado.';


--
-- Name: COLUMN "TransformationOBJCuration".comment_scalability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".comment_scalability IS 'Comentario del curador sobre la sección scalability. Eliminado.';


--
-- Name: COLUMN "TransformationOBJCuration".comment_sustainability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".comment_sustainability IS 'Comentario del curador sobre la sección sustainability. Eliminado.';


--
-- Name: COLUMN "TransformationOBJCuration".comment_market; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".comment_market IS 'Comentario del curador sobre la sección market. Eliminado.';


--
-- Name: COLUMN "TransformationOBJCuration".comment_regulations; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".comment_regulations IS 'Comentario del curador sobre la sección regulations. Eliminado.';


--
-- Name: COLUMN "TransformationOBJCuration".publish; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".publish IS 'Decisión: true publicar, false pedir cambios.';


--
-- Name: COLUMN "TransformationOBJCuration".committed; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationOBJCuration".committed IS 'La ronda se cerró (las abiertas caducan: delete_expired_ongoing_curations).';


--
-- Name: delete_expired_ongoing_curations(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.delete_expired_ongoing_curations(max_age_seconds integer) RETURNS SETOF public."TransformationOBJCuration"
    LANGUAGE plpgsql
    AS $$
    BEGIN
        CREATE TEMPORARY TABLE TempCuration ON COMMIT DROP AS (
            SELECT C.* FROM "TransformationOBJCuration" AS C
                LEFT JOIN "UserTransformationOBJ" T on C.id_transformation = T.id_transformation
                WHERE NOT C.committed AND T.status = 'IN_CURATION' AND extract(EPOCH FROM now()) - extract(EPOCH FROM C.created_at) > max_age_seconds
        );

        DELETE FROM "TransformationOBJCuration"
            WHERE id IN (SELECT id FROM TempCuration);

        UPDATE "UserTransformationOBJ"
            SET status = 'AWAITING_CURATION'
            WHERE id_transformation IN (SELECT id_transformation FROM TempCuration);

        RETURN QUERY (SELECT * FROM TempCuration);
    END;
$$;


--
-- Name: FUNCTION delete_expired_ongoing_curations(max_age_seconds integer); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.delete_expired_ongoing_curations(max_age_seconds integer) IS 'Libera las curaciones abiertas que superan max_age_seconds y devuelve la contribución a AWAITING_CURATION.';


--
-- Name: get_transformation_likes(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_transformation_likes(id_transformation integer) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $_$
    DECLARE
        initialCount jsonb;
        currentCount jsonb;
    BEGIN
        SELECT jsonb_object_agg(name, 0) INTO initialCount FROM "CrowdSourcingLike";

        SELECT jsonb_object_agg(current.name, current.count) INTO currentCount FROM (
            SELECT
                CL.name, COUNT(CL.name) AS count
            FROM "UserTransformationCrowdSourcingLike" AS TL
                LEFT JOIN "CrowdSourcingLike" AS CL ON TL.type = CL.type
                WHERE TL.id_transformation = $1
                GROUP BY CL.name
        ) AS current;

        RETURN COALESCE(jsonb_concat(initialCount, currentCount), initialCount);
    END;
$_$;


--
-- Name: FUNCTION get_transformation_likes(id_transformation integer); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.get_transformation_likes(id_transformation integer) IS 'Conteo de valoraciones de una oportunidad por tipo (JSON).';


--
-- Name: get_transformation_user_liked(integer, character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_transformation_user_liked(id_transformation integer, id_user character varying) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $_$
    DECLARE
        initialLiked jsonb;
        currentLiked jsonb;
    BEGIN
        SELECT jsonb_object_agg(name, false) INTO initialLiked FROM "CrowdSourcingLike";

        SELECT
            json_object_agg(CL.name, true) INTO currentLiked
        FROM "UserTransformationCrowdSourcingLike" AS TL
            LEFT JOIN "CrowdSourcingLike" AS CL ON TL.type = CL.type
            WHERE TL.id_transformation = $1 AND TL.id_user = $2;

        RETURN COALESCE(jsonb_concat(initialLiked, currentLiked), initialLiked);
    END;
$_$;


--
-- Name: FUNCTION get_transformation_user_liked(id_transformation integer, id_user character varying); Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON FUNCTION public.get_transformation_user_liked(id_transformation integer, id_user character varying) IS 'Valoraciones que un usuario dio a una oportunidad (JSON de booleanos).';


--
-- Name: BasicInformation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."BasicInformation" (
    id integer NOT NULL,
    id_transformation integer NOT NULL,
    id_language integer NOT NULL,
    id_source_type integer NOT NULL,
    id_source_class integer NOT NULL,
    id_source_sub_class integer NOT NULL,
    id_location integer NOT NULL,
    id_trl_eu integer NOT NULL,
    producing_species_name character varying(400) NOT NULL,
    common_names character varying(400)[] NOT NULL,
    biomass_class character varying(3) NOT NULL,
    organic_material_name character varying(400) NOT NULL,
    brief_biomass_description character varying(550) NOT NULL,
    current_uses_or_transformations character varying(400)[] NOT NULL,
    current_negative_impact character varying(550) NOT NULL
);


--
-- Name: TABLE "BasicInformation"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."BasicInformation" IS 'Sección 1 — la biomasa: especie, material orgánico, clasificación de la fuente, ubicación y madurez tecnológica.';


--
-- Name: COLUMN "BasicInformation".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id IS 'Identificador de la fila (una por oportunidad e idioma).';


--
-- Name: COLUMN "BasicInformation".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "BasicInformation".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "BasicInformation".id_source_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id_source_type IS 'Tipo de fuente (SourceType).';


--
-- Name: COLUMN "BasicInformation".id_source_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id_source_class IS 'Clase de fuente (SourceClass).';


--
-- Name: COLUMN "BasicInformation".id_source_sub_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id_source_sub_class IS 'Subclase de fuente (SourceSubClass).';


--
-- Name: COLUMN "BasicInformation".id_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id_location IS 'País (Location).';


--
-- Name: COLUMN "BasicInformation".id_trl_eu; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".id_trl_eu IS 'Nivel de madurez tecnológica, escala de la UE (TechnologyReadinessLevel).';


--
-- Name: COLUMN "BasicInformation".producing_species_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".producing_species_name IS 'Nombre científico de la especie productora.';


--
-- Name: COLUMN "BasicInformation".common_names; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".common_names IS 'Nombres comunes.';


--
-- Name: COLUMN "BasicInformation".biomass_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".biomass_class IS 'Clase de biomasa: N natural, R residual, P producida.';


--
-- Name: COLUMN "BasicInformation".organic_material_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".organic_material_name IS 'Material orgánico que se transforma (hoja, semilla, cáscara…).';


--
-- Name: COLUMN "BasicInformation".brief_biomass_description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".brief_biomass_description IS 'Descripción breve de la biomasa.';


--
-- Name: COLUMN "BasicInformation".current_uses_or_transformations; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".current_uses_or_transformations IS 'Usos o transformaciones actuales.';


--
-- Name: COLUMN "BasicInformation".current_negative_impact; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."BasicInformation".current_negative_impact IS 'Impacto negativo actual de la biomasa (residuo, contaminación…).';


--
-- Name: Location; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Location" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    name character varying(256) NOT NULL,
    short_name character varying(2) NOT NULL
);


--
-- Name: TABLE "Location"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Location" IS 'Catálogo de países, traducido.';


--
-- Name: COLUMN "Location".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Location".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "Location".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Location".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "Location".name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Location".name IS 'Nombre del país en el idioma de la fila.';


--
-- Name: COLUMN "Location".short_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Location".short_name IS 'Código ISO 3166-1 alfa-2.';


--
-- Name: SourceClass; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."SourceClass" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    class character varying(256) NOT NULL
);


--
-- Name: TABLE "SourceClass"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."SourceClass" IS 'Catálogo de clases de fuente, traducido.';


--
-- Name: COLUMN "SourceClass".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceClass".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "SourceClass".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceClass".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "SourceClass".class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceClass".class IS 'Clase de fuente en el idioma de la fila.';


--
-- Name: SourceSubClass; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."SourceSubClass" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    sub_class character varying(256) NOT NULL
);


--
-- Name: TABLE "SourceSubClass"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."SourceSubClass" IS 'Catálogo de subclases de fuente, traducido.';


--
-- Name: COLUMN "SourceSubClass".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceSubClass".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "SourceSubClass".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceSubClass".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "SourceSubClass".sub_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceSubClass".sub_class IS 'Subclase de fuente en el idioma de la fila.';


--
-- Name: SourceType; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."SourceType" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    type character varying(256) NOT NULL
);


--
-- Name: TABLE "SourceType"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."SourceType" IS 'Catálogo de tipos de fuente de biomasa (cultivos, residuos agrícolas…), traducido.';


--
-- Name: COLUMN "SourceType".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceType".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "SourceType".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceType".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "SourceType".type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SourceType".type IS 'Tipo de fuente en el idioma de la fila.';


--
-- Name: TechnologyReadinessLevel; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."TechnologyReadinessLevel" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    name character varying(256) NOT NULL
);


--
-- Name: TABLE "TechnologyReadinessLevel"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."TechnologyReadinessLevel" IS 'Catálogo de niveles de madurez tecnológica (TRL 5 a 9, escala de la UE), traducido.';


--
-- Name: COLUMN "TechnologyReadinessLevel".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TechnologyReadinessLevel".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "TechnologyReadinessLevel".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TechnologyReadinessLevel".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "TechnologyReadinessLevel".name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TechnologyReadinessLevel".name IS 'Nivel y su definición en el idioma de la fila.';


--
-- Name: AggregatedBasicInformation; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedBasicInformation" AS
 SELECT b.id_transformation,
    b.id_language,
    b.producing_species_name,
    b.common_names,
    b.biomass_class,
    b.organic_material_name,
    b.brief_biomass_description,
    b.current_uses_or_transformations,
    b.current_negative_impact,
    s.type AS source_type,
    c.class AS source_class,
    sc.sub_class AS source_sub_class,
    t.name AS trl_eu,
    json_build_object('name', l.name, 'short_name', l.short_name) AS location
   FROM (((((public."BasicInformation" b
     LEFT JOIN public."SourceType" s ON (((b.id_source_type = s.id) AND (b.id_language = s.id_language))))
     LEFT JOIN public."SourceClass" c ON (((b.id_source_class = c.id) AND (b.id_language = c.id_language))))
     LEFT JOIN public."SourceSubClass" sc ON (((b.id_source_sub_class = sc.id) AND (b.id_language = sc.id_language))))
     LEFT JOIN public."TechnologyReadinessLevel" t ON (((b.id_trl_eu = t.id) AND (b.id_language = t.id_language))))
     LEFT JOIN public."Location" l ON (((b.id_location = l.id) AND (b.id_language = l.id_language))));


--
-- Name: VIEW "AggregatedBasicInformation"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedBasicInformation" IS 'BasicInformation con tipo, clase, subclase, TRL y país resueltos a texto.';


--
-- Name: COLUMN "AggregatedBasicInformation".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedBasicInformation".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "AggregatedBasicInformation".producing_species_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".producing_species_name IS 'Nombre científico de la especie productora.';


--
-- Name: COLUMN "AggregatedBasicInformation".common_names; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".common_names IS 'Nombres comunes.';


--
-- Name: COLUMN "AggregatedBasicInformation".biomass_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".biomass_class IS 'Clase de biomasa: N natural, R residual, P producida.';


--
-- Name: COLUMN "AggregatedBasicInformation".organic_material_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".organic_material_name IS 'Material orgánico que se transforma (hoja, semilla, cáscara…).';


--
-- Name: COLUMN "AggregatedBasicInformation".brief_biomass_description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".brief_biomass_description IS 'Descripción breve de la biomasa.';


--
-- Name: COLUMN "AggregatedBasicInformation".current_uses_or_transformations; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".current_uses_or_transformations IS 'Usos o transformaciones actuales.';


--
-- Name: COLUMN "AggregatedBasicInformation".current_negative_impact; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".current_negative_impact IS 'Impacto negativo actual de la biomasa (residuo, contaminación…).';


--
-- Name: COLUMN "AggregatedBasicInformation".source_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".source_type IS 'Tipo de fuente, como texto en el idioma de la fila (SourceType).';


--
-- Name: COLUMN "AggregatedBasicInformation".source_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".source_class IS 'Clase de fuente, como texto en el idioma de la fila (SourceClass).';


--
-- Name: COLUMN "AggregatedBasicInformation".source_sub_class; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".source_sub_class IS 'Subclase de fuente, como texto en el idioma de la fila (SourceSubClass).';


--
-- Name: COLUMN "AggregatedBasicInformation".trl_eu; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".trl_eu IS 'Nivel de madurez tecnológica (TRL, escala de la UE), como texto en el idioma de la fila.';


--
-- Name: COLUMN "AggregatedBasicInformation".location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedBasicInformation".location IS 'País, como JSON {name, short_name} en el idioma de la fila (Location).';


--
-- Name: User; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."User" (
    email character varying(256) NOT NULL,
    sub character varying(256) NOT NULL,
    username character varying(20) NOT NULL,
    given_name character varying(45) NOT NULL,
    family_name character varying(45) NOT NULL,
    locale character varying(5) NOT NULL,
    role character varying(45) NOT NULL,
    picture character varying(256) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    email_verified boolean NOT NULL,
    institution_name character varying(256) NOT NULL,
    institution_position character varying(256) NOT NULL,
    professional_affiliation character varying(256) NOT NULL,
    location_country character varying(256) NOT NULL,
    location_province character varying(256) NOT NULL,
    location_city character varying(256) NOT NULL,
    phone character varying(45),
    socials_website character varying(256),
    socials_facebook character varying(256),
    socials_instagram character varying(256),
    socials_twitter character varying(256),
    socials_linkedin character varying(256),
    bio character varying(1000),
    email_notifications_enabled boolean DEFAULT true
);


--
-- Name: TABLE "User"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."User" IS 'Cuentas del portal (autenticación con Amazon Cognito). SEUDONIMIZADA: user-NNN por orden de alta; sin nombres, contacto, institución ni perfil. La cuenta transformarai es la del pipeline de IA generativa de la Fase 2.';


--
-- Name: COLUMN "User".email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".email IS 'Clave primaria y referencia de todas las tablas de usuario. Seudónimo user-NNN@example.invalid.';


--
-- Name: COLUMN "User".sub; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".sub IS 'Identificador de Cognito. Seudónimo anon-user-NNN.';


--
-- Name: COLUMN "User".username; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".username IS 'Nombre de usuario. Seudónimo userNNN.';


--
-- Name: COLUMN "User".given_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".given_name IS 'Nombre. Sustituido por «User» (salvo la cuenta transformarai).';


--
-- Name: COLUMN "User".family_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".family_name IS 'Apellido. Sustituido por el número del seudónimo.';


--
-- Name: COLUMN "User".locale; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".locale IS 'Idioma preferido: en · es · pt.';


--
-- Name: COLUMN "User".role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".role IS 'Rol: CONTRIBUTOR (contribuye), EXPERT (cura), ADMINISTRATOR.';


--
-- Name: COLUMN "User".picture; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".picture IS 'Foto de perfil. Vaciada (los gravatar derivan del correo).';


--
-- Name: COLUMN "User".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".created_at IS 'Alta en el portal, truncada al mes.';


--
-- Name: COLUMN "User".email_verified; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".email_verified IS 'El correo fue verificado.';


--
-- Name: COLUMN "User".institution_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".institution_name IS 'Institución. Vaciada.';


--
-- Name: COLUMN "User".institution_position; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".institution_position IS 'Cargo. Vaciado.';


--
-- Name: COLUMN "User".professional_affiliation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".professional_affiliation IS 'Afiliación profesional (texto libre). Vaciada.';


--
-- Name: COLUMN "User".location_country; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".location_country IS 'País declarado (texto libre). Vacío en el respaldo público: combinado con el rol y la fecha de alta identificaba a muchas personas.';


--
-- Name: COLUMN "User".location_province; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".location_province IS 'Provincia. Vaciada.';


--
-- Name: COLUMN "User".location_city; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".location_city IS 'Ciudad. Vaciada.';


--
-- Name: COLUMN "User".phone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".phone IS 'Teléfono. Eliminado.';


--
-- Name: COLUMN "User".socials_website; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".socials_website IS 'Sitio web. Eliminado.';


--
-- Name: COLUMN "User".socials_facebook; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".socials_facebook IS 'Facebook. Eliminado.';


--
-- Name: COLUMN "User".socials_instagram; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".socials_instagram IS 'Instagram. Eliminado.';


--
-- Name: COLUMN "User".socials_twitter; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".socials_twitter IS 'X/Twitter. Eliminado.';


--
-- Name: COLUMN "User".socials_linkedin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".socials_linkedin IS 'LinkedIn. Eliminado.';


--
-- Name: COLUMN "User".bio; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".bio IS 'Biografía. Eliminada.';


--
-- Name: COLUMN "User".email_notifications_enabled; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."User".email_notifications_enabled IS 'Acepta notificaciones por correo.';


--
-- Name: PartialUser; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."PartialUser" AS
 SELECT "User".username,
    "User".given_name,
    "User".family_name,
    "User".email,
    "User".picture,
    "User".bio,
    "User".sub,
    "User".role,
    "User".socials_linkedin
   FROM public."User";


--
-- Name: VIEW "PartialUser"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."PartialUser" IS 'Perfil reducido de usuario para la API.';


--
-- Name: COLUMN "PartialUser".username; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".username IS 'Nombre de usuario. Seudónimo userNNN.';


--
-- Name: COLUMN "PartialUser".given_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".given_name IS 'Nombre. Sustituido por «User» (salvo la cuenta transformarai).';


--
-- Name: COLUMN "PartialUser".family_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".family_name IS 'Apellido. Sustituido por el número del seudónimo.';


--
-- Name: COLUMN "PartialUser".email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".email IS 'Clave primaria y referencia de todas las tablas de usuario. Seudónimo user-NNN@example.invalid.';


--
-- Name: COLUMN "PartialUser".picture; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".picture IS 'Foto de perfil. Vaciada (los gravatar derivan del correo).';


--
-- Name: COLUMN "PartialUser".bio; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".bio IS 'Biografía. Eliminada.';


--
-- Name: COLUMN "PartialUser".sub; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".sub IS 'Identificador de Cognito. Seudónimo anon-user-NNN.';


--
-- Name: COLUMN "PartialUser".role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".role IS 'Rol: CONTRIBUTOR (contribuye), EXPERT (cura), ADMINISTRATOR.';


--
-- Name: COLUMN "PartialUser".socials_linkedin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialUser".socials_linkedin IS 'LinkedIn. Eliminado.';


--
-- Name: TransformationMetadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."TransformationMetadata" (
    id integer NOT NULL,
    picture character varying(256) NOT NULL
);


--
-- Name: TABLE "TransformationMetadata"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."TransformationMetadata" IS 'Recursos no textuales de una oportunidad o contribución.';


--
-- Name: COLUMN "TransformationMetadata".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationMetadata".id IS 'Identificador del recurso.';


--
-- Name: COLUMN "TransformationMetadata".picture; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationMetadata".picture IS 'URL de la imagen, servida por el portal (dominio transformar.bio, vence el 13-dic-2026). Copia en raw/portal-export/<fecha>/img/.';


--
-- Name: UserTransformationOBJ; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."UserTransformationOBJ" (
    id_transformation integer NOT NULL,
    id_user character varying(256) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    transformation_obj jsonb NOT NULL,
    log_description text,
    status character varying(20) NOT NULL,
    id_metadata integer NOT NULL
);


--
-- Name: TABLE "UserTransformationOBJ"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."UserTransformationOBJ" IS 'Contribuciones: el formulario completo como JSON y su estado en el flujo editorial (DRAFT → AWAITING_CURATION → IN_CURATION → CHANGES_REQUESTED | PUBLISHED). En el respaldo público, solo las PUBLISHED; las no publicadas están en el íntegro.';


--
-- Name: COLUMN "UserTransformationOBJ".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationOBJ".id_transformation IS 'Identificador de la contribución; al publicarse, es el de Transformation.';


--
-- Name: COLUMN "UserTransformationOBJ".id_user; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationOBJ".id_user IS 'Quien contribuyó (User.email, seudónimo).';


--
-- Name: COLUMN "UserTransformationOBJ".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationOBJ".created_at IS 'Alta de la contribución.';


--
-- Name: COLUMN "UserTransformationOBJ".transformation_obj; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationOBJ".transformation_obj IS 'Contenido del formulario en el idioma original, con las seis secciones como claves.';


--
-- Name: COLUMN "UserTransformationOBJ".log_description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationOBJ".log_description IS 'Nota de importación (contribuciones cargadas por el pipeline de IA).';


--
-- Name: COLUMN "UserTransformationOBJ".status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationOBJ".status IS 'Estado editorial.';


--
-- Name: COLUMN "UserTransformationOBJ".id_metadata; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationOBJ".id_metadata IS 'Imagen (TransformationMetadata).';


--
-- Name: AggregatedCurationForUserTransformationOBJ; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedCurationForUserTransformationOBJ" AS
 SELECT c.id,
    c.id_transformation,
    c.id_curator,
    c.created_at,
    c.committed,
    t.status,
    json_build_object('curation', c.*, 'transformation', json_build_object('id_transformation', t.id_transformation, 'created_at', t.created_at, 'transformation_obj', t.transformation_obj, 'log_description', t.log_description, 'status', t.status, 'author', u.*, 'metadata', json_build_object('picture', m.picture))) AS result
   FROM (((public."TransformationOBJCuration" c
     LEFT JOIN public."UserTransformationOBJ" t ON ((c.id_transformation = t.id_transformation)))
     LEFT JOIN public."TransformationMetadata" m ON ((t.id_metadata = m.id)))
     LEFT JOIN public."PartialUser" u ON (((t.id_user)::text = (u.email)::text)));


--
-- Name: VIEW "AggregatedCurationForUserTransformationOBJ"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedCurationForUserTransformationOBJ" IS 'Rondas de curación con la contribución y su autor, como JSON para la API.';


--
-- Name: COLUMN "AggregatedCurationForUserTransformationOBJ".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCurationForUserTransformationOBJ".id IS 'Identificador de la ronda.';


--
-- Name: COLUMN "AggregatedCurationForUserTransformationOBJ".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCurationForUserTransformationOBJ".id_transformation IS 'Contribución curada (UserTransformationOBJ).';


--
-- Name: COLUMN "AggregatedCurationForUserTransformationOBJ".id_curator; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCurationForUserTransformationOBJ".id_curator IS 'Curador (User.email, seudónimo).';


--
-- Name: COLUMN "AggregatedCurationForUserTransformationOBJ".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCurationForUserTransformationOBJ".created_at IS 'Fecha de la ronda.';


--
-- Name: COLUMN "AggregatedCurationForUserTransformationOBJ".committed; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCurationForUserTransformationOBJ".committed IS 'La ronda se cerró (las abiertas caducan: delete_expired_ongoing_curations).';


--
-- Name: COLUMN "AggregatedCurationForUserTransformationOBJ".status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCurationForUserTransformationOBJ".status IS 'Estado editorial.';


--
-- Name: COLUMN "AggregatedCurationForUserTransformationOBJ".result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCurationForUserTransformationOBJ".result IS 'JSON que entrega la vista: Rondas de curación con la contribución y su autor, como JSON para la API.';


--
-- Name: CuratorApplication; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."CuratorApplication" (
    id integer NOT NULL,
    id_applicant character varying(256) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    description character varying(512) NOT NULL,
    accepted boolean
);


--
-- Name: TABLE "CuratorApplication"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."CuratorApplication" IS 'Postulaciones para ser curador. Motivación ELIMINADA en el respaldo público.';


--
-- Name: COLUMN "CuratorApplication".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."CuratorApplication".id IS 'Identificador de la postulación.';


--
-- Name: COLUMN "CuratorApplication".id_applicant; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."CuratorApplication".id_applicant IS 'Postulante (User.email, seudónimo).';


--
-- Name: COLUMN "CuratorApplication".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."CuratorApplication".created_at IS 'Fecha de la postulación, truncada al mes.';


--
-- Name: COLUMN "CuratorApplication".description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."CuratorApplication".description IS 'Motivación. Vaciada.';


--
-- Name: COLUMN "CuratorApplication".accepted; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."CuratorApplication".accepted IS 'Resultado: true aceptada, false rechazada, null pendiente.';


--
-- Name: AggregatedCuratorApplication; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedCuratorApplication" AS
 SELECT c.id,
    c.id_applicant,
    c.created_at,
    c.accepted,
    json_build_object('id', c.id, 'id_applicant', c.id_applicant, 'created_at', c.created_at, 'description', c.description, 'accepted', c.accepted, 'applicant', u.*) AS result
   FROM (public."CuratorApplication" c
     LEFT JOIN public."PartialUser" u ON (((u.email)::text = (c.id_applicant)::text)));


--
-- Name: VIEW "AggregatedCuratorApplication"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedCuratorApplication" IS 'Postulaciones a curador con el perfil del postulante (PartialUser).';


--
-- Name: COLUMN "AggregatedCuratorApplication".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCuratorApplication".id IS 'Identificador de la postulación.';


--
-- Name: COLUMN "AggregatedCuratorApplication".id_applicant; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCuratorApplication".id_applicant IS 'Postulante (User.email, seudónimo).';


--
-- Name: COLUMN "AggregatedCuratorApplication".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCuratorApplication".created_at IS 'Fecha de la postulación, truncada al mes.';


--
-- Name: COLUMN "AggregatedCuratorApplication".accepted; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCuratorApplication".accepted IS 'Resultado: true aceptada, false rechazada, null pendiente.';


--
-- Name: COLUMN "AggregatedCuratorApplication".result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedCuratorApplication".result IS 'JSON que entrega la vista: Postulaciones a curador con el perfil del postulante (PartialUser).';


--
-- Name: Currency; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Currency" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    name character varying(256) NOT NULL,
    unit character varying(3) NOT NULL
);


--
-- Name: TABLE "Currency"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Currency" IS 'Catálogo de monedas, traducido.';


--
-- Name: COLUMN "Currency".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Currency".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "Currency".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Currency".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "Currency".name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Currency".name IS 'Nombre de la moneda en el idioma de la fila.';


--
-- Name: COLUMN "Currency".unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Currency".unit IS 'Código ISO 4217.';


--
-- Name: Market; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Market" (
    id integer NOT NULL,
    id_transformation integer NOT NULL,
    id_language integer NOT NULL,
    production_estimated_value numeric,
    production_estimated_currency integer,
    production_estimated_unit character varying(128),
    market_analysis text,
    economical_estimated_value numeric,
    economical_estimated_currency integer,
    economical_estimated_unit character varying(128),
    structure_costs_analysis text,
    referent_region_businesses character varying(400)[],
    donors_financing_institutions character varying(400)[]
);


--
-- Name: TABLE "Market"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Market" IS 'Sección 5 — mercado: valor estimado de producción y económico, costos, referentes y financiadores.';


--
-- Name: COLUMN "Market".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".id IS 'Identificador de la fila (una por oportunidad e idioma).';


--
-- Name: COLUMN "Market".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "Market".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "Market".production_estimated_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".production_estimated_value IS 'Valor estimado de la producción.';


--
-- Name: COLUMN "Market".production_estimated_currency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".production_estimated_currency IS 'Moneda de production_estimated_value (Currency).';


--
-- Name: COLUMN "Market".production_estimated_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".production_estimated_unit IS 'Unidad de production_estimated_value.';


--
-- Name: COLUMN "Market".market_analysis; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".market_analysis IS 'Análisis de mercado.';


--
-- Name: COLUMN "Market".economical_estimated_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".economical_estimated_value IS 'Valor económico estimado.';


--
-- Name: COLUMN "Market".economical_estimated_currency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".economical_estimated_currency IS 'Moneda de economical_estimated_value (Currency).';


--
-- Name: COLUMN "Market".economical_estimated_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".economical_estimated_unit IS 'Unidad de economical_estimated_value.';


--
-- Name: COLUMN "Market".structure_costs_analysis; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".structure_costs_analysis IS 'Análisis de la estructura de costos.';


--
-- Name: COLUMN "Market".referent_region_businesses; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".referent_region_businesses IS 'Empresas referentes en la región.';


--
-- Name: COLUMN "Market".donors_financing_institutions; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Market".donors_financing_institutions IS 'Donantes e instituciones de financiamiento.';


--
-- Name: AggregatedMarket; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedMarket" AS
 SELECT m.id_transformation,
    m.id_language,
    m.production_estimated_value,
    m.production_estimated_unit,
    m.economical_estimated_value,
    m.economical_estimated_unit,
    m.market_analysis,
    m.structure_costs_analysis,
    m.referent_region_businesses,
    m.donors_financing_institutions,
    json_build_object('name', pec.name, 'unit', pec.unit) AS production_estimated_currency,
    json_build_object('name', eec.name, 'unit', eec.unit) AS economical_estimated_currency
   FROM ((public."Market" m
     LEFT JOIN public."Currency" pec ON (((m.production_estimated_currency = pec.id) AND (m.id_language = pec.id_language))))
     LEFT JOIN public."Currency" eec ON (((m.economical_estimated_currency = eec.id) AND (m.id_language = eec.id_language))));


--
-- Name: VIEW "AggregatedMarket"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedMarket" IS 'Market con las monedas resueltas a nombre y código.';


--
-- Name: COLUMN "AggregatedMarket".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedMarket".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "AggregatedMarket".production_estimated_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".production_estimated_value IS 'Valor estimado de la producción.';


--
-- Name: COLUMN "AggregatedMarket".production_estimated_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".production_estimated_unit IS 'Unidad de production_estimated_value.';


--
-- Name: COLUMN "AggregatedMarket".economical_estimated_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".economical_estimated_value IS 'Valor económico estimado.';


--
-- Name: COLUMN "AggregatedMarket".economical_estimated_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".economical_estimated_unit IS 'Unidad de economical_estimated_value.';


--
-- Name: COLUMN "AggregatedMarket".market_analysis; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".market_analysis IS 'Análisis de mercado.';


--
-- Name: COLUMN "AggregatedMarket".structure_costs_analysis; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".structure_costs_analysis IS 'Análisis de la estructura de costos.';


--
-- Name: COLUMN "AggregatedMarket".referent_region_businesses; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".referent_region_businesses IS 'Empresas referentes en la región.';


--
-- Name: COLUMN "AggregatedMarket".donors_financing_institutions; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".donors_financing_institutions IS 'Donantes e instituciones de financiamiento.';


--
-- Name: COLUMN "AggregatedMarket".production_estimated_currency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".production_estimated_currency IS 'Moneda de production_estimated_value (Currency).';


--
-- Name: COLUMN "AggregatedMarket".economical_estimated_currency; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedMarket".economical_estimated_currency IS 'Moneda de economical_estimated_value (Currency).';


--
-- Name: Transformation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Transformation" (
    id_transformation integer NOT NULL,
    id_metadata integer NOT NULL,
    status character varying(20) NOT NULL,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: TABLE "Transformation"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Transformation" IS 'Oportunidad de transformación publicada. Una fila por oportunidad; su contenido, en una fila por idioma en las seis tablas de sección.';


--
-- Name: COLUMN "Transformation".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Transformation".id_transformation IS 'Identificador de la oportunidad; es el mismo de su contribución en UserTransformationOBJ.';


--
-- Name: COLUMN "Transformation".id_metadata; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Transformation".id_metadata IS 'Imagen de la oportunidad (TransformationMetadata).';


--
-- Name: COLUMN "Transformation".status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Transformation".status IS 'Estado de publicación. En el respaldo, siempre PUBLISHED.';


--
-- Name: COLUMN "Transformation".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Transformation".created_at IS 'Fecha de alta de la contribución de la que procede (se conserva al publicarse). La de publicación es la de su última ronda de curación (TransformationOBJCuration).';


--
-- Name: TransformationLanguage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."TransformationLanguage" (
    id_transformation integer NOT NULL,
    id_language integer NOT NULL,
    original boolean NOT NULL
);


--
-- Name: TABLE "TransformationLanguage"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."TransformationLanguage" IS 'Idiomas en que existe cada oportunidad y cuál es el original; los demás son traducción automática del portal, sin revisión humana.';


--
-- Name: COLUMN "TransformationLanguage".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationLanguage".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "TransformationLanguage".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationLanguage".id_language IS 'Idioma (Language).';


--
-- Name: COLUMN "TransformationLanguage".original; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationLanguage".original IS 'true en el idioma en que se redactó la contribución.';


--
-- Name: PartialPublishedTransformation; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."PartialPublishedTransformation" AS
 SELECT t.id_transformation,
    l.id_language,
    b.producing_species_name,
    b.brief_biomass_description,
    b.common_names,
    b.organic_material_name,
    m.picture,
    t.created_at
   FROM (((public."Transformation" t
     LEFT JOIN public."TransformationLanguage" l ON ((t.id_transformation = l.id_transformation)))
     LEFT JOIN public."BasicInformation" b ON (((t.id_transformation = b.id_transformation) AND (b.id_transformation = l.id_transformation) AND (b.id_language = l.id_language))))
     LEFT JOIN public."TransformationMetadata" m ON ((t.id_metadata = m.id)));


--
-- Name: VIEW "PartialPublishedTransformation"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."PartialPublishedTransformation" IS 'Resumen de cada oportunidad publicada por idioma (especie, material, imagen) para los listados.';


--
-- Name: COLUMN "PartialPublishedTransformation".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".id_transformation IS 'Identificador de la oportunidad; es el mismo de su contribución en UserTransformationOBJ.';


--
-- Name: COLUMN "PartialPublishedTransformation".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".id_language IS 'Idioma (Language).';


--
-- Name: COLUMN "PartialPublishedTransformation".producing_species_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".producing_species_name IS 'Nombre científico de la especie productora.';


--
-- Name: COLUMN "PartialPublishedTransformation".brief_biomass_description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".brief_biomass_description IS 'Descripción breve de la biomasa.';


--
-- Name: COLUMN "PartialPublishedTransformation".common_names; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".common_names IS 'Nombres comunes.';


--
-- Name: COLUMN "PartialPublishedTransformation".organic_material_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".organic_material_name IS 'Material orgánico que se transforma (hoja, semilla, cáscara…).';


--
-- Name: COLUMN "PartialPublishedTransformation".picture; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".picture IS 'URL de la imagen, servida por el portal (dominio transformar.bio, vence el 13-dic-2026). Copia en raw/portal-export/<fecha>/img/.';


--
-- Name: COLUMN "PartialPublishedTransformation".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PartialPublishedTransformation".created_at IS 'Fecha de alta de la contribución de la que procede (se conserva al publicarse). La de publicación es la de su última ronda de curación (TransformationOBJCuration).';


--
-- Name: UserTransformation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."UserTransformation" (
    id_user character varying(256) NOT NULL,
    id_transformation integer NOT NULL,
    log text
);


--
-- Name: TABLE "UserTransformation"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."UserTransformation" IS 'Autoría de cada oportunidad publicada.';


--
-- Name: COLUMN "UserTransformation".id_user; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformation".id_user IS 'Autor (User.email, seudónimo).';


--
-- Name: COLUMN "UserTransformation".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformation".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "UserTransformation".log; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformation".log IS 'Bitácora interna; sin datos.';


--
-- Name: AggregatedPartialPublishedTransformation; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedPartialPublishedTransformation" AS
 SELECT t.id_transformation,
    t.id_language,
    t.created_at,
    json_build_object('transformation', t.*, 'author', u.*) AS result
   FROM ((public."PartialPublishedTransformation" t
     LEFT JOIN public."UserTransformation" ut ON ((t.id_transformation = ut.id_transformation)))
     LEFT JOIN public."PartialUser" u ON (((u.email)::text = (ut.id_user)::text)));


--
-- Name: VIEW "AggregatedPartialPublishedTransformation"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedPartialPublishedTransformation" IS 'PartialPublishedTransformation con su autor (PartialUser), para la API.';


--
-- Name: COLUMN "AggregatedPartialPublishedTransformation".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedPartialPublishedTransformation".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedPartialPublishedTransformation".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedPartialPublishedTransformation".id_language IS 'Idioma (Language).';


--
-- Name: COLUMN "AggregatedPartialPublishedTransformation".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedPartialPublishedTransformation".created_at IS 'Fecha de alta de la contribución de la que procede (se conserva al publicarse). La de publicación es la de su última ronda de curación (TransformationOBJCuration).';


--
-- Name: COLUMN "AggregatedPartialPublishedTransformation".result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedPartialPublishedTransformation".result IS 'JSON que entrega la vista: PartialPublishedTransformation con su autor (PartialUser), para la API.';


--
-- Name: Regulations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Regulations" (
    id integer NOT NULL,
    id_transformation integer NOT NULL,
    id_language integer NOT NULL,
    indigenous_people_logistics character varying(1600),
    permissions_access_resource character varying(1600),
    regulations character varying(1600),
    certifications character varying(1600),
    quality_risks_standards character varying(1600),
    waste_management character varying(1600)
);


--
-- Name: TABLE "Regulations"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Regulations" IS 'Sección 6 — regulación, permisos, certificaciones, calidad y residuos.';


--
-- Name: COLUMN "Regulations".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".id IS 'Identificador de la fila (una por oportunidad e idioma).';


--
-- Name: COLUMN "Regulations".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "Regulations".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "Regulations".indigenous_people_logistics; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".indigenous_people_logistics IS 'Consideraciones sobre pueblos indígenas.';


--
-- Name: COLUMN "Regulations".permissions_access_resource; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".permissions_access_resource IS 'Permisos de acceso al recurso.';


--
-- Name: COLUMN "Regulations".regulations; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".regulations IS 'Normativa aplicable.';


--
-- Name: COLUMN "Regulations".certifications; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".certifications IS 'Certificaciones.';


--
-- Name: COLUMN "Regulations".quality_risks_standards; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".quality_risks_standards IS 'Riesgos y estándares de calidad.';


--
-- Name: COLUMN "Regulations".waste_management; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Regulations".waste_management IS 'Gestión de residuos.';


--
-- Name: AggregatedRegulations; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedRegulations" AS
 SELECT r.id_transformation,
    r.id_language,
    r.indigenous_people_logistics,
    r.permissions_access_resource,
    r.regulations,
    r.certifications,
    r.quality_risks_standards,
    r.waste_management
   FROM public."Regulations" r;


--
-- Name: VIEW "AggregatedRegulations"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedRegulations" IS 'Regulations sin su identificador de fila.';


--
-- Name: COLUMN "AggregatedRegulations".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedRegulations".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "AggregatedRegulations".indigenous_people_logistics; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".indigenous_people_logistics IS 'Consideraciones sobre pueblos indígenas.';


--
-- Name: COLUMN "AggregatedRegulations".permissions_access_resource; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".permissions_access_resource IS 'Permisos de acceso al recurso.';


--
-- Name: COLUMN "AggregatedRegulations".regulations; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".regulations IS 'Normativa aplicable.';


--
-- Name: COLUMN "AggregatedRegulations".certifications; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".certifications IS 'Certificaciones.';


--
-- Name: COLUMN "AggregatedRegulations".quality_risks_standards; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".quality_risks_standards IS 'Riesgos y estándares de calidad.';


--
-- Name: COLUMN "AggregatedRegulations".waste_management; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedRegulations".waste_management IS 'Gestión de residuos.';


--
-- Name: Climate; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Climate" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    name character varying(256) NOT NULL
);


--
-- Name: TABLE "Climate"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Climate" IS 'Catálogo de biomas, traducido.';


--
-- Name: COLUMN "Climate".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Climate".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "Climate".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Climate".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "Climate".name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Climate".name IS 'Bioma en el idioma de la fila.';


--
-- Name: Scalability; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Scalability" (
    id integer NOT NULL,
    id_transformation integer NOT NULL,
    id_language integer NOT NULL,
    id_climate integer NOT NULL,
    technical_scalability character varying(3) NOT NULL,
    technical_scalability_challenges text NOT NULL,
    required_equipment character varying(400)[],
    required_supplies character varying(400)[],
    required_skills character varying(400)[],
    min_value numeric,
    min_unit character varying(128),
    max_value numeric,
    max_unit character varying(128),
    logistical_scalability character varying(3) NOT NULL,
    logistical_scalability_challenges text NOT NULL,
    economical_scalability character varying(3) NOT NULL,
    economical_scalability_challenges text NOT NULL,
    geographical_location jsonb,
    annual_availability integer
);


--
-- Name: TABLE "Scalability"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Scalability" IS 'Sección 3 — escalabilidad técnica, logística y económica, insumos y disponibilidad.';


--
-- Name: COLUMN "Scalability".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".id IS 'Identificador de la fila (una por oportunidad e idioma).';


--
-- Name: COLUMN "Scalability".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "Scalability".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "Scalability".id_climate; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".id_climate IS 'Bioma de la biomasa (Climate).';


--
-- Name: COLUMN "Scalability".technical_scalability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".technical_scalability IS 'Escalable técnicamente: yes · no · idk.';


--
-- Name: COLUMN "Scalability".technical_scalability_challenges; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".technical_scalability_challenges IS 'Retos técnicos para escalar.';


--
-- Name: COLUMN "Scalability".required_equipment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".required_equipment IS 'Equipos necesarios.';


--
-- Name: COLUMN "Scalability".required_supplies; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".required_supplies IS 'Insumos necesarios.';


--
-- Name: COLUMN "Scalability".required_skills; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".required_skills IS 'Capacidades necesarias.';


--
-- Name: COLUMN "Scalability".min_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".min_value IS 'Volumen mínimo de biomasa disponible.';


--
-- Name: COLUMN "Scalability".min_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".min_unit IS 'Unidad de min_value.';


--
-- Name: COLUMN "Scalability".max_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".max_value IS 'Volumen máximo de biomasa disponible.';


--
-- Name: COLUMN "Scalability".max_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".max_unit IS 'Unidad de max_value.';


--
-- Name: COLUMN "Scalability".logistical_scalability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".logistical_scalability IS 'Escalable logísticamente: yes · no · idk.';


--
-- Name: COLUMN "Scalability".logistical_scalability_challenges; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".logistical_scalability_challenges IS 'Retos logísticos.';


--
-- Name: COLUMN "Scalability".economical_scalability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".economical_scalability IS 'Escalable económicamente: yes · no · idk.';


--
-- Name: COLUMN "Scalability".economical_scalability_challenges; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".economical_scalability_challenges IS 'Retos económicos.';


--
-- Name: COLUMN "Scalability".geographical_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".geographical_location IS 'Ubicación geográfica (JSON). Campo deshabilitado en el formulario; sin datos.';


--
-- Name: COLUMN "Scalability".annual_availability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Scalability".annual_availability IS 'Meses del año en que hay biomasa, como campo de 12 bits con enero en el bit más significativo (4095 = todo el año; 1920 = febrero a mayo). Ver utils/bitfield.js del frontend.';


--
-- Name: AggregatedScalability; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedScalability" AS
 SELECT s.id_transformation,
    s.id_language,
    s.required_equipment,
    s.required_supplies,
    s.required_skills,
    s.min_value,
    s.min_unit,
    s.max_value,
    s.max_unit,
    s.logistical_scalability,
    s.logistical_scalability_challenges,
    s.economical_scalability,
    s.economical_scalability_challenges,
    s.technical_scalability,
    s.technical_scalability_challenges,
    s.geographical_location,
    s.annual_availability,
    c.name AS climate
   FROM (public."Scalability" s
     LEFT JOIN public."Climate" c ON (((s.id_climate = c.id) AND (s.id_language = c.id_language))));


--
-- Name: VIEW "AggregatedScalability"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedScalability" IS 'Scalability con el bioma resuelto a texto.';


--
-- Name: COLUMN "AggregatedScalability".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedScalability".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "AggregatedScalability".required_equipment; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".required_equipment IS 'Equipos necesarios.';


--
-- Name: COLUMN "AggregatedScalability".required_supplies; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".required_supplies IS 'Insumos necesarios.';


--
-- Name: COLUMN "AggregatedScalability".required_skills; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".required_skills IS 'Capacidades necesarias.';


--
-- Name: COLUMN "AggregatedScalability".min_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".min_value IS 'Volumen mínimo de biomasa disponible.';


--
-- Name: COLUMN "AggregatedScalability".min_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".min_unit IS 'Unidad de min_value.';


--
-- Name: COLUMN "AggregatedScalability".max_value; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".max_value IS 'Volumen máximo de biomasa disponible.';


--
-- Name: COLUMN "AggregatedScalability".max_unit; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".max_unit IS 'Unidad de max_value.';


--
-- Name: COLUMN "AggregatedScalability".logistical_scalability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".logistical_scalability IS 'Escalable logísticamente: yes · no · idk.';


--
-- Name: COLUMN "AggregatedScalability".logistical_scalability_challenges; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".logistical_scalability_challenges IS 'Retos logísticos.';


--
-- Name: COLUMN "AggregatedScalability".economical_scalability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".economical_scalability IS 'Escalable económicamente: yes · no · idk.';


--
-- Name: COLUMN "AggregatedScalability".economical_scalability_challenges; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".economical_scalability_challenges IS 'Retos económicos.';


--
-- Name: COLUMN "AggregatedScalability".technical_scalability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".technical_scalability IS 'Escalable técnicamente: yes · no · idk.';


--
-- Name: COLUMN "AggregatedScalability".technical_scalability_challenges; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".technical_scalability_challenges IS 'Retos técnicos para escalar.';


--
-- Name: COLUMN "AggregatedScalability".geographical_location; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".geographical_location IS 'Ubicación geográfica (JSON). Campo deshabilitado en el formulario; sin datos.';


--
-- Name: COLUMN "AggregatedScalability".annual_availability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".annual_availability IS 'Meses del año en que hay biomasa, como campo de 12 bits con enero en el bit más significativo (4095 = todo el año; 1920 = febrero a mayo). Ver utils/bitfield.js del frontend.';


--
-- Name: COLUMN "AggregatedScalability".climate; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedScalability".climate IS 'Bioma o clima, como texto en el idioma de la fila (Climate).';


--
-- Name: Sustainability; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Sustainability" (
    id integer NOT NULL,
    id_transformation integer NOT NULL,
    id_language integer NOT NULL,
    contributes_species_preservation character varying(1600) NOT NULL,
    contributes_circular_economy character varying(1600) NOT NULL,
    closes_productive_cycle_gap boolean NOT NULL,
    replaces_materials_fossil_origin boolean NOT NULL,
    reduces_greenhouse_effect_gasses boolean NOT NULL
);


--
-- Name: TABLE "Sustainability"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Sustainability" IS 'Sección 4 — sostenibilidad y contribución a la economía circular.';


--
-- Name: COLUMN "Sustainability".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".id IS 'Identificador de la fila (una por oportunidad e idioma).';


--
-- Name: COLUMN "Sustainability".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "Sustainability".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "Sustainability".contributes_species_preservation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".contributes_species_preservation IS 'Cómo contribuye a la preservación de la especie.';


--
-- Name: COLUMN "Sustainability".contributes_circular_economy; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".contributes_circular_economy IS 'Cómo contribuye a la economía circular.';


--
-- Name: COLUMN "Sustainability".closes_productive_cycle_gap; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".closes_productive_cycle_gap IS 'Cierra una brecha del ciclo productivo.';


--
-- Name: COLUMN "Sustainability".replaces_materials_fossil_origin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".replaces_materials_fossil_origin IS 'Sustituye materiales de origen fósil.';


--
-- Name: COLUMN "Sustainability".reduces_greenhouse_effect_gasses; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Sustainability".reduces_greenhouse_effect_gasses IS 'Reduce gases de efecto invernadero.';


--
-- Name: SustainabilityDevelopmentGoal; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."SustainabilityDevelopmentGoal" (
    id integer NOT NULL,
    id_sustainability integer NOT NULL,
    id_sustainable_development_goal integer NOT NULL,
    id_language integer NOT NULL
);


--
-- Name: TABLE "SustainabilityDevelopmentGoal"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."SustainabilityDevelopmentGoal" IS 'ODS a los que contribuye cada sección de sostenibilidad (relación muchos a muchos).';


--
-- Name: COLUMN "SustainabilityDevelopmentGoal".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SustainabilityDevelopmentGoal".id IS 'Identificador de la relación.';


--
-- Name: COLUMN "SustainabilityDevelopmentGoal".id_sustainability; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SustainabilityDevelopmentGoal".id_sustainability IS 'Sección de sostenibilidad (Sustainability).';


--
-- Name: COLUMN "SustainabilityDevelopmentGoal".id_sustainable_development_goal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SustainabilityDevelopmentGoal".id_sustainable_development_goal IS 'Objetivo (SustainableDevelopmentGoal).';


--
-- Name: COLUMN "SustainabilityDevelopmentGoal".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SustainabilityDevelopmentGoal".id_language IS 'Idioma de la fila; con id_sustainable_development_goal forma la clave del ODS.';


--
-- Name: SustainableDevelopmentGoal; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."SustainableDevelopmentGoal" (
    id integer NOT NULL,
    id_language integer NOT NULL,
    goal character varying(256) NOT NULL
);


--
-- Name: TABLE "SustainableDevelopmentGoal"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."SustainableDevelopmentGoal" IS 'Los 17 Objetivos de Desarrollo Sostenible, traducidos.';


--
-- Name: COLUMN "SustainableDevelopmentGoal".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SustainableDevelopmentGoal".id IS 'Identificador del término; se repite en cada idioma.';


--
-- Name: COLUMN "SustainableDevelopmentGoal".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SustainableDevelopmentGoal".id_language IS 'Idioma del término (Language).';


--
-- Name: COLUMN "SustainableDevelopmentGoal".goal; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."SustainableDevelopmentGoal".goal IS 'Enunciado del objetivo en el idioma de la fila.';


--
-- Name: AggregatedSustainability; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedSustainability" AS
 SELECT s.id_transformation,
    s.id_language,
    s.contributes_species_preservation,
    s.contributes_circular_economy,
    s.closes_productive_cycle_gap,
    s.replaces_materials_fossil_origin,
    s.reduces_greenhouse_effect_gasses,
    json_agg(g.goal) AS sustainable_development_goals
   FROM ((public."Sustainability" s
     LEFT JOIN public."SustainabilityDevelopmentGoal" j ON (((s.id = j.id_sustainability) AND (s.id_language = j.id_language))))
     LEFT JOIN public."SustainableDevelopmentGoal" g ON (((j.id_sustainable_development_goal = g.id) AND (s.id_language = g.id_language))))
  GROUP BY s.id_transformation, s.id_language, s.contributes_species_preservation, s.contributes_circular_economy, s.closes_productive_cycle_gap, s.replaces_materials_fossil_origin, s.reduces_greenhouse_effect_gasses;


--
-- Name: VIEW "AggregatedSustainability"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedSustainability" IS 'Sustainability con la lista de sus ODS.';


--
-- Name: COLUMN "AggregatedSustainability".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedSustainability".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "AggregatedSustainability".contributes_species_preservation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".contributes_species_preservation IS 'Cómo contribuye a la preservación de la especie.';


--
-- Name: COLUMN "AggregatedSustainability".contributes_circular_economy; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".contributes_circular_economy IS 'Cómo contribuye a la economía circular.';


--
-- Name: COLUMN "AggregatedSustainability".closes_productive_cycle_gap; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".closes_productive_cycle_gap IS 'Cierra una brecha del ciclo productivo.';


--
-- Name: COLUMN "AggregatedSustainability".replaces_materials_fossil_origin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".replaces_materials_fossil_origin IS 'Sustituye materiales de origen fósil.';


--
-- Name: COLUMN "AggregatedSustainability".reduces_greenhouse_effect_gasses; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".reduces_greenhouse_effect_gasses IS 'Reduce gases de efecto invernadero.';


--
-- Name: COLUMN "AggregatedSustainability".sustainable_development_goals; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedSustainability".sustainable_development_goals IS 'Lista JSON de los ODS de la oportunidad, en el idioma de la fila.';


--
-- Name: DocumentaryEvidence; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."DocumentaryEvidence" (
    id integer NOT NULL,
    id_transformation_process integer NOT NULL,
    evidence_url character varying(512) NOT NULL,
    url_description character varying(1600) NOT NULL,
    publishing_year integer NOT NULL
);


--
-- Name: TABLE "DocumentaryEvidence"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."DocumentaryEvidence" IS 'Evidencias bibliográficas de un proceso de transformación (comunes a sus tres idiomas).';


--
-- Name: COLUMN "DocumentaryEvidence".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."DocumentaryEvidence".id IS 'Identificador de la evidencia.';


--
-- Name: COLUMN "DocumentaryEvidence".id_transformation_process; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."DocumentaryEvidence".id_transformation_process IS 'Proceso al que respalda (TransformationProcess).';


--
-- Name: COLUMN "DocumentaryEvidence".evidence_url; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."DocumentaryEvidence".evidence_url IS 'Enlace a la publicación. En el respaldo público se quitaron los tokens de sesión (casa_token).';


--
-- Name: COLUMN "DocumentaryEvidence".url_description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."DocumentaryEvidence".url_description IS 'Referencia o descripción de la evidencia.';


--
-- Name: COLUMN "DocumentaryEvidence".publishing_year; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."DocumentaryEvidence".publishing_year IS 'Año de publicación.';


--
-- Name: TransformationProcess; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."TransformationProcess" (
    id integer NOT NULL,
    id_transformation integer NOT NULL,
    id_language integer NOT NULL,
    brief_description character varying(550) NOT NULL,
    developed_technologies character varying(400)[] NOT NULL,
    products_or_services character varying(400)[] NOT NULL,
    industrial_applications character varying(400)[] NOT NULL,
    associated_pollutants character varying(400)[] NOT NULL,
    patents_associated character varying(3) NOT NULL,
    licenses_emitted character varying(3) NOT NULL,
    free_access character varying(3) NOT NULL
);


--
-- Name: TABLE "TransformationProcess"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."TransformationProcess" IS 'Sección 2 — el proceso de transformación: tecnologías, productos, aplicaciones y propiedad intelectual.';


--
-- Name: COLUMN "TransformationProcess".id; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".id IS 'Identificador de la fila (una por oportunidad e idioma).';


--
-- Name: COLUMN "TransformationProcess".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "TransformationProcess".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "TransformationProcess".brief_description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".brief_description IS 'Descripción breve del proceso.';


--
-- Name: COLUMN "TransformationProcess".developed_technologies; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".developed_technologies IS 'Tecnologías desarrolladas o empleadas.';


--
-- Name: COLUMN "TransformationProcess".products_or_services; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".products_or_services IS 'Productos o servicios resultantes.';


--
-- Name: COLUMN "TransformationProcess".industrial_applications; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".industrial_applications IS 'Aplicaciones industriales.';


--
-- Name: COLUMN "TransformationProcess".associated_pollutants; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".associated_pollutants IS 'Contaminantes asociados al proceso.';


--
-- Name: COLUMN "TransformationProcess".patents_associated; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".patents_associated IS 'Hay patentes asociadas: yes · no · idk (no se sabe).';


--
-- Name: COLUMN "TransformationProcess".licenses_emitted; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".licenses_emitted IS 'Se han emitido licencias: yes · no · idk.';


--
-- Name: COLUMN "TransformationProcess".free_access; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."TransformationProcess".free_access IS 'La tecnología es de libre acceso: yes · no · idk.';


--
-- Name: AggregatedTransformationProcess; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedTransformationProcess" AS
 SELECT p.id_transformation,
    p.id_language,
    p.developed_technologies,
    p.products_or_services,
    p.industrial_applications,
    p.associated_pollutants,
    p.patents_associated,
    p.licenses_emitted,
    p.free_access,
    p.brief_description,
    json_agg(json_build_object('evidence_url', e.evidence_url, 'url_description', e.url_description, 'publishing_year', e.publishing_year)) AS evidences
   FROM (public."TransformationProcess" p
     LEFT JOIN public."DocumentaryEvidence" e ON ((p.id = e.id_transformation_process)))
  GROUP BY p.id_transformation, p.id_language, p.developed_technologies, p.products_or_services, p.industrial_applications, p.associated_pollutants, p.patents_associated, p.licenses_emitted, p.free_access, p.brief_description;


--
-- Name: VIEW "AggregatedTransformationProcess"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedTransformationProcess" IS 'TransformationProcess con sus evidencias documentales como JSON.';


--
-- Name: COLUMN "AggregatedTransformationProcess".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedTransformationProcess".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".id_language IS 'Idioma de esta versión (Language).';


--
-- Name: COLUMN "AggregatedTransformationProcess".developed_technologies; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".developed_technologies IS 'Tecnologías desarrolladas o empleadas.';


--
-- Name: COLUMN "AggregatedTransformationProcess".products_or_services; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".products_or_services IS 'Productos o servicios resultantes.';


--
-- Name: COLUMN "AggregatedTransformationProcess".industrial_applications; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".industrial_applications IS 'Aplicaciones industriales.';


--
-- Name: COLUMN "AggregatedTransformationProcess".associated_pollutants; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".associated_pollutants IS 'Contaminantes asociados al proceso.';


--
-- Name: COLUMN "AggregatedTransformationProcess".patents_associated; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".patents_associated IS 'Hay patentes asociadas: yes · no · idk (no se sabe).';


--
-- Name: COLUMN "AggregatedTransformationProcess".licenses_emitted; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".licenses_emitted IS 'Se han emitido licencias: yes · no · idk.';


--
-- Name: COLUMN "AggregatedTransformationProcess".free_access; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".free_access IS 'La tecnología es de libre acceso: yes · no · idk.';


--
-- Name: COLUMN "AggregatedTransformationProcess".brief_description; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".brief_description IS 'Descripción breve del proceso.';


--
-- Name: COLUMN "AggregatedTransformationProcess".evidences; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedTransformationProcess".evidences IS 'Lista JSON de evidencias documentales: evidence_url, url_description, publishing_year.';


--
-- Name: PublishedTransformation; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."PublishedTransformation" AS
 SELECT t.id_transformation,
    l.id_language,
    json_build_object('id_transformation', t.id_transformation, 'id_language', l.id_language, 'status', t.status, 'created_at', t.created_at, 'original_language', l.original, 'basic_information', json_build_object('producing_species_name', p1.producing_species_name, 'common_names', p1.common_names, 'biomass_class', p1.biomass_class, 'organic_material_name', p1.organic_material_name, 'brief_biomass_description', p1.brief_biomass_description, 'current_uses_or_transformations', p1.current_uses_or_transformations, 'current_negative_impact', p1.current_negative_impact, 'source_type', p1.source_type, 'source_class', p1.source_class, 'source_sub_class', p1.source_sub_class, 'trl_eu', p1.trl_eu, 'location', p1.location), 'transformation_process', json_build_object('developed_technologies', p2.developed_technologies, 'products_or_services', p2.products_or_services, 'industrial_applications', p2.industrial_applications, 'associated_pollutants', p2.associated_pollutants, 'patents_associated', p2.patents_associated, 'licenses_emitted', p2.licenses_emitted, 'free_access', p2.free_access, 'brief_description', p2.brief_description, 'evidences', p2.evidences), 'scalability', json_build_object('required_equipment', p3.required_equipment, 'required_supplies', p3.required_supplies, 'required_skills', p3.required_skills, 'min_value', p3.min_value, 'min_unit', p3.min_unit, 'max_value', p3.max_value, 'max_unit', p3.max_unit, 'logistical_scalability', p3.logistical_scalability, 'logistical_scalability_challenges', p3.logistical_scalability_challenges, 'economical_scalability', p3.economical_scalability, 'economical_scalability_challenges', p3.economical_scalability_challenges, 'technical_scalability', p3.technical_scalability, 'technical_scalability_challenges', p3.technical_scalability_challenges, 'geographical_location', p3.geographical_location, 'annual_availability', p3.annual_availability, 'climate', p3.climate), 'sustainability', json_build_object('contributes_species_preservation', p4.contributes_species_preservation, 'contributes_circular_economy', p4.contributes_circular_economy, 'closes_productive_cycle_gap', p4.closes_productive_cycle_gap, 'replaces_materials_fossil_origin', p4.replaces_materials_fossil_origin, 'reduces_greenhouse_effect_gasses', p4.reduces_greenhouse_effect_gasses, 'sustainable_development_goals', p4.sustainable_development_goals), 'market', json_build_object('production_estimated_value', p5.production_estimated_value, 'production_estimated_unit', p5.production_estimated_unit, 'production_estimated_currency', p5.production_estimated_currency, 'economical_estimated_value', p5.economical_estimated_value, 'economical_estimated_unit', p5.economical_estimated_unit, 'economical_estimated_currency', p5.economical_estimated_currency, 'market_analysis', p5.market_analysis, 'structure_costs_analysis', p5.structure_costs_analysis, 'referent_region_businesses', p5.referent_region_businesses, 'donors_financing_institutions', p5.donors_financing_institutions), 'regulations', json_build_object('indigenous_people_logistics', p6.indigenous_people_logistics, 'permissions_access_resource', p6.permissions_access_resource, 'regulations', p6.regulations, 'certifications', p6.certifications, 'quality_risks_standards', p6.quality_risks_standards, 'waste_management', p6.waste_management), 'metadata', json_build_object('picture', m.picture)) AS result
   FROM ((((((((public."Transformation" t
     LEFT JOIN public."TransformationLanguage" l ON ((t.id_transformation = l.id_transformation)))
     LEFT JOIN public."AggregatedBasicInformation" p1 ON (((t.id_transformation = p1.id_transformation) AND (p1.id_transformation = l.id_transformation) AND (p1.id_language = l.id_language))))
     LEFT JOIN public."AggregatedTransformationProcess" p2 ON (((t.id_transformation = p2.id_transformation) AND (p2.id_transformation = l.id_transformation) AND (p2.id_language = l.id_language))))
     LEFT JOIN public."AggregatedScalability" p3 ON (((t.id_transformation = p3.id_transformation) AND (p3.id_transformation = l.id_transformation) AND (p3.id_language = l.id_language))))
     LEFT JOIN public."AggregatedSustainability" p4 ON (((t.id_transformation = p4.id_transformation) AND (p4.id_transformation = l.id_transformation) AND (p4.id_language = l.id_language))))
     LEFT JOIN public."AggregatedMarket" p5 ON (((t.id_transformation = p5.id_transformation) AND (p5.id_transformation = l.id_transformation) AND (p5.id_language = l.id_language))))
     LEFT JOIN public."AggregatedRegulations" p6 ON (((t.id_transformation = p6.id_transformation) AND (p6.id_transformation = l.id_transformation) AND (p6.id_language = l.id_language))))
     LEFT JOIN public."TransformationMetadata" m ON ((t.id_metadata = m.id)));


--
-- Name: VIEW "PublishedTransformation"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."PublishedTransformation" IS 'Oportunidad publicada completa por idioma, como JSON con sus seis secciones: la fuente de raw/portal-export/.';


--
-- Name: COLUMN "PublishedTransformation".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublishedTransformation".id_transformation IS 'Identificador de la oportunidad; es el mismo de su contribución en UserTransformationOBJ.';


--
-- Name: COLUMN "PublishedTransformation".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublishedTransformation".id_language IS 'Idioma (Language).';


--
-- Name: COLUMN "PublishedTransformation".result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublishedTransformation".result IS 'JSON que entrega la vista: Oportunidad publicada completa por idioma, como JSON con sus seis secciones: la fuente de raw/portal-export/.';


--
-- Name: AggregatedPublishedTransformationModel; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedPublishedTransformationModel" AS
 SELECT t.id_transformation,
    t.id_language,
    json_build_object('transformation', t.result, 'author', u.*) AS result
   FROM ((public."PublishedTransformation" t
     LEFT JOIN public."UserTransformation" ut ON ((t.id_transformation = ut.id_transformation)))
     LEFT JOIN public."PartialUser" u ON (((u.email)::text = (ut.id_user)::text)));


--
-- Name: VIEW "AggregatedPublishedTransformationModel"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedPublishedTransformationModel" IS 'PublishedTransformation con su autor (PartialUser), para la API.';


--
-- Name: COLUMN "AggregatedPublishedTransformationModel".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedPublishedTransformationModel".id_transformation IS 'Oportunidad (Transformation).';


--
-- Name: COLUMN "AggregatedPublishedTransformationModel".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedPublishedTransformationModel".id_language IS 'Idioma (Language).';


--
-- Name: COLUMN "AggregatedPublishedTransformationModel".result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedPublishedTransformationModel".result IS 'JSON que entrega la vista: PublishedTransformation con su autor (PartialUser), para la API.';


--
-- Name: AggregatedUserTransformationOBJ; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."AggregatedUserTransformationOBJ" AS
 SELECT t.id_transformation,
    t.id_user,
    t.status,
    t.created_at,
    json_build_object('id_transformation', t.id_transformation, 'created_at', t.created_at, 'transformation_obj', t.transformation_obj, 'log_description', t.log_description, 'status', t.status, 'author', u.*, 'metadata', json_build_object('picture', m.picture)) AS result
   FROM ((public."UserTransformationOBJ" t
     LEFT JOIN public."TransformationMetadata" m ON ((t.id_metadata = m.id)))
     LEFT JOIN public."PartialUser" u ON (((t.id_user)::text = (u.email)::text)));


--
-- Name: VIEW "AggregatedUserTransformationOBJ"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."AggregatedUserTransformationOBJ" IS 'Contribuciones con su autor e imagen, como JSON para la API.';


--
-- Name: COLUMN "AggregatedUserTransformationOBJ".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedUserTransformationOBJ".id_transformation IS 'Identificador de la contribución; al publicarse, es el de Transformation.';


--
-- Name: COLUMN "AggregatedUserTransformationOBJ".id_user; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedUserTransformationOBJ".id_user IS 'Quien contribuyó (User.email, seudónimo).';


--
-- Name: COLUMN "AggregatedUserTransformationOBJ".status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedUserTransformationOBJ".status IS 'Estado editorial.';


--
-- Name: COLUMN "AggregatedUserTransformationOBJ".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedUserTransformationOBJ".created_at IS 'Alta de la contribución.';


--
-- Name: COLUMN "AggregatedUserTransformationOBJ".result; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."AggregatedUserTransformationOBJ".result IS 'JSON que entrega la vista: Contribuciones con su autor e imagen, como JSON para la API.';


--
-- Name: BasicInformation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."BasicInformation_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: BasicInformation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."BasicInformation_id_seq" OWNED BY public."BasicInformation".id;


--
-- Name: Climate_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Climate_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Climate_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Climate_id_seq" OWNED BY public."Climate".id;


--
-- Name: CrowdSourcingLike; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."CrowdSourcingLike" (
    type integer NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: TABLE "CrowdSourcingLike"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."CrowdSourcingLike" IS 'Tipos de valoración comunitaria: bookmark y viabilidad técnica, económica, ambiental y social.';


--
-- Name: COLUMN "CrowdSourcingLike".type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."CrowdSourcingLike".type IS 'Identificador del tipo de valoración.';


--
-- Name: COLUMN "CrowdSourcingLike".name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."CrowdSourcingLike".name IS 'Clave del tipo: bookmark, technically_viable, economically_viable, environmentally_viable, socially_viable.';


--
-- Name: CuratorApplication_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."CuratorApplication_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: CuratorApplication_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."CuratorApplication_id_seq" OWNED BY public."CuratorApplication".id;


--
-- Name: Currency_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Currency_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Currency_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Currency_id_seq" OWNED BY public."Currency".id;


--
-- Name: DocumentaryEvidence_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."DocumentaryEvidence_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: DocumentaryEvidence_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."DocumentaryEvidence_id_seq" OWNED BY public."DocumentaryEvidence".id;


--
-- Name: Language; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Language" (
    id_language integer NOT NULL,
    name character varying(40) NOT NULL,
    short_name character varying(2) NOT NULL,
    "default" boolean DEFAULT false NOT NULL
);


--
-- Name: TABLE "Language"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."Language" IS 'Idiomas del portal: 1 inglés (por defecto), 2 español, 3 portugués.';


--
-- Name: COLUMN "Language".id_language; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Language".id_language IS 'Identificador del idioma.';


--
-- Name: COLUMN "Language".name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Language".name IS 'Nombre del idioma en su propia lengua.';


--
-- Name: COLUMN "Language".short_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Language".short_name IS 'Código ISO 639-1.';


--
-- Name: COLUMN "Language"."default"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."Language"."default" IS 'Idioma por defecto del portal.';


--
-- Name: Language_id_language_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Language_id_language_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Language_id_language_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Language_id_language_seq" OWNED BY public."Language".id_language;


--
-- Name: Location_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Location_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Location_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Location_id_seq" OWNED BY public."Location".id;


--
-- Name: Market_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Market_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Market_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Market_id_seq" OWNED BY public."Market".id;


--
-- Name: PublicUser; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public."PublicUser" AS
 SELECT "User".username,
    "User".given_name,
    "User".family_name,
    "User".picture,
    "User".bio,
    "User".role,
    "User".created_at,
    "User".institution_name,
    "User".institution_position,
    "User".professional_affiliation,
    "User".location_country,
    "User".location_province,
    "User".location_city,
    "User".email,
    "User".phone,
    "User".socials_website,
    "User".socials_facebook,
    "User".socials_instagram,
    "User".socials_twitter,
    "User".socials_linkedin
   FROM public."User";


--
-- Name: VIEW "PublicUser"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON VIEW public."PublicUser" IS 'Perfil de usuario para la API.';


--
-- Name: COLUMN "PublicUser".username; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".username IS 'Nombre de usuario. Seudónimo userNNN.';


--
-- Name: COLUMN "PublicUser".given_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".given_name IS 'Nombre. Sustituido por «User» (salvo la cuenta transformarai).';


--
-- Name: COLUMN "PublicUser".family_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".family_name IS 'Apellido. Sustituido por el número del seudónimo.';


--
-- Name: COLUMN "PublicUser".picture; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".picture IS 'Foto de perfil. Vaciada (los gravatar derivan del correo).';


--
-- Name: COLUMN "PublicUser".bio; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".bio IS 'Biografía. Eliminada.';


--
-- Name: COLUMN "PublicUser".role; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".role IS 'Rol: CONTRIBUTOR (contribuye), EXPERT (cura), ADMINISTRATOR.';


--
-- Name: COLUMN "PublicUser".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".created_at IS 'Alta en el portal, truncada al mes.';


--
-- Name: COLUMN "PublicUser".institution_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".institution_name IS 'Institución. Vaciada.';


--
-- Name: COLUMN "PublicUser".institution_position; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".institution_position IS 'Cargo. Vaciado.';


--
-- Name: COLUMN "PublicUser".professional_affiliation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".professional_affiliation IS 'Afiliación profesional (texto libre). Vaciada.';


--
-- Name: COLUMN "PublicUser".location_country; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".location_country IS 'País declarado (texto libre). Vacío en el respaldo público: combinado con el rol y la fecha de alta identificaba a muchas personas.';


--
-- Name: COLUMN "PublicUser".location_province; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".location_province IS 'Provincia. Vaciada.';


--
-- Name: COLUMN "PublicUser".location_city; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".location_city IS 'Ciudad. Vaciada.';


--
-- Name: COLUMN "PublicUser".email; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".email IS 'Clave primaria y referencia de todas las tablas de usuario. Seudónimo user-NNN@example.invalid.';


--
-- Name: COLUMN "PublicUser".phone; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".phone IS 'Teléfono. Eliminado.';


--
-- Name: COLUMN "PublicUser".socials_website; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".socials_website IS 'Sitio web. Eliminado.';


--
-- Name: COLUMN "PublicUser".socials_facebook; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".socials_facebook IS 'Facebook. Eliminado.';


--
-- Name: COLUMN "PublicUser".socials_instagram; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".socials_instagram IS 'Instagram. Eliminado.';


--
-- Name: COLUMN "PublicUser".socials_twitter; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".socials_twitter IS 'X/Twitter. Eliminado.';


--
-- Name: COLUMN "PublicUser".socials_linkedin; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."PublicUser".socials_linkedin IS 'LinkedIn. Eliminado.';


--
-- Name: Regulations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Regulations_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Regulations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Regulations_id_seq" OWNED BY public."Regulations".id;


--
-- Name: Scalability_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Scalability_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Scalability_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Scalability_id_seq" OWNED BY public."Scalability".id;


--
-- Name: SourceClass_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."SourceClass_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: SourceClass_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."SourceClass_id_seq" OWNED BY public."SourceClass".id;


--
-- Name: SourceSubClass_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."SourceSubClass_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: SourceSubClass_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."SourceSubClass_id_seq" OWNED BY public."SourceSubClass".id;


--
-- Name: SourceType_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."SourceType_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: SourceType_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."SourceType_id_seq" OWNED BY public."SourceType".id;


--
-- Name: SustainabilityDevelopmentGoal_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."SustainabilityDevelopmentGoal_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: SustainabilityDevelopmentGoal_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."SustainabilityDevelopmentGoal_id_seq" OWNED BY public."SustainabilityDevelopmentGoal".id;


--
-- Name: Sustainability_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."Sustainability_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: Sustainability_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."Sustainability_id_seq" OWNED BY public."Sustainability".id;


--
-- Name: SustainableDevelopmentGoal_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."SustainableDevelopmentGoal_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: SustainableDevelopmentGoal_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."SustainableDevelopmentGoal_id_seq" OWNED BY public."SustainableDevelopmentGoal".id;


--
-- Name: TechnologyReadinessLevel_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."TechnologyReadinessLevel_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: TechnologyReadinessLevel_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."TechnologyReadinessLevel_id_seq" OWNED BY public."TechnologyReadinessLevel".id;


--
-- Name: TransformationMetadata_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."TransformationMetadata_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: TransformationMetadata_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."TransformationMetadata_id_seq" OWNED BY public."TransformationMetadata".id;


--
-- Name: TransformationOBJCuration_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."TransformationOBJCuration_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: TransformationOBJCuration_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."TransformationOBJCuration_id_seq" OWNED BY public."TransformationOBJCuration".id;


--
-- Name: TransformationProcess_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."TransformationProcess_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: TransformationProcess_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."TransformationProcess_id_seq" OWNED BY public."TransformationProcess".id;


--
-- Name: UserTransformationCrowdSourcingLike; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."UserTransformationCrowdSourcingLike" (
    type integer NOT NULL,
    id_user character varying(256) NOT NULL,
    id_transformation integer NOT NULL,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: TABLE "UserTransformationCrowdSourcingLike"; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public."UserTransformationCrowdSourcingLike" IS 'Valoraciones comunitarias de las oportunidades (get_transformation_likes las agrega).';


--
-- Name: COLUMN "UserTransformationCrowdSourcingLike".type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationCrowdSourcingLike".type IS 'Tipo de valoración (CrowdSourcingLike).';


--
-- Name: COLUMN "UserTransformationCrowdSourcingLike".id_user; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationCrowdSourcingLike".id_user IS 'Quien valora (User.email, seudónimo).';


--
-- Name: COLUMN "UserTransformationCrowdSourcingLike".id_transformation; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationCrowdSourcingLike".id_transformation IS 'Oportunidad valorada.';


--
-- Name: COLUMN "UserTransformationCrowdSourcingLike".created_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public."UserTransformationCrowdSourcingLike".created_at IS 'Fecha, truncada al día.';


--
-- Name: UserTransformationOBJ_id_transformation_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public."UserTransformationOBJ_id_transformation_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: UserTransformationOBJ_id_transformation_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public."UserTransformationOBJ_id_transformation_seq" OWNED BY public."UserTransformationOBJ".id_transformation;


--
-- Name: BasicInformation id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation" ALTER COLUMN id SET DEFAULT nextval('public."BasicInformation_id_seq"'::regclass);


--
-- Name: Climate id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Climate" ALTER COLUMN id SET DEFAULT nextval('public."Climate_id_seq"'::regclass);


--
-- Name: CuratorApplication id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CuratorApplication" ALTER COLUMN id SET DEFAULT nextval('public."CuratorApplication_id_seq"'::regclass);


--
-- Name: Currency id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Currency" ALTER COLUMN id SET DEFAULT nextval('public."Currency_id_seq"'::regclass);


--
-- Name: DocumentaryEvidence id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."DocumentaryEvidence" ALTER COLUMN id SET DEFAULT nextval('public."DocumentaryEvidence_id_seq"'::regclass);


--
-- Name: Language id_language; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Language" ALTER COLUMN id_language SET DEFAULT nextval('public."Language_id_language_seq"'::regclass);


--
-- Name: Location id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Location" ALTER COLUMN id SET DEFAULT nextval('public."Location_id_seq"'::regclass);


--
-- Name: Market id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Market" ALTER COLUMN id SET DEFAULT nextval('public."Market_id_seq"'::regclass);


--
-- Name: Regulations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Regulations" ALTER COLUMN id SET DEFAULT nextval('public."Regulations_id_seq"'::regclass);


--
-- Name: Scalability id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Scalability" ALTER COLUMN id SET DEFAULT nextval('public."Scalability_id_seq"'::regclass);


--
-- Name: SourceClass id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceClass" ALTER COLUMN id SET DEFAULT nextval('public."SourceClass_id_seq"'::regclass);


--
-- Name: SourceSubClass id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceSubClass" ALTER COLUMN id SET DEFAULT nextval('public."SourceSubClass_id_seq"'::regclass);


--
-- Name: SourceType id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceType" ALTER COLUMN id SET DEFAULT nextval('public."SourceType_id_seq"'::regclass);


--
-- Name: Sustainability id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Sustainability" ALTER COLUMN id SET DEFAULT nextval('public."Sustainability_id_seq"'::regclass);


--
-- Name: SustainabilityDevelopmentGoal id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SustainabilityDevelopmentGoal" ALTER COLUMN id SET DEFAULT nextval('public."SustainabilityDevelopmentGoal_id_seq"'::regclass);


--
-- Name: SustainableDevelopmentGoal id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SustainableDevelopmentGoal" ALTER COLUMN id SET DEFAULT nextval('public."SustainableDevelopmentGoal_id_seq"'::regclass);


--
-- Name: TechnologyReadinessLevel id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TechnologyReadinessLevel" ALTER COLUMN id SET DEFAULT nextval('public."TechnologyReadinessLevel_id_seq"'::regclass);


--
-- Name: TransformationMetadata id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationMetadata" ALTER COLUMN id SET DEFAULT nextval('public."TransformationMetadata_id_seq"'::regclass);


--
-- Name: TransformationOBJCuration id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationOBJCuration" ALTER COLUMN id SET DEFAULT nextval('public."TransformationOBJCuration_id_seq"'::regclass);


--
-- Name: TransformationProcess id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationProcess" ALTER COLUMN id SET DEFAULT nextval('public."TransformationProcess_id_seq"'::regclass);


--
-- Name: UserTransformationOBJ id_transformation; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationOBJ" ALTER COLUMN id_transformation SET DEFAULT nextval('public."UserTransformationOBJ_id_transformation_seq"'::regclass);


--
-- Name: BasicInformation BasicInformation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation"
    ADD CONSTRAINT "BasicInformation_pkey" PRIMARY KEY (id);


--
-- Name: CrowdSourcingLike CrowdSourcingLike_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CrowdSourcingLike"
    ADD CONSTRAINT "CrowdSourcingLike_name_key" UNIQUE (name);


--
-- Name: CrowdSourcingLike CrowdSourcingLike_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CrowdSourcingLike"
    ADD CONSTRAINT "CrowdSourcingLike_pkey" PRIMARY KEY (type);


--
-- Name: CuratorApplication CuratorApplication_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CuratorApplication"
    ADD CONSTRAINT "CuratorApplication_pkey" PRIMARY KEY (id);


--
-- Name: DocumentaryEvidence DocumentaryEvidence_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."DocumentaryEvidence"
    ADD CONSTRAINT "DocumentaryEvidence_pkey" PRIMARY KEY (id);


--
-- Name: Language Language_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Language"
    ADD CONSTRAINT "Language_name_key" UNIQUE (name);


--
-- Name: Language Language_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Language"
    ADD CONSTRAINT "Language_pkey" PRIMARY KEY (id_language);


--
-- Name: Language Language_short_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Language"
    ADD CONSTRAINT "Language_short_name_key" UNIQUE (short_name);


--
-- Name: Market Market_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Market"
    ADD CONSTRAINT "Market_pkey" PRIMARY KEY (id);


--
-- Name: Regulations Regulations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Regulations"
    ADD CONSTRAINT "Regulations_pkey" PRIMARY KEY (id);


--
-- Name: Scalability Scalability_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Scalability"
    ADD CONSTRAINT "Scalability_pkey" PRIMARY KEY (id);


--
-- Name: SustainabilityDevelopmentGoal SustainabilityDevelopmentGoal_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SustainabilityDevelopmentGoal"
    ADD CONSTRAINT "SustainabilityDevelopmentGoal_pkey" PRIMARY KEY (id);


--
-- Name: Sustainability Sustainability_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Sustainability"
    ADD CONSTRAINT "Sustainability_pkey" PRIMARY KEY (id);


--
-- Name: TransformationMetadata TransformationMetadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationMetadata"
    ADD CONSTRAINT "TransformationMetadata_pkey" PRIMARY KEY (id);


--
-- Name: TransformationOBJCuration TransformationOBJCuration_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationOBJCuration"
    ADD CONSTRAINT "TransformationOBJCuration_pkey" PRIMARY KEY (id);


--
-- Name: TransformationProcess TransformationProcess_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationProcess"
    ADD CONSTRAINT "TransformationProcess_pkey" PRIMARY KEY (id);


--
-- Name: Transformation Transformation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Transformation"
    ADD CONSTRAINT "Transformation_pkey" PRIMARY KEY (id_transformation);


--
-- Name: UserTransformationOBJ UserTransformationOBJ_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationOBJ"
    ADD CONSTRAINT "UserTransformationOBJ_pkey" PRIMARY KEY (id_transformation);


--
-- Name: User User_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_pkey" PRIMARY KEY (email);


--
-- Name: User User_sub_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_sub_key" UNIQUE (sub);


--
-- Name: User User_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_username_key" UNIQUE (username);


--
-- Name: Climate pk_climate; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Climate"
    ADD CONSTRAINT pk_climate PRIMARY KEY (id, id_language);


--
-- Name: Currency pk_currency; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Currency"
    ADD CONSTRAINT pk_currency PRIMARY KEY (id, id_language);


--
-- Name: Location pk_location; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Location"
    ADD CONSTRAINT pk_location PRIMARY KEY (id, id_language);


--
-- Name: SourceClass pk_sourceclass; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceClass"
    ADD CONSTRAINT pk_sourceclass PRIMARY KEY (id, id_language);


--
-- Name: SourceSubClass pk_sourcesubclass; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceSubClass"
    ADD CONSTRAINT pk_sourcesubclass PRIMARY KEY (id, id_language);


--
-- Name: SourceType pk_sourcetype; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceType"
    ADD CONSTRAINT pk_sourcetype PRIMARY KEY (id, id_language);


--
-- Name: SustainableDevelopmentGoal pk_sustainabledevelopmentgoal; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SustainableDevelopmentGoal"
    ADD CONSTRAINT pk_sustainabledevelopmentgoal PRIMARY KEY (id, id_language);


--
-- Name: TechnologyReadinessLevel pk_technologyreadinesslevel; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TechnologyReadinessLevel"
    ADD CONSTRAINT pk_technologyreadinesslevel PRIMARY KEY (id, id_language);


--
-- Name: UserTransformation pk_usertransformation; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformation"
    ADD CONSTRAINT pk_usertransformation PRIMARY KEY (id_user, id_transformation);


--
-- Name: UserTransformationCrowdSourcingLike pk_usertransformationcrowdsourcinglike; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationCrowdSourcingLike"
    ADD CONSTRAINT pk_usertransformationcrowdsourcinglike PRIMARY KEY (type, id_user, id_transformation);


--
-- Name: UserTransformationOBJ fk_TransformationMetadata; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationOBJ"
    ADD CONSTRAINT "fk_TransformationMetadata" FOREIGN KEY (id_metadata) REFERENCES public."TransformationMetadata"(id);


--
-- Name: Scalability fk_climate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Scalability"
    ADD CONSTRAINT fk_climate FOREIGN KEY (id_climate, id_language) REFERENCES public."Climate"(id, id_language);


--
-- Name: Market fk_currency_economical_estimated_currency; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Market"
    ADD CONSTRAINT fk_currency_economical_estimated_currency FOREIGN KEY (economical_estimated_currency, id_language) REFERENCES public."Currency"(id, id_language);


--
-- Name: Market fk_currency_production_estimated_currency; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Market"
    ADD CONSTRAINT fk_currency_production_estimated_currency FOREIGN KEY (production_estimated_currency, id_language) REFERENCES public."Currency"(id, id_language);


--
-- Name: Climate fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Climate"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: Currency fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Currency"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: Location fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Location"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: SourceClass fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceClass"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: SourceSubClass fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceSubClass"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: SourceType fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SourceType"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: SustainableDevelopmentGoal fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SustainableDevelopmentGoal"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: TechnologyReadinessLevel fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TechnologyReadinessLevel"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: TransformationLanguage fk_language; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationLanguage"
    ADD CONSTRAINT fk_language FOREIGN KEY (id_language) REFERENCES public."Language"(id_language);


--
-- Name: BasicInformation fk_location; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation"
    ADD CONSTRAINT fk_location FOREIGN KEY (id_location, id_language) REFERENCES public."Location"(id, id_language);


--
-- Name: BasicInformation fk_sourceclass; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation"
    ADD CONSTRAINT fk_sourceclass FOREIGN KEY (id_source_class, id_language) REFERENCES public."SourceClass"(id, id_language);


--
-- Name: BasicInformation fk_sourcesubclass; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation"
    ADD CONSTRAINT fk_sourcesubclass FOREIGN KEY (id_source_sub_class, id_language) REFERENCES public."SourceSubClass"(id, id_language);


--
-- Name: BasicInformation fk_sourcetype; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation"
    ADD CONSTRAINT fk_sourcetype FOREIGN KEY (id_source_type, id_language) REFERENCES public."SourceType"(id, id_language);


--
-- Name: SustainabilityDevelopmentGoal fk_sustainability; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SustainabilityDevelopmentGoal"
    ADD CONSTRAINT fk_sustainability FOREIGN KEY (id_sustainability) REFERENCES public."Sustainability"(id);


--
-- Name: SustainabilityDevelopmentGoal fk_sustainabledevelopmentgoal; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."SustainabilityDevelopmentGoal"
    ADD CONSTRAINT fk_sustainabledevelopmentgoal FOREIGN KEY (id_sustainable_development_goal, id_language) REFERENCES public."SustainableDevelopmentGoal"(id, id_language);


--
-- Name: BasicInformation fk_technologyreadinesslevel; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation"
    ADD CONSTRAINT fk_technologyreadinesslevel FOREIGN KEY (id_trl_eu, id_language) REFERENCES public."TechnologyReadinessLevel"(id, id_language);


--
-- Name: BasicInformation fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."BasicInformation"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: Market fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Market"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: Regulations fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Regulations"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: Scalability fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Scalability"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: Sustainability fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Sustainability"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: TransformationLanguage fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationLanguage"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: TransformationProcess fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationProcess"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: UserTransformation fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformation"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: UserTransformationCrowdSourcingLike fk_transformation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationCrowdSourcingLike"
    ADD CONSTRAINT fk_transformation FOREIGN KEY (id_transformation) REFERENCES public."Transformation"(id_transformation);


--
-- Name: Transformation fk_transformationmetadata; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Transformation"
    ADD CONSTRAINT fk_transformationmetadata FOREIGN KEY (id_metadata) REFERENCES public."TransformationMetadata"(id);


--
-- Name: DocumentaryEvidence fk_transformationprocess; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."DocumentaryEvidence"
    ADD CONSTRAINT fk_transformationprocess FOREIGN KEY (id_transformation_process) REFERENCES public."TransformationProcess"(id);


--
-- Name: UserTransformationCrowdSourcingLike fk_type; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationCrowdSourcingLike"
    ADD CONSTRAINT fk_type FOREIGN KEY (type) REFERENCES public."CrowdSourcingLike"(type);


--
-- Name: CuratorApplication fk_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CuratorApplication"
    ADD CONSTRAINT fk_user FOREIGN KEY (id_applicant) REFERENCES public."User"(email);


--
-- Name: TransformationOBJCuration fk_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationOBJCuration"
    ADD CONSTRAINT fk_user FOREIGN KEY (id_curator) REFERENCES public."User"(email);


--
-- Name: UserTransformation fk_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformation"
    ADD CONSTRAINT fk_user FOREIGN KEY (id_user) REFERENCES public."User"(email);


--
-- Name: UserTransformationCrowdSourcingLike fk_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationCrowdSourcingLike"
    ADD CONSTRAINT fk_user FOREIGN KEY (id_user) REFERENCES public."User"(email);


--
-- Name: UserTransformationOBJ fk_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."UserTransformationOBJ"
    ADD CONSTRAINT fk_user FOREIGN KEY (id_user) REFERENCES public."User"(email);


--
-- Name: TransformationOBJCuration fk_usertransformationobj; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."TransformationOBJCuration"
    ADD CONSTRAINT fk_usertransformationobj FOREIGN KEY (id_transformation) REFERENCES public."UserTransformationOBJ"(id_transformation);


--
-- PostgreSQL database dump complete
--


