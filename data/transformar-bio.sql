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
-- Data for Name: BasicInformation; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."BasicInformation" (id, id_transformation, id_language, id_source_type, id_source_class, id_source_sub_class, id_location, id_trl_eu, producing_species_name, common_names, biomass_class, organic_material_name, brief_biomass_description, current_uses_or_transformations, current_negative_impact) FROM stdin;
3	17	1	2	14	19	8	1	Musa sp.	{banano,guineo,plátano}	R	Banana peels	Residues of the banana fruit, including banana peels	{Waste,"Animal feed",Compost}	It can generate an economic impact by turning waste management into an expense.
4	17	2	2	14	19	8	1	Musa sp.	{plátano,guineo,plátano}	R	cáscaras de plátano	Residuos del fruto del plátano, incluidas las cáscaras de plátano	{Residuos,"Pienso para animales",Composta}	Puede generar un impacto económico al convertir la gestión de residuos en un gasto.
5	17	3	2	14	19	8	1	Musa sp.	{banana,guinéu,banana}	R	Cascas de banana	Resíduos do fruto da banana, incluindo cascas de banana	{Resíduos,"Alimentação animal",Compostagem}	Ela pode gerar um impacto econômico ao transformar o gerenciamento de resíduos em uma despesa.
9	86	1	6	33	84	184	3	Pinus radiata	{"Pine sawdust"}	R	Sawdust	Lignocellulosic waste from timber industry. Used as energy source for domestic heating and cooking.	{"Biofuel pellets"}	There is a controversy about the carbon neutrality of sawdust since it has been widely labeled as carbon neutral; however, the reabsorption of carbon dioxide from sawdust combustion by other trees takes long periods of time, and assuming that new trees are planted. On the other hand, pollutant emissions are released immediately.
10	86	2	6	33	84	184	3	Pinus radiata	{"Serrín de pino"}	R	Serrín	Residuos lignocelulósicos de la industria maderera. Se utiliza como fuente de energía para la calefacción doméstica y la cocina.	{"Pellets de biocombustible"}	Existe una controversia acerca de la neutralidad en carbono del aserrín, ya que se lo ha etiquetado ampliamente como neutro en carbono; sin embargo, la reabsorción del dióxido de carbono de la combustión del aserrín por parte de otros árboles lleva largos períodos de tiempo, y suponiendo que se planten nuevos árboles. Por otro lado, las emisiones contaminantes se liberan inmediatamente.
11	86	3	6	33	84	184	3	Pinus radiata	{"Serragem de pinho"}	R	Serragem	Resíduos lignocelulósicos da indústria madeireira. Usado como fonte de energia para aquecimento e cozimento domésticos.	{"Pellets de biocombustível"}	Há uma controvérsia sobre a neutralidade de carbono da serragem, uma vez que ela tem sido amplamente rotulada como neutra em carbono; no entanto, a reabsorção do dióxido de carbono da combustão da serragem por outras árvores leva longos períodos de tempo e supondo que novas árvores sejam plantadas. Por outro lado, as emissões de poluentes são liberadas imediatamente.
12	92	1	2	22	19	8	1	Persea americana	{Aguacate,Palta}	R	Avocado seed	The avocado seed is an ideal candidate for biorefinery due to high production and consumption of the fruit, its seed is 30% of the total mass. It has chemical components such as: fatty acids, steroids, potassium, and its antioxidants, antibacterial and cytotoxic properties. Its natural dye can replace tartrazin dye used in food and dairy industries	{"Discarded as waste","at present"}	There are no negative impacts reported
13	92	2	2	22	19	8	1	Persea americana	{Aguacate,Palta}	R	Semilla de aguacate	La semilla de aguacate es una candidata ideal para la biorrefinería debido a la alta producción y consumo del fruto, su semilla representa el 30% de la masa total. Tiene componentes químicos como: ácidos grasos, esteroides, potasio y sus propiedades antioxidantes, antibacterianas y citotóxicas. Su colorante natural puede reemplazar el colorante de tartrazina utilizado en las industrias alimentaria y láctea.	{"Se desechan como residuos","en la actualidad"}	No se ha informado de ningún impacto negativo
14	92	3	2	22	19	8	1	Persea americana	{Aguacate,Palta}	R	Semente de abacate	A semente de abacate é uma candidata ideal para biorrefinaria devido à alta produção e consumo da fruta, sua semente representa 30% da massa total. Possui componentes químicos como: ácidos graxos, esteróides, potássio e suas propriedades antioxidantes, antibacterianas e citotóxicas. Seu corante natural pode substituir o corante tartrazina usado nas indústrias de alimentos e laticínios	{"Descartado como resíduo",atualmente}	Não há impactos negativos relatados
15	36	1	7	22	33	8	2	moringa oleifera lam.	{moringa}	R	moringa husk	It is originary from Asia, introduced in Ecuador in 2012.  It is known as a super food. Its seeds and leaves can be consumed daily to regulate blood pressure, reduce cholesterol, and even aid combat diabetes. Moringa seed oil can be used for cosmetic purposes. Moringa husk is available as a residue in Guayas, Ecuador.	{"Nutritional supplement","moringa seed oil","moringa almonds","moringa dehydrated leaves"}	There are no known negative impacts regarding the production of moringa.
16	36	2	7	22	33	8	2	lámpara de moringa oleifera.	{moringa}	R	cáscara de moringa	Es originaria de Asia, introducida en Ecuador en 2012. Se le conoce como superalimento. Sus semillas y hojas se pueden consumir a diario para regular la presión arterial, reducir el colesterol e incluso ayudar a combatir la diabetes. El aceite de semilla de moringa se puede utilizar con fines cosméticos. La cáscara de moringa está disponible como residuo en Guayas, Ecuador.	{"Suplemento nutricional","aceite de semilla de moringa","almendras moringa","hojas deshidratadas de moringa"}	No se conocen impactos negativos relacionados con la producción de moringa.
17	36	3	7	22	33	8	2	moringa oleifera lam.	{moringa}	R	casca de moringa	É originário da Ásia, introduzido no Equador em 2012. É conhecido como um superalimento. Suas sementes e folhas podem ser consumidas diariamente para regular a pressão arterial, reduzir o colesterol e até mesmo ajudar a combater o diabetes. O óleo de semente de moringa pode ser usado para fins cosméticos. A casca de moringa está disponível como resíduo em Guayas, Equador.	{"Suplemento nutricional","óleo de semente de moringa","amêndoas de moringa","folhas desidratadas de moringa"}	Não há impactos negativos conhecidos em relação à produção de moringa.
18	117	1	2	25	19	8	3	Pyrus communis	{Pear}	N	Pear peel	The pear peel is the thin, smooth, and edible outer layer of the pear fruit. It is rich in fiber, vitamins, and antioxidants, and contains sugars and volatile compounds that give it its distinct properties. The pear peel is primarily composed of plant-based structural carbohydrates such as cellulose, hemicellulose, and lignin.	{Jams,jellies,flavors,supplements,"animal feeds"}	Not using pear peel can have negative environmental impacts related to waste and resource use. Discarded pear peels can contribute to landfill space and greenhouse gas emissions, while wasting resources used to produce and transport the pears.
35	162	3	2	25	26	8	1	Eucalyptus globulus	{eucalipto}	N	folhas de eucalipto	As folhas de eucalipto constituem matérias-primas e baratas com conhecida atividade antimicrobiana, que não são comumente usadas na indústria da aquicultura, constituindo assim uma fonte de agentes antimicrobianos para uma nova economia potencial sustentável para o mercado equatoriano.	{"Extratos de folhas de eucalipto são comumente usados como antibacterianos naturais."}	N/A
19	117	2	2	25	19	8	3	Pyrus communis	{Pera}	N	cáscara de pera	La cáscara de pera es la capa exterior fina, lisa y comestible del fruto de la pera. Es rico en fibra, vitaminas y antioxidantes, y contiene azúcares y compuestos volátiles que le confieren sus propiedades distintivas. La cáscara de pera se compone principalmente de carbohidratos estructurales de origen vegetal, como celulosa, hemicelulosa y lignina.	{Mermeladas,gelatinas,sabores,suplementos,"piensos para animales"}	No utilizar cáscara de pera puede tener impactos ambientales negativos relacionados con los residuos y el uso de recursos. Las cáscaras de pera desechadas pueden contribuir al espacio en los vertederos y a las emisiones de gases de efecto invernadero, al tiempo que desperdician los recursos utilizados para producir y transportar las peras.
20	117	3	2	25	19	8	3	Pyrus communis	{Pêra}	N	Casca de pêra	A casca da pêra é a camada externa fina, lisa e comestível da fruta da pera. É rico em fibras, vitaminas e antioxidantes e contém açúcares e compostos voláteis que lhe conferem propriedades distintas. A casca da pêra é composta principalmente por carboidratos estruturais à base de plantas, como celulose, hemicelulose e lignina.	{Geleias,geléias,sabores,suplementos,"alimentos para animais"}	Não usar casca de pera pode ter impactos ambientais negativos relacionados ao uso de resíduos e recursos. As cascas de pera descartadas podem contribuir para o espaço em aterros sanitários e para as emissões de gases de efeito estufa, enquanto desperdiçam recursos usados para produzir e transportar as peras.
21	72	1	2	8	33	8	3	Coffea arabica L.	{Coffee}	R	coffee husks	Residues from coffee industry	{"fuel in farms",silage,"animal feed","fermentation studies","use as adsorbents"}	Solid waste
22	72	2	2	8	33	8	3	Coffea arábica L.	{Café}	R	cáscaras de café	Residuos de la industria del café	{"combustible en granjas",ensilaje,"pienso para animales","estudios de fermentación","utilizar como adsorbentes"}	Residuos sólidos
23	72	3	2	8	33	8	3	Coffea arábica L.	{Café}	R	cascas de café	Resíduos da indústria do café	{"combustível em fazendas",ensilagem,"ração animal","estudos de fermentação","usar como adsorventes"}	Resíduos sólidos
24	78	1	2	7	33	8	3	Theobroma cacao L.	{cocoa}	R	cocoa husk	Cocoa husk residues from agro-industry	{chocolate,"cocoa powder",liquor}	residues production without proper post-treatment
25	78	2	2	7	33	8	3	Theobroma cacao L.	{cacao}	R	cáscara de cacao	Residuos de cáscara de cacao procedentes de la agroindustria	{chocolate,"cacao en polvo",licor}	producción de residuos sin un tratamiento posterior adecuado
26	78	3	2	7	33	8	3	Theobroma cacao L.	{cacau}	R	casca de cacau	Resíduos de casca de cacau da agroindústria	{chocolate,"cacau em pó",licor}	produção de resíduos sem pós-tratamento adequado
27	141	1	1	33	37	62	1	Musa sp	{Banana,fig}	N	Banana leaves	Waste foliage of banana trees	{"Bananas are harvested once for their fruit and the tree is cut down and discarded."}	Burning foliage, transportation costs
28	141	2	1	33	37	62	1	Musa sp.	{Plátano,higuera}	N	Hojas de plátano	Follaje residual de plataneras	{"Los plátanos se cosechan una vez por su fruto y el árbol se corta y se desecha."}	Quema de follaje, costos de transporte
29	141	3	1	33	37	62	1	Musa sp	{Banana,figo}	N	Folhas de banana	Resíduos de folhagem de bananeiras	{"As bananas são colhidas uma vez para obter seus frutos e a árvore é cortada e descartada."}	Queima de folhagem, custos de transporte
33	162	1	2	25	26	8	1	Eucalyptus globulus	{eucalyptus}	N	eucalyptus leaves	Eucalyptus leaves constitute raw and cheap materials with well-known antimicrobial activity, which are not commonly used in the aquaculture industry, thus constituting a source of antimicrobial agents for a new potential sustainable economy for the Ecuadorian market.	{"Eucalyptus leaf extracts are commonly used as natural antibacterials."}	N/A
34	162	2	2	25	26	8	1	Eucalyptus globulus	{eucalipto}	N	hojas de eucalipto	Las hojas de eucalipto constituyen materias primas y baratas con reconocida actividad antimicrobiana, que no se utilizan comúnmente en la industria de la acuicultura, por lo que constituyen una fuente de agentes antimicrobianos para una nueva economía sostenible potencial para el mercado ecuatoriano.	{"Los extractos de hojas de eucalipto se utilizan comúnmente como antibacterianos naturales."}	N/A
36	161	1	2	7	33	8	2	Theobroma cacao L.	{cocoa}	R	Cocoa pod husks	Cocoa pod husk residues from agro-industrial processing	{chocolate,"cocoa powder",liquor}	Agri-industrial residues production without proper management or post-treatment
37	161	2	2	7	33	8	2	Theobroma cacao L.	{cacao}	R	Cáscaras de vaina de cacao	Residuos de cáscara de vaina de cacao procedentes del procesamiento agroindustrial	{chocolate,"cacao en polvo",licor}	Producción de residuos agroindustriales sin una gestión o tratamiento posterior adecuados
38	161	3	2	7	33	8	2	Theobroma cacao L.	{cacau}	R	Cascas de cacau	Resíduos de casca de cacau provenientes do processamento agroindustrial	{chocolate,"cacau em pó",licor}	Produção de resíduos agroindustriais sem gerenciamento adequado ou pós-tratamento
39	160	1	2	14	19	239	3	Musa spp.	{Banana}	N	Banana peels	Banana peels are the outer envelopes and by-products of household banana consumption and processing. They contain 6-9% crude protein and 20-30% NDF on dry matter basis, with green peels containing about 15% starch that transforms into 30% free sugars when ripe. The lignin content increases from 7% to 15% during ripening.	{"complementary feeds for cattle","feed for small rumiants"}	Waste management issues in urban areas. For instance, in Aksum Town, Ethiopia, banana peels constitute a significant portion of the approximately 10 tons of daily garbage, with more than 30% of garbage remaining uncollected on pavements, streets, sewerage outlets, and water channels due to high collection and disposal costs.
40	160	2	2	14	19	239	3	Musa spp.	{Plátano}	N	cáscaras de plátano	Las cáscaras de plátano son las envolturas exteriores y los subproductos del consumo y procesamiento del banano doméstico. Contienen entre un 6 y un 9% de proteína cruda y entre un 20 y un 30% de NDF en base a materia seca, y las cáscaras verdes contienen aproximadamente un 15% de almidón que se transforma en un 30% de azúcares libres cuando están maduras. El contenido de lignina aumenta del 7% al 15% durante la maduración.	{"piensos complementarios para ganado","piensos para pequeños rumiantes"}	Problemas de gestión de residuos en áreas urbanas. Por ejemplo, en la ciudad de Aksum (Etiopía), las cáscaras de plátano representan una parte importante de las aproximadamente 10 toneladas de basura que se tiran diariamente, y más del 30% de la basura queda sin recoger en las aceras, calles, puntos de alcantarillado y canales de agua debido a los altos costos de recolección y eliminación.
41	160	3	2	14	19	239	3	Musa spp.	{Banana}	N	Cascas de banana	As cascas de banana são os envelopes externos e os subprodutos do consumo e processamento doméstico da banana. Eles contêm 6-9% de proteína bruta e 20-30% de NDF com base na matéria seca, com cascas verdes contendo cerca de 15% de amido que se transforma em 30% de açúcares livres quando maduros. O teor de lignina aumenta de 7% para 15% durante o amadurecimento.	{"alimentos complementares para bovinos","ração para pequenos ruminantes"}	Problemas de gestão de resíduos em áreas urbanas. Por exemplo, na cidade de Aksum, Etiópia, as cascas de banana constituem uma porção significativa das aproximadamente 10 toneladas de lixo diário, com mais de 30% do lixo permanecendo não coletado nas calçadas, ruas, pontos de esgoto e canais de água devido aos altos custos de coleta e descarte.
42	159	1	1	1	92	187	5	Synsepalum Dulcificum	{"Miracle Fruit Berry","Miracle Frruit",Miraculin}	R	miracle fruit berry seed	Miracle Fruit, native to West Africa and grown worldwide, contains miraculin that makes sour foods taste sweet. The fruit shows potential in medicine, gastronomy, and industry while promoting biodiversity. Its diverse applications support circular economy practices and resource efficiency.Each berry contains 1 seed from which the oil is extracted.	{"Miracle Fruit Berry Seed Oil","Lyophilized Berries",Tablets,Shampoo,Conditioner}	None.
43	159	2	1	1	92	187	5	Synsepalum dulcificum	{"Baya de fruta milagrosa","Fruta milagrosa",Miraculina}	R	semilla de baya de fruta milagrosa	Miracle Fruit, originaria de África occidental y cultivada en todo el mundo, contiene milaculina que hace que los alimentos ácidos tengan un sabor dulce. La fruta tiene potencial en la medicina, la gastronomía y la industria, al tiempo que promueve la biodiversidad. Sus diversas aplicaciones apoyan las prácticas de economía circular y la eficiencia de los recursos. Cada baya contiene 1 semilla de la que se extrae el aceite.	{"Aceite de semillas de bayas Miracle Fruit","Bayas liofilizadas",Tabletas,Champú,acondicionador}	Ninguna.
44	159	3	1	1	92	187	5	Synsepalum dulcificum	{"Fruta milagrosa","Fruta milagrosa",Miraculina}	R	semente de fruta milagrosa	A fruta milagrosa, nativa da África Ocidental e cultivada em todo o mundo, contém miraculina que faz com que os alimentos azedos tenham um sabor doce. A fruta mostra potencial na medicina, gastronomia e indústria, ao mesmo tempo que promove a biodiversidade. Suas diversas aplicações apoiam práticas de economia circular e eficiência de recursos. Cada baga contém 1 semente da qual o óleo é extraído.	{"Óleo de semente de frutas milagrosas","Bagas liofilizadas",Comprimidos,Xampu,Condicionador}	Nenhuma.
45	168	1	11	34	37	79	4	Bombonaje - Chelyocarpus Ulei	{Bombonaje,"Sacha Aguajillo"}	N	Chelyocarpus Ulei	Chelyocarpus ulei is a single-stemmed palm reaching 1 to 8 meters in height, with fan-shaped leaves up to 1.5 meters in diameter. It is found in tropical rainforests.	{"Traditionally the stems are burned and the ashes are used as a salt substitute","Potential use in bioplastics and biodegradable paper."}	Lack of knowledge about sustainable management. Possible population reduction if overexploited.
46	168	2	11	34	37	79	4	Bombonaje - Chelyocarpus Ulei	{Bombonaje,"Sacha Aguajillo"}	N	Chelyocarpus Ulei	Chelyocarpus ulei es una palmera de un solo tallo que alcanza de 1 a 8 metros de altura, con hojas en forma de abanico de hasta 1,5 metros de diámetro. Se encuentra en las selvas tropicales.	{"Tradicionalmente, los tallos se queman y las cenizas se utilizan como sustituto de la sal.","Uso potencial en bioplásticos y papel biodegradable."}	Falta de conocimiento sobre la gestión sostenible. Posible reducción de la población en caso de sobreexplotación.
47	168	3	11	34	37	79	4	Bombonaje - Chelyocarpus Ulei	{Bombonaje,"Sacha Aguajillo"}	N	Chelyocarpus Ulei	Chelyocarpus ulei é uma palmeira de caule único que atinge de 1 a 8 metros de altura, com folhas em forma de leque de até 1,5 metro de diâmetro. É encontrado em florestas tropicais.	{"Tradicionalmente, os caules são queimados e as cinzas são usadas como substituto do sal.","Uso potencial em bioplásticos e papel biodegradável."}	Falta de conhecimento sobre gestão sustentável. Possível redução da população se superexplorada.
48	167	1	11	33	37	79	4	Chambira - Astrocaryum chambira	{Chambira}	N	Natural Biomass	Astrocaryum chambira is a spiny palm that can reach up to 25 meters in height. Its young leaves provide high quality fibers used in the production of handicrafts such as nets, hammocks and bags.	{"Production of ropes and fibers for handicraft fabrics","Production of hammocks bags nets and other products","Potential use in biocomposites due to its resistant properties","Handicraft fabrics hammocks bags nets and other products can be produced from the fibers and ropes derived from this material","Its resistant properties also lend it to potential use in biocomposites."}	Overexploitation without adequate reforestation. Loss of biodiversity in their habitat due to deforestation.
49	167	2	11	33	37	79	4	Chambira - Astrocaryum chambira	{Chambira}	N	Biomasa natural	Astrocaryum chambira es una palmera espinosa que puede alcanzar hasta 25 metros de altura. Sus hojas jóvenes proporcionan fibras de alta calidad que se utilizan en la producción de artesanías como redes, hamacas y bolsas.	{"Producción de cuerdas y fibras para tejidos artesanales","Producción de hamacas, bolsas, redes y otros productos","Potencial uso en biocompuestos debido a sus propiedades de resistencia","Se pueden producir telas artesanales, hamacas, bolsas, redes y otros productos a partir de las fibras y cuerdas derivadas de este material.","Sus propiedades de resistencia también permiten su uso potencial en biocompuestos."}	Sobreexplotación sin una reforestación adecuada. Pérdida de biodiversidad en su hábitat debido a la deforestación.
50	167	3	11	33	37	79	4	Chambira - Astrocaryum chambira	{Chambira}	N	Biomassa natural	Astrocaryum chambira é uma palmeira espinhosa que pode atingir até 25 metros de altura. Suas folhas jovens fornecem fibras de alta qualidade usadas na produção de artesanato, como redes, redes e bolsas.	{"Produção de cordas e fibras para tecidos artesanais","Produção de redes, bolsas, redes e outros produtos","Potencial de uso em biocompósitos devido às suas propriedades resistentes","Tecidos artesanais, redes, bolsas, redes e outros produtos podem ser produzidos a partir das fibras e cordas derivadas desse material.","Suas propriedades resistentes também o conferem ao uso potencial em biocompósitos."}	Sobreexploração sem reflorestamento adequado. Perda de biodiversidade em seu habitat devido ao desmatamento.
51	166	1	11	34	37	79	4	Aguaje - Mauritia flexuosa	{"Aguaje (Peru)","Moriche (Venezuela",Colombia),"Buriti (Brazil)","Canangucho (Colombia)","Water Palm (Various regions)"}	N	Mauritia flexuosa	Mauritia flexuosa (Aguaje) is a palm native to wetland and tropical forest ecosystems. Its biomass is composed of a fibrous trunk, large leaves and fruits rich in oils and carotenoids. Its high cellulose and lignin content makes it suitable for various industrial and energy applications.	{"Human consumption (fruit pulp rich in vitamin A and antioxidants)","Production of natural oils for cosmetics and food","Production of flours and nutritional supplements."}	Deforestation and ecosystem degradation due to overexploitation of the fruit, Loss of biodiversity due to indiscriminate logging of palms for fruit extraction instead of sustainable methods, Impact on the availability of the resource for local communities and fauna that depend on aguaje.
52	166	2	11	34	37	79	4	Aguaje - Mauricia flexuosa	{"Aguaje (Perú)","Moriche (Venezuela)",Colombia),"Buriti (Brasil)","Canangucho (Colombia)","Water Palm (varias regiones)"}	N	Mauritia flexuosa	Mauritia flexuosa (Aguaje) es una palmera originaria de los ecosistemas de humedales y bosques tropicales. Su biomasa está compuesta por un tronco fibroso, hojas grandes y frutos ricos en aceites y carotenoides. Su alto contenido de celulosa y lignina lo hace adecuado para diversas aplicaciones industriales y energéticas.	{"Consumo humano (pulpa de fruta rica en vitamina A y antioxidantes)","Producción de aceites naturales para cosmética y alimentación","Producción de harinas y suplementos nutricionales."}	Deforestación y degradación del ecosistema debido a la sobreexplotación de la fruta, pérdida de biodiversidad debido a la tala indiscriminada de palmeras para la extracción de fruta en lugar de métodos sostenibles, impacto en la disponibilidad del recurso para las comunidades locales y la fauna que dependen del aguaje.
53	166	3	11	34	37	79	4	Aguaje - Maurícia flexuosa	{"Aguaje (Perú)","Moriche (Venezuela)",Colômbia),"Buriti (Brasil)","Canangucho (Colômbia)","Water Palm (várias regiões)"}	N	Maurícia flexuosa	Mauritia flexuosa (Aguaje) é uma palmeira nativa dos ecossistemas de zonas úmidas e florestas tropicais. Sua biomassa é composta por um tronco fibroso, folhas grandes e frutos ricos em óleos e carotenóides. Seu alto teor de celulose e lignina o torna adequado para várias aplicações industriais e energéticas.	{"Consumo humano (polpa de frutas rica em vitamina A e antioxidantes)","Produção de óleos naturais para cosméticos e alimentos","Produção de farinhas e suplementos nutricionais."}	Desmatamento e degradação do ecossistema devido à superexploração da fruta, Perda de biodiversidade devido ao corte indiscriminado de palmeiras para extração de frutas em vez de métodos sustentáveis, Impacto na disponibilidade do recurso para comunidades locais e fauna que dependem do aguaje.
54	170	1	1	22	65	8	2	Plukenetia volubilis,  Lupinus mutabilis	{"Sacha Inchi",Chocho}	P	Sacha Inchi seeds, Lupin (Chocho) seeds	We transform lupin and sacha inchi into high-quality plant protein ingredients through cleaning, oil extraction, antinutrient removal, drying, milling, concentration and ultrasound purification, achieving functional flours with up to 70% protein, ideal for plant-based products and sustainable nutrition.	{"Cleaning and conditioning of seeds","Mechanical oil extraction","Antinutrient removal","Ultrasound assisted protein concentration","Drying through centrifugation and heat convection","Milling and particle size reduction"}	The traditional removal of antinutrients uses a large amount of water. We are trying to use ultrasound technology to reduce the water consumption by 50% or less.
55	170	2	1	22	65	8	2	Plukenetia volubilis, Lupinus mutabilis	{"Sacha Inchi",Chocho}	P	Semillas de Sacha Inchi, semillas de Lupin (Chocho)	Transformamos el altramuz y el sacha inchi en ingredientes proteicos vegetales de alta calidad mediante la limpieza, la extracción de aceite, la eliminación de antinutrientes, el secado, la molienda, la concentración y la purificación por ultrasonido, logrando harinas funcionales con hasta un 70% de proteína, ideales para productos de origen vegetal y una nutrición sostenible.	{"Limpieza y acondicionamiento de semillas","Extracción mecánica de aceite","Eliminación de antinutrientes","Concentración proteica asistida por ultrasonido","Secado por centrifugación y convección térmica","Fresado y reducción del tamaño de las partículas"}	La eliminación tradicional de antinutrientes utiliza una gran cantidad de agua. Estamos intentando utilizar la tecnología de ultrasonidos para reducir el consumo de agua en un 50% o menos.
65	211	3	1	33	21	235	2	Pycnoporus sanguineus	{"Fungo solar",Cumichichitg}	N	Biomassa fúngica	Basidiomiceto tropical da família Polyporaceae, amplamente distribuído na América, África, Ásia, Oceania e Europa, presente na Colômbia da Amazônia à região andina. Este cogumelo se destaca por sua intensa cor avermelhada, simbolicamente relacionada ao fogo, e por seu antigo uso medicinal.	{Antiinflamatório,"Protetor solar","Remédio para micose oral","Coloração do couro cabeludo",Antidiarreico,Antiparasitário,"Cosméticos naturais"}	Os possíveis impactos negativos ainda estão sendo avaliados e nenhum impacto negativo foi documentado até o momento.
56	170	3	1	22	65	8	2	Plukenetia volubilis, Lupinus mutabilis	{"Sacha Inchi",Chocho}	P	Sementes de Sacha Inchi, sementes de tremoço (Chocho)	Transformamos tremoço e sacha inchi em ingredientes proteicos vegetais de alta qualidade por meio de limpeza, extração de óleo, remoção de antinutrientes, secagem, moagem, concentração e purificação por ultrassom, obtendo farinhas funcionais com até 70% de proteína, ideais para produtos vegetais e nutrição sustentável.	{"Limpeza e condicionamento de sementes","Extração mecânica de óleo","Remoção de antinutrientes","Concentração de proteína assistida por ultras","Secagem por centrifugação e convecção térmica","Fresamento e redução do tamanho de partículas"}	A remoção tradicional de antinutrientes usa uma grande quantidade de água. Estamos tentando usar a tecnologia de ultrassom para reduzir o consumo de água em 50% ou menos.
57	220	1	1	5	31	221	3	Chenopodium quinoa; Euterpe precatoria	{Quinua,Acai}	N	quinoa flour; Asai dried	Quinoa is widely cultivated in the High Andes of Bolivia, Peru. one of the main characteristic is its high amount of amino acids and proteins. Only the edible seeds are harvested.\nAçai, is a palm tree growing in the Amazon, characterized by its amount of antioxidants. Is the fibrous material surrounding the seed, removed during pulp production..	{"Quinoa seeds are  used in different dishes and cookies. Açai is widely used in Brazil as juice and ice-cream"}	Currently Quinoa is heavily exported as raw material, and in different  zones destroying native soil and ecosystems.
58	220	2	1	5	31	221	3	Quenopodium quinoa; Euterpe precatoria	{Quinua,Acai}	N	harina de quinua; seca Asai	La quinua se cultiva ampliamente en los Altos Andes de Bolivia, Perú. Una de las principales características es su alta cantidad de aminoácidos y proteínas. Solo se cosechan las semillas comestibles.\nEl açai, es una palmera que crece en la Amazonía, que se caracteriza por su cantidad de antioxidantes. Es el material fibroso que rodea la semilla, que se elimina durante la producción de pulpa.	{"Las semillas de quinua se utilizan en diferentes platos y galletas. El açai se usa ampliamente en Brasil como jugo y helado"}	Actualmente, la quinua se exporta en gran medida como materia prima y, en diferentes zonas, destruye el suelo y los ecosistemas nativos.
59	220	3	1	5	31	221	3	Chenopodium quinoa; Euterpe precatoria	{Quinua,Açaí}	N	farinha de quinoa; seca na Ásia	A quinoa é amplamente cultivada nos Altos Andes da Bolívia, Peru. uma das principais características é sua alta quantidade de aminoácidos e proteínas. Somente as sementes comestíveis são colhidas.\nAçaí, é uma palmeira que cresce na Amazônia, caracterizada por sua quantidade de antioxidantes. É o material fibroso que envolve a semente, removido durante a produção da polpa..	{"As sementes de quinoa são usadas em diferentes pratos e biscoitos. O açaí é amplamente utilizado no Brasil como suco e sorvete"}	Atualmente, a quinoa é fortemente exportada como matéria-prima e em diferentes zonas, destruindo o solo e os ecossistemas nativos.
60	219	1	7	1	34	79	5	Oil Palm - Elaeis guineensis	{"Oil palm","African oil palm","Oil palm","Guinean palm tree"}	R	Escobajo and palm oil fiber	Escobajo and palm fiber are waste generated from the crude oil extraction process and represent up to 40% of the total bunch of fresh fruit. It is characterized by its lignocellulosic composition, thin filaments, highly flammable material and high calorific value.	{"Organic fertilizer",Biofuel,"Biodegradable Packaging","String manufacturing","Animal feed"}	Deforestation and loss of biodiversity due to intensive and extensive use of oil palm plantations. Generation of wastewater and reduction of the availability of clean water for human and agricultural consumption, generation of vectors due to inadequate management of solid waste
61	219	2	7	1	34	79	5	Palma Aceitera - Elaeis guineensis	{"Palma aceitera","Palma africana de aceite","Palma del aceite","Palmera de Guinea"}	R	Escobajo y fibra de Palma aceitera	El escobajo y fibra de palma son residuos generados del proceso de extracción de aceite crudo y representan hasta el 40% del total del racimo de fruto fresco. Se caracteriza por su composición lignocelulósico, filamentos delgados, material altamente inflamble y alto poder calorífico.	{"Abono orgánico",Biocombustible,"Envases Biodegradables","Fabricación de cuerdas","Alimentación animal"}	Deforestación y pérdida de biodiversidad por uso intensivo y extensivo de plantaciones de palma aceitera. Generación de aguas residuales y reducción de disponibilidad de agua limpia para consumo humano y agropecuario, generación de vectores por manejo inadeacuado de residuos sólidos
62	219	3	7	1	34	79	5	Dendê - Elaeis guineensis	{"Palmeira de óleo","Palmeira de óleo africana","Palmeira de óleo","Palmeira guineense"}	R	Escobajo e fibra de óleo de palma	Escobajo e fibra de palma são resíduos gerados no processo de extração do petróleo bruto e representam até 40% do cacho total de frutas frescas. É caracterizada por sua composição lignocelulósica, filamentos finos, material altamente inflamável e alto poder calorífico.	{"Fertilizante orgânico",Biocombustível,"Embalagem biodegradável","Fabricação de cordas","Alimentação animal"}	Desmatamento e perda de biodiversidade devido ao uso intensivo e extensivo das plantações de dendezeiros. Geração de águas residuais e redução da disponibilidade de água limpa para consumo humano e agrícola, geração de vetores devido ao gerenciamento inadequado de resíduos sólidos
63	211	1	1	33	21	235	2	Pycnoporus sanguineus	{"Sun fungus",Cumichichitg}	N	Fungal biomass	Tropical basidiomycete of the Polyporaceae family, widely distributed in America, Africa, Asia, Oceania and Europe, present in Colombia from the Amazon to the Andean region. This mushroom stands out for its intense reddish color, symbolically related to fire, and for its ancient medicinal use.	{Anti-inflammatory,Sunscreen,"Remedy for oral mycosis","Scalp staining",Antidiarrheal,Antiparasitic,"Natural cosmetics"}	Possible negative impacts are still being evaluated, and no negative impacts have been documented to date.
64	211	2	1	33	21	235	2	Pycnoporus sanguineus	{"Hongo del sol",Cumichichitg}	N	Biomasa fungica	Basidiomiceto tropical de la familia Polyporaceae, ampliamente distribuido en América, África, Asia, Oceanía y Europa, presente en Colombia desde el Amazonas hasta la región Andina. Este hongo destaca por su intensa coloración rojiza, relacionada simbólicamente con el fuego, y por su uso ancestral medicinal.	{Antiinflamatorio,"Protector solar","Remedio para la micosis bucal","Tinción del cuero cabelludo",Antidiarreico,Antiparasitario,"Cosmética natural"}	Se siguen evaluando posibles impactos negativos, para fecha no se tiene documentado ningún impacto negativo.
\.


--
-- Data for Name: Climate; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Climate" (id, id_language, name) FROM stdin;
1	1	Polar
1	2	Polar
1	3	Polar
2	1	Boreal Forest biome
2	2	Bioma del bosque boreal
2	3	Bioma florestal boreal
3	1	Temperate Broadleaf Forest biome
3	2	Bioma del bosque templado de hoja ancha
3	3	Bioma florestal de folha larga temperada
4	1	Temperate Coniferous forest biome
4	2	Bioma del bosque templado de coníferas
4	3	Bioma florestal conífero temperado
5	1	Tropical/Subtropical Forest biome
5	2	Bioma del bosque tropical/subtropical
5	3	Bioma da floresta tropical/subtropical
6	1	Grassland biome
6	2	Bioma de pastizales
6	3	Bioma das pradarias
7	1	Shrub biome
7	2	Bioma de arbustos
7	3	Bioma Shrubland
8	1	Cropland biome
8	2	Bioma de tierras de cultivo
8	3	Bioma Cropland
9	1	Natural wetland biome
9	2	Bioma de humedales naturales
9	3	Bioma natural do pântano
10	1	Tundra biome
10	2	Bioma de tundra
10	3	Bioma Tundra
11	1	Savanna biome
11	2	Bioma de sabana
11	3	Bioma Savana
12	1	Desert biome
12	2	Bioma del desierto
12	3	Bioma do deserto
13	1	Glacier biome
13	2	Bioma del glaciar
13	3	Bioma Glaciar
14	1	Bare soil biome
14	2	Bioma del suelo desnudo
14	3	Bioma do solo descoberto
15	1	Unknown
15	2	Desconocido
15	3	Desconhecido
\.


--
-- Data for Name: CrowdSourcingLike; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."CrowdSourcingLike" (type, name) FROM stdin;
1	bookmark
2	technically_viable
3	economically_viable
4	environmentally_viable
5	socially_viable
\.


--
-- Data for Name: CuratorApplication; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."CuratorApplication" (id, id_applicant, created_at, description, accepted) FROM stdin;
10	user-003@example.invalid	2022-01-01 00:00:00-05		t
12	user-006@example.invalid	2022-01-01 00:00:00-05		t
15	user-007@example.invalid	2022-01-01 00:00:00-05		t
11	user-009@example.invalid	2022-01-01 00:00:00-05		t
6	user-015@example.invalid	2022-01-01 00:00:00-05		f
19	user-010@example.invalid	2023-01-01 00:00:00-05		f
18	user-010@example.invalid	2023-01-01 00:00:00-05		f
17	user-010@example.invalid	2023-01-01 00:00:00-05		f
9	user-015@example.invalid	2022-01-01 00:00:00-05		t
8	user-015@example.invalid	2022-01-01 00:00:00-05		f
7	user-015@example.invalid	2022-01-01 00:00:00-05		f
5	user-015@example.invalid	2022-01-01 00:00:00-05		f
4	user-015@example.invalid	2022-01-01 00:00:00-05		f
3	user-015@example.invalid	2022-01-01 00:00:00-05		f
2	user-015@example.invalid	2022-01-01 00:00:00-05		f
1	user-015@example.invalid	2022-01-01 00:00:00-05		f
16	user-017@example.invalid	2023-01-01 00:00:00-05		f
13	user-019@example.invalid	2022-01-01 00:00:00-05		t
14	user-031@example.invalid	2022-01-01 00:00:00-05		t
22	user-063@example.invalid	2023-01-01 00:00:00-05		f
20	user-114@example.invalid	2023-01-01 00:00:00-05		t
21	user-126@example.invalid	2023-01-01 00:00:00-05		t
23	user-146@example.invalid	2023-01-01 00:00:00-05		t
24	user-192@example.invalid	2024-01-01 00:00:00-05		t
\.


--
-- Data for Name: Currency; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Currency" (id, id_language, name, unit) FROM stdin;
1	1	Aruban florin	AWG
1	2	Florín arubeño	AWG
1	3	Florim arubano	AWG
3	1	Bahamian dollar	BSD
3	2	Dólar bahameño	BSD
3	3	Dólar baamiano	BSD
4	1	Barbadian dollar	BBD
4	2	Dólar barbadense	BBD
4	3	Dólar barbadense	BBD
5	1	Bermudian dollar	BMD
5	2	Dólar bermudeño	BMD
5	3	Dólar bermudense	BMD
6	1	Belize dollar	BZD
6	2	Dólar beliceño	BZD
6	3	Dólar de Belize	BZD
7	1	Bolivian boliviano	BOB
7	2	Boliviano	BOB
7	3	Boliviano	BOB
8	1	Brazilian real	BRL
8	2	Real brasileño	BRL
8	3	Real	BRL
9	1	Canadian dollar	CAD
9	2	Dólar canadiense	CAD
9	3	Dólar canadense	CAD
10	1	Cayman Islands dollar	KYD
10	2	Dólar de las Islas Caimán	KYD
10	3	Dólar das Ilhas Cayman	KYD
11	1	Chilean peso	CLP
11	2	Peso chileno	CLP
11	3	Peso chileno	CLP
12	1	Colombian peso	COP
12	2	Peso colombiano	COP
12	3	Peso colombiano	COP
13	1	Costa Rican colón	CRC
13	2	Colón costarricense	CRC
13	3	Colón costa-riquenho	CRC
14	1	Cuban peso	CUP
14	2	Peso cubano	CUP
14	3	Peso cubano	CUP
15	1	Danish krone	DKK
15	2	Corona danesa	DKK
15	3	Coroa dinamarquesa	DKK
16	1	Dominican peso	DOP
16	2	Peso dominicano	DOP
16	3	Peso dominicano	DOP
17	1	Eastern Caribbean dollar	XCD
17	2	Dólar del Caribe Oriental	XCD
17	3	Dólar do Caribe Oriental	XCD
18	1	Euro	EUR
18	2	Euro	EUR
18	3	Euro	EUR
19	1	Falkland Islands pound	FKP
19	2	Libra malvinense	FKP
19	3	Libra das Ilhas Malvinas	FKP
20	1	Guatemalan quetzal	GTQ
20	2	Quetzal	GTQ
20	3	Quetzal	GTQ
21	1	Guyanese dollar	GYD
21	2	Dólar guyanés	GYD
21	3	Dólar da Guiana	GYD
22	1	Haitian gourde	HTG
22	2	Gourde	HTG
22	3	Gourde	HTG
23	1	Honduran lempira	HNL
23	2	Lempira	HNL
23	3	Lempira	HNL
24	1	Jamaican dollar	JMD
24	2	Dólar jamaiquino	JMD
24	3	Dólar jamaicano	JMD
25	1	Mexican peso	MXN
25	2	Peso mexicano	MXN
25	3	Peso mexicano	MXN
26	1	Netherlands Antillean guilder	ANG
26	2	Florín antillano neerlandés	ANG
26	3	Florim das Antilhas Neerlandesas	ANG
27	1	Nicaraguan córdoba	NIO
27	2	Córdoba	NIO
27	3	Córdoba	NIO
28	1	Panamanian balboa	PAB
28	2	Balboa	PAB
28	3	Balboa	PAB
29	1	Paraguayan guaraní	PYG
29	2	Guaraní	PYG
29	3	Guarani	PYG
30	1	Peruvian sol	PEN
30	2	Sol	PEN
30	3	Sol	PEN
31	1	Surinamese dollar	SRD
31	2	Dólar surinamés	SRD
31	3	Dólar do Suriname	SRD
32	1	Trinidad and Tobago dollar	TTD
32	2	Dólar trinitense	TTD
32	3	Dólar de Trindade e Tobago	TTD
33	1	Pound	GBP
33	2	Libra esterlina	GBP
33	3	Libra esterlina	GBP
34	1	United States dollar	USD
34	2	Dólar estadounidense	USD
34	3	Dólar dos Estados Unidos	USD
35	1	Uruguayan peso	UYU
35	2	Peso uruguayo	UYU
35	3	Peso uruguaio	UYU
36	1	Venezuelan bolívar	VES
36	2	Bolívar	VES
36	3	Bolívar venezuelano	VES
2	1	Argentine peso	ARS
2	2	Peso argentino	ARS
2	3	Peso argentino	ARS
\.


--
-- Data for Name: DocumentaryEvidence; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."DocumentaryEvidence" (id, id_transformation_process, evidence_url, url_description, publishing_year) FROM stdin;
15	2	https://jsre.jkuat.ac.ke/index.php/jsre/article/view/9	Nyandiga, G. O., Siagi, Z. O., & Makokha, A. B. (2014). Modeling of a Still Reactor Banana Peels Fermentation: Waste to Energy Approach. JOURNAL OF SUSTAINABLE RESEARCH IN ENGINEERING, 1(2), 1-10.	2014
16	2	https://www.sciencedirect.com/science/article/pii/S2405882316300060	Gebregergs, A., Gebresemati, M., & Sahu, O. (2016). Industrial ethanol from banana peels for developing countries: Response surface methodology. Pacific Science Review A: Natural Science and Engineering, 18(1), 22-29.	2016
17	2	https://www.researchgate.net/profile/Adebayo-Osesusi/publication/322676154_production_of_bioethanol_from_agrowaste_biomass_using_Saccharomyces_cerevisiae/links/5aaaaa3e45851517881b4197/production-of-bioethanol-from-agrowaste-biomass-using-Saccharomyces-cerevisiae.pdf	Osesusi, A. O., Edward, C. O., & Ogunniran, A. O. Production Of Bioethanol From Agrowaste Biomass Using Saccharomyces Cerevisae.	2017
18	2	https://go.gale.com/ps/i.do?id=GALE%7CA481650458&sid=googleScholar&v=2.1&it=r&linkaccess=abs&issn=09737510&p=AONE&sw=w	Dalawai, N. H., Kumar, K. H., Kumar, H. M., Krupa, K. N., Hampanna, V., Chethan, K. L., & Raghavendra, S. (2015). Screening of efficient ethanol tolerant yeast strain for production of bio-ethanol. Journal of Pure and Applied Microbiology, 9(4), 3213-3218.	2015
19	2	https://www.thaiscience.info/Journals/Article/SONG/10984782.pdf	Chongkhong, S. (2017). Response surface optimization of ethanol production from banana peels by organic acid hydrolysis and fermentation. Songklanakarin Journal of Science & Technology, 39(2).	2017
20	2	https://www.academia.edu/download/38539690/Bio-ethanol_Production_from_Lignocellulosic_Banana.pdf	Meena, R. K., Sahu, R., Shukla, P., & Thakur, S. (2015). Bioethanol production from lignocellulosic banana waste using co-culture techniques. Current Trends in Biotechnology and Pharmacy, 9(3), 259-265.	2015
21	2	https://www.academia.edu/download/61758315/10.TRENDS_IN_BIOSCIENCES_7-1-JANUAURY-201420200112-87541-106p4q0.pdf#page=29	Singh, A. R. P., Singh, A. K., Charan, A. I., & Charan, A. A. (2014). Production of Bioethanol by Banana and Orange peel using Sacchromyces cerevisiae. Biosciences, 904.	2014
22	2	https://www.researchgate.net/profile/Yashab-Kumar/publication/307175371_Bio-Ethanol_Production_from_Banana_peel_by_Simultaneous_Saccharification_and_Fermentation_Process_using_cocultures_Aspergillus_niger_and_Saccharomyces_cerevisiae/links/57dcf44b08ae5292a37c902b/Bio-Ethanol-Production-from-Banana-peel-by-Simultaneous-Saccharification-and-Fermentation-Process-using-cocultures-Aspergillus-niger-and-Saccharomyces-cerevisiae.pdf	Benjamin, C., Singh, P. K., Dipuraj, P. S., Singh, A., Rath, S., Kumar, Y., ... & Peter, J. (2014). Bio-ethanol production from banana peel by simultaneous saccharification and fermentation process using cocultures Aspergillus niger and Saccharomyces cerevisiae. International Journal of Current Microbiology and Applied Sciences, 3(5), 84-96.	2014
25	2	http://nopr.niscpr.res.in/bitstream/123456789/2735/1/IJBT%207%281%29%2083-88.pdf	Manikandan, K., Saravanan, V., & Viruthagiri, T. (2008). Kinetics studies on ethanol production from banana peel waste using mutant strain of Saccharomyces cerevisiae.	2008
26	2	https://www.ajol.info/index.php/ajb/article/view/59424	Brooks, A. A. (2008). Ethanol production potential of local yeast strains isolated from ripe banana peels. African journal of Biotechnology, 7(20).	2008
28	3	https://jsre.jkuat.ac.ke/index.php/jsre/article/view/9	Nyandiga, G. O., Siagi, Z. O. y Makokha, A.B. (2014). Modelado de la fermentación de cáscaras de plátano en un reactor inmóvil: enfoque de conversión de residuos en energía. REVISTA DE INVESTIGACIÓN SOSTENIBLE EN INGENIERÍA, 1 (2), 1-10.	2014
29	3	https://www.sciencedirect.com/science/article/pii/S2405882316300060	Gebregergs, A., Gebresemati, M. y Sahu, O. (2016). Etanol industrial a partir de cáscaras de plátano para países en desarrollo: metodología de superficie de respuesta. Pacific Science Review A: Ciencias naturales e ingeniería, 18 (1), 22-29.	2016
30	3	https://www.researchgate.net/profile/Adebayo-Osesusi/publication/322676154_production_of_bioethanol_from_agrowaste_biomass_using_Saccharomyces_cerevisiae/links/5aaaaa3e45851517881b4197/production-of-bioethanol-from-agrowaste-biomass-using-Saccharomyces-cerevisiae.pdf	Osesusi, A. O., Edward, C. O. y Ogunniran, A. O. Producción de bioetanol a partir de biomasa de residuos agrícolas utilizando Saccharomyces cerevisae.	2017
31	3	https://go.gale.com/ps/i.do?id=GALE%7CA481650458&sid=googleScholar&v=2.1&it=r&linkaccess=abs&issn=09737510&p=AONE&sw=w	Dalawai, N. H., Kumar, K. H., Kumar, H. M., Krupa, K. N., Hampanna, V., Chethan, K. L. y Raghavendra, S. (2015). Detección de una cepa de levadura tolerante al etanol eficiente para la producción de bioetanol. Revista de microbiología pura y aplicada, 9 (4), 3213-3218.	2015
32	3	https://www.thaiscience.info/Journals/Article/SONG/10984782.pdf	Chongkhong, S. (2017). Optimización de la superficie de respuesta de la producción de etanol a partir de cáscaras de plátano mediante hidrólisis y fermentación de ácidos orgánicos. Revista de ciencia y tecnología Songklanakarin, 39 (2).	2017
33	3	https://www.academia.edu/download/38539690/Bio-ethanol_Production_from_Lignocellulosic_Banana.pdf	Meena, R.K., Sahu, R., Shukla, P. y Thakur, S. (2015). Producción de bioetanol a partir de residuos lignocelulósicos de banano mediante técnicas de cocultivo. Tendencias actuales en biotecnología y farmacia, 9 (3), 259-265.	2015
34	3	https://www.academia.edu/download/61758315/10.TRENDS_IN_BIOSCIENCES_7-1-JANUAURY-201420200112-87541-106p4q0.pdf#page=29	Singh, A. R. P., Singh, A. K., Charan, A. I. y Charan, A. A. (2014). Producción de bioetanol a partir de cáscaras de plátano y naranja utilizando Sacchromyces cerevisiae. Biociencias, 904.	2014
35	3	https://www.researchgate.net/profile/Yashab-Kumar/publication/307175371_Bio-Ethanol_Production_from_Banana_peel_by_Simultaneous_Saccharification_and_Fermentation_Process_using_cocultures_Aspergillus_niger_and_Saccharomyces_cerevisiae/links/57dcf44b08ae5292a37c902b/Bio-Ethanol-Production-from-Banana-peel-by-Simultaneous-Saccharification-and-Fermentation-Process-using-cocultures-Aspergillus-niger-and-Saccharomyces-cerevisiae.pdf	Benjamin, C., Singh, P. K., Dipuraj, P. S., Singh, A., Rath, S., Kumar, Y.,... y Peter, J. (2014). Producción de bioetanol a partir de cáscara de plátano mediante procesos simultáneos de sacarificación y fermentación utilizando las coculturas Aspergillus niger y Saccharomyces cerevisiae. Revista internacional de microbiología y ciencias aplicadas actuales, 3 (5), 84-96.	2014
38	3	http://nopr.niscpr.res.in/bitstream/123456789/2735/1/IJBT%207%281%29%2083-88.pdf	Manikandan, K., Saravanan, V. y Viruthagiri, T. (2008). Estudios cinéticos sobre la producción de etanol a partir de residuos de cáscara de plátano utilizando una cepa mutante de Saccharomyces cerevisiae.	2008
39	3	https://www.ajol.info/index.php/ajb/article/view/59424	Brooks, A.A. (2008). Potencial de producción de etanol de cepas de levadura locales aisladas de cáscaras de banano maduras. Revista africana de biotecnología, 7 (20).	2008
41	4	https://jsre.jkuat.ac.ke/index.php/jsre/article/view/9	Nyandiga, G. O., Siagi, Z. O. e Makokha, A. B. (2014). Modelagem de um reator sem gás: fermentação de cascas de banana: abordagem de resíduos em energia. REVISTA DE PESQUISA SUSTENTÁVEL EM ENGENHARIA, 1 (2), 1-10.	2014
42	4	https://www.sciencedirect.com/science/article/pii/S2405882316300060	Gebregergs, A., Gebresemati, M. e Sahu, O. (2016). Etanol industrial de cascas de banana para países em desenvolvimento: metodologia de superfície de resposta. Pacific Science Review A: Ciências Naturais e Engenharia, 18 (1), 22-29.	2016
43	4	https://www.researchgate.net/profile/Adebayo-Osesusi/publication/322676154_production_of_bioethanol_from_agrowaste_biomass_using_Saccharomyces_cerevisiae/links/5aaaaa3e45851517881b4197/production-of-bioethanol-from-agrowaste-biomass-using-Saccharomyces-cerevisiae.pdf	Osesusi, A. O., Edward, C. O., & Ogunniran, A. O. Produção de bioetanol a partir de biomassa de agroresíduos usando Saccharomyces Cerevisae.	2017
44	4	https://go.gale.com/ps/i.do?id=GALE%7CA481650458&sid=googleScholar&v=2.1&it=r&linkaccess=abs&issn=09737510&p=AONE&sw=w	Dalawai, N. H., Kumar, K. H., Kumar, H. M., Krupa, K. N., Hampanna, V., Chethan, K. L. e Raghavendra, S. (2015). Triagem de cepa de levedura eficiente tolerante ao etanol para produção de bioetanol. Jornal de Microbiologia Pura e Aplicada, 9 (4), 3213-3218.	2015
45	4	https://www.thaiscience.info/Journals/Article/SONG/10984782.pdf	Chongkhong, S. (2017). Otimização da superfície de resposta da produção de etanol a partir de cascas de banana por hidrólise e fermentação de ácidos orgânicos. Jornal de Ciência e Tecnologia Songklanakarin, 39 (2).	2017
46	4	https://www.academia.edu/download/38539690/Bio-ethanol_Production_from_Lignocellulosic_Banana.pdf	Meena, R.K., Sahu, R., Shukla, P. e Thakur, S. (2015). Produção de bioetanol a partir de resíduos de banana lignocelulósica usando técnicas de co-cultura. Tendências atuais em biotecnologia e farmácia, 9 (3), 259-265.	2015
47	4	https://www.academia.edu/download/61758315/10.TRENDS_IN_BIOSCIENCES_7-1-JANUAURY-201420200112-87541-106p4q0.pdf#page=29	Singh, A. R. P., Singh, A. K., Charan, A. I. e Charan, A. A. (2014). Produção de bioetanol por casca de banana e laranja usando Sacchromyces cerevisiae. Biociências, 904.	2014
48	4	https://www.researchgate.net/profile/Yashab-Kumar/publication/307175371_Bio-Ethanol_Production_from_Banana_peel_by_Simultaneous_Saccharification_and_Fermentation_Process_using_cocultures_Aspergillus_niger_and_Saccharomyces_cerevisiae/links/57dcf44b08ae5292a37c902b/Bio-Ethanol-Production-from-Banana-peel-by-Simultaneous-Saccharification-and-Fermentation-Process-using-cocultures-Aspergillus-niger-and-Saccharomyces-cerevisiae.pdf	Benjamin, C., Singh, P. K., Dipuraj, P. S., Singh, A., Rath, S., Kumar, Y.,... e Peter, J. (2014). Produção de bioetanol a partir da casca de banana por processo simultâneo de sacarificação e fermentação usando coculturas Aspergillus niger e Saccharomyces cerevisiae. Jornal Internacional de Microbiologia Atual e Ciências Aplicadas, 3 (5), 84-96.	2014
51	4	http://nopr.niscpr.res.in/bitstream/123456789/2735/1/IJBT%207%281%29%2083-88.pdf	Manikandan, K., Saravanan, V. e Viruthagiri, T. (2008). Estudos cinéticos da produção de etanol a partir de resíduos de casca de banana usando cepa mutante de Saccharomyces cerevisiae.	2008
52	4	https://www.ajol.info/index.php/ajb/article/view/59424	Brooks, A.A. (2008). Potencial de produção de etanol de cepas locais de leveduras isoladas de cascas de banana maduras. Jornal africano de Biotecnologia, 7 (20).	2008
64	8	https://doi.org/10.1016/j.indcrop.2021.114219	Hydrothermal carbonization of oat husk/pine sawdust mixtures to create biofuel pellets for household heating stoves.	2021
65	8	https://doi.org/10.1016/j.biombioe.2021.106153	Hydrothermal carbonization of rapeseed meal/pine sawdust mixtures to create biofuel pellets for household heating stoves.	2021
66	9	https://doi.org/10.1016/j.indcrop.2021.114219	Carbonización hidrotérmica de mezclas de cáscara de avena y aserrín de pino para crear gránulos de biocombustible para estufas de calefacción domésticas.	2021
67	9	https://doi.org/10.1016/j.biombioe.2021.106153	Carbonización hidrotérmica de mezclas de harina de colza y aserrín de pino para crear gránulos de biocombustible para estufas de calefacción domésticas.	2021
68	10	https://doi.org/10.1016/j.indcrop.2021.114219	Carbonização hidrotérmica de misturas de casca de aveia/serragem de pinho para criar pellets de biocombustível para fogões de aquecimento doméstico.	2021
69	10	https://doi.org/10.1016/j.biombioe.2021.106153	Carbonização hidrotérmica de misturas de farinha de colza/serragem de pinho para criar pellets de biocombustível para fogões de aquecimento doméstico.	2021
70	11	https://www.academia.edu/download/51486590/composicion_quimica_d_la_semilla_de_aguacate.pdf	Bressani, R., Rodas, B., & Ruíz, A. (2006). La composición química, capacidad oxidativa y valor nutritivo de la semilla de aguacate. Universidad del Valle Guatemala.	2006
73	11	https://www.ingentaconnect.com/content/ben/cpd/2013/00000019/00000034/art00007	Dabas, D., M Shegog, R., R Ziegler, G., & D Lambert, J. (2013). Avocado (Persea americana) seed as a source of bioactive phytochemicals. Current pharmaceutical design, 19(34), 6133-6140.	2013
75	11	https://www.academia.edu/download/58336280/Polyphenols-as-Colorants-AFTNSOJ-SE-2-101.pdf	Dabas, D. (2016). Polyphenols as colorants. Adv. Food Technol. Nutr. Sci. Open J, S1-S6.	2016
76	11	https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0192577	Tremocoldi, M. A., Rosalen, P. L., Franchin, M., Daiuto, R., Augusto, J., Massarioli, P., … Alencar, S. M. De. (2018). Exploration of avocado by-products as natural sources of\nbioactive compounds, 1–12.	2018
77	11	https://repositorio.usfq.edu.ec/bitstream/23000/9614/1/131784.pdf	Bachelor Thesis: Heredia Silva, David Sebastián\n"Estudio de prefactibilidad de una planta de producción de un\ncolorante natural extraído de la semilla de aguacate para un\nalimento funcional."	2020
78	12	https://www.academia.edu/download/51486590/composicion_quimica_d_la_semilla_de_aguacate.pdf	Bressani, R., Rodas, B. y Ruíz, A. (2006). La composición química, la capacidad oxidativa y el valor nutritivo de la semilla de aguacate. Universidad del Valle de Guatemala.	2006
81	12	https://www.ingentaconnect.com/content/ben/cpd/2013/00000019/00000034/art00007	Dabas, D., Shegog, R., Ziegler, G. y D Lambert, J. (2013). La semilla de aguacate (Persea americana) como fuente de fitoquímicos bioactivos. Diseño farmacéutico actual, 19 (34), 6133-6140.	2013
83	12	https://www.academia.edu/download/58336280/Polyphenols-as-Colorants-AFTNSOJ-SE-2-101.pdf	Dabas, D. (2016). Polifenoles como colorantes. Tecnología alimentaria avanzada Nuez. Ciencia. Abre J, S1-S6.	2016
84	12	https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0192577	Tremocoldi, M. A., Rosalen, P. L., Franchin, M., Daiuto, R., Augusto, J., Massarioli, P.,... Alencar, S.M.De. (2018). Exploración de los subproductos del aguacate como fuentes naturales de\ncompuestos bioactivos, 1—12.	2018
85	12	https://repositorio.usfq.edu.ec/bitstream/23000/9614/1/131784.pdf	Tesis de Licenciatura: Heredia Silva, David Sebastián\n«Estudio de prefactibilidad de una planta de producción de un\ncolorante natural extraído de la semilla de aguacate para un\nalimento funcional.»	2020
86	13	https://www.academia.edu/download/51486590/composicion_quimica_d_la_semilla_de_aguacate.pdf	Bressani, R., Rodas, B., & Ruíz, A. (2006). A composição química, capacidade oxidativa e valor nutritivo da semente de aguacate. Universidade do Vale da Guatemala.	2006
89	13	https://www.ingentaconnect.com/content/ben/cpd/2013/00000019/00000034/art00007	Dabas, D. M, Shegog, R., Ziegler, G. e D Lambert, J. (2013). Semente de abacate (Persea americana) como fonte de fitoquímicos bioativos. Projeto farmacêutico atual, 19 (34), 6133-6140.	2013
91	13	https://www.academia.edu/download/58336280/Polyphenols-as-Colorants-AFTNSOJ-SE-2-101.pdf	Dabas, D. (2016). Polifenóis como corantes. Tecnologia Avançada de Alimentos Nutr. Sci. Abra J, S1-S6.	2016
92	13	https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0192577	Tremocoldi, M. A., Rosalen, P. L., Franchin, M., Daiuto, R., Augusto, J., Massarioli, P.,... Alencar, S. M. De. (2018). Exploração de subprodutos do abacate como fontes naturais de\ncompostos bioativos, 1—12.	2018
93	13	https://repositorio.usfq.edu.ec/bitstream/23000/9614/1/131784.pdf	Tese de bacharelado: Heredia Silva, David Sebastián\n“Estudo de prefactibilidade de uma planta de produção de um\ncorante natural extraído da semente de aguacate para um\nalimento funcional.”	2020
94	14	https://www.tandfonline.com/doi/full/10.1080/19397038.2020.1862350?tab=permissions&scroll=top	Link of an article published in The International Journal of Sustainable Engineering from Taylor & Francis	2020
95	15	https://www.tandfonline.com/doi/full/10.1080/19397038.2020.1862350?tab=permissions&scroll=top	Enlace de un artículo publicado en The International Journal of Sustainable Engineering de Taylor & Francis	2020
96	16	https://www.tandfonline.com/doi/full/10.1080/19397038.2020.1862350?tab=permissions&scroll=top	Link de um artigo publicado no The International Journal of Sustainable Engineering da Taylor & Francis	2020
97	18	https://repositorio.ucp.pt/handle/10400.14/25960	This study evaluated the potential of pineapple peel as a source of cellulose nanocrystals. The peels were purified and bleached to remove pigments, lipids, and hemicellulose.	2018
98	19	https://repositorio.ucp.pt/handle/10400.14/25960	Este estudio evaluó el potencial de la cáscara de piña como fuente de nanocristales de celulosa. Las exfoliaciones se purificaron y blanquearon para eliminar los pigmentos, los lípidos y la hemicelulosa.	2018
99	20	https://repositorio.ucp.pt/handle/10400.14/25960	Este estudo avaliou o potencial da casca de abacaxi como fonte de nanocristais de celulose. As cascas foram purificadas e branqueadas para remover pigmentos, lipídios e hemicelulose.	2018
100	21	https://doi.org/10.1007/s13399-021-01854-7	Published paper: Biomass Conv. Bioref. (Springer)	2022
101	21	http://repositorio.usfq.edu.ec/handle/23000/11104	USFQ repository	2020
102	22	https://doi.org/10.1007/s13399-021-01854-7	Artículo publicado: Biomass Conv. Bioref. (Saltador)	2022
103	22	http://repositorio.usfq.edu.ec/handle/23000/11104	Repositorio USFQ	2020
104	23	https://doi.org/10.1007/s13399-021-01854-7	Artigo publicado: Biomass Conv. Bioref. (Pulverizador)	2022
105	23	http://repositorio.usfq.edu.ec/handle/23000/11104	Repositório USFQ	2020
106	24	https://doi.org/10.1007/s13399-021-01854-7	Experimental oxidation of biomass residues, showing important Yields into the production of formic and acetic acid	2021
107	24	http://repositorio.usfq.edu.ec/handle/23000/11104	USFQ repository	2019
108	25	https://doi.org/10.1007/s13399-021-01854-7	Oxidación experimental de residuos de biomasa, que muestra importantes rendimientos en la producción de ácido fórmico y acético	2021
109	25	http://repositorio.usfq.edu.ec/handle/23000/11104	Repositorio USFQ	2019
110	26	https://doi.org/10.1007/s13399-021-01854-7	Oxidação experimental de resíduos de biomassa, mostrando importantes rendimentos na produção de ácido fórmico e acético	2021
111	26	http://repositorio.usfq.edu.ec/handle/23000/11104	Repositório USFQ	2019
112	27	https://doi.org/10.1038/s41598-021-90903-2	Bar-Shai, N., Sharabani-Yosef, O., Zollmann, M. et al. Seaweed cellulose scaffolds derived from green macroalgae for tissue engineering. Sci Rep 11, 11843 (2021). https://doi.org/10.1038/s41598-021-90903-2	2021
113	28	https://doi.org/10.1038/s41598-021-90903-2	Bar-Shai, N., Sharabani-Yosef, O., Zollmann, M. y col. Andamios de celulosa de algas marinas derivados de macroalgas verdes para la ingeniería de tejidos. Sci Rep 11, 11843 (2021). https://doi.org/10.1038/s41598-021-90903-2	2021
114	29	https://doi.org/10.1038/s41598-021-90903-2	Bar-Shai, N., Sharabani-Yosef, O., Zollmann, M. et al. Andaimes de celulose de algas marinhas derivados de macroalgas verdes para engenharia de tecidos. Sci Rep 11, 11843 (2021). https://doi.org/10.1038/s41598-021-90903-2	2021
139	33	https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126	protocolo://servidor:puerto/directorio/pagina \nJournal PlusOne/original article/id=10.1371/30	2024
140	34	https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126	protocolo: //servidor:puerto/directorio/page \nRevista plusone/Artículo original/id=10.1371/30	2024
141	35	https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126	protocolo: //servidor:puerto/diretório/página \nRevista PlusOne/Artigo original/id=10.1371/30	2024
142	36	https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue	https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue	2023
143	37	https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue	https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue	2023
144	38	https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue	https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue	2023
145	39	https://uknowledge.uky.edu/igc/24/2-2/19/	Araya, H. G.; Gebrekristos, S. G.; and Oliver, W. V., "Effects of Banana Peels on Chicken Weight Gain and Egg Production in the Urban and Peri-Urban Areas of Aksum City, Ethiopia" (2022). IGC Proceedings (1993-2023). 19.\nhttps://uknowledge.uky.edu/igc/24/2-2/19	2022
146	40	https://uknowledge.uky.edu/igc/24/2-2/19/	Araya, H. G.; Gebrekristos, S. G.; y Oliver, W. V., «Efectos de las cáscaras de plátano en el aumento de peso de los pollos y la producción de huevos en las áreas urbanas y periurbanas de la ciudad de Aksum, Etiopía» (2022). Actas de la CIG (1993-2023). 19.\nhttps://uknowledge.uky.edu/igc/24/2-2/19	2022
147	41	https://uknowledge.uky.edu/igc/24/2-2/19/	Araya, H. G.; Gebrekristos, S. G.; e Oliver, W. V., “Efeitos das cascas de banana no ganho de peso da galinha e na produção de ovos nas áreas urbanas e periurbanas da cidade de Aksum, Etiópia” (2022). Procedimentos do IGC (1993-2023). 19.\nhttps://uknowledge.uky.edu/igc/24/2-2/19	2022
148	42	https://pmc.ncbi.nlm.nih.gov/articles/PMC5774910/	Paper "Effect of Miracle Fruit (Synsepalum dulcificum) Seed Oil (MFSO®) on the Measurable Improvement of Hair Breakage in Women with Damaged Hair" published in the Journal of Clinical and Aesthetic Dermatology shows the effectiveness in hair improvement (Del Campo et al. 2017) and cite that supercritial extraction method proposed by Del Valle & De la Fuente (2006) was used.	2017
149	42	https://www.tandfonline.com/doi/abs/10.1080/10408390500526514	Paper "Supercritical CO2 Extraction of Oilseeds: Review of Kinetic and Equilibrium Models" describes Mass transfer models on supercritical carbon dioxide (SC-CO 2 ) extraction of vegetable oils that may facilitate the scale-up of laboratory data for industrial design purposes.	2006
150	43	https://pmc.ncbi.nlm.nih.gov/articles/PMC5774910/	El artículo «Efecto del aceite de semilla de fruta milagrosa (Synsepalum dulcificum) (MFSO®) en la mejora mensurable de la rotura del cabello en mujeres con cabello dañado» publicado en el Journal of Clinical and Aesthetic Dermatology muestra la eficacia en la mejora del cabello (Del Campo et al. 2017) y cita que se utilizó el método de extracción supercrítica propuesto por Del Valle y De la Fuente (2006).	2017
151	43	https://www.tandfonline.com/doi/abs/10.1080/10408390500526514	El documento «Extracción supercrítica de semillas oleaginosas con CO2: revisión de los modelos cinéticos y de equilibrio» describe los modelos de transferencia de masa en la extracción de aceites vegetales con dióxido de carbono supercrítico (SC-CO 2) que pueden facilitar la ampliación de los datos de laboratorio con fines de diseño industrial.	2006
152	44	https://pmc.ncbi.nlm.nih.gov/articles/PMC5774910/	O artigo “Efeito do óleo de semente de frutas milagrosas (Synsepalum dulcificum) (MFSO®) na melhoria mensurável da quebra do cabelo em mulheres com cabelos danificados” publicado no Journal of Clinical and Aesthetic Dermatology mostra a eficácia na melhoria do cabelo (Del Campo et al. 2017) e cita que o método de extração supercrítica proposto por Del Valle & De la Fuente (2006) foi usado.	2017
153	44	https://www.tandfonline.com/doi/abs/10.1080/10408390500526514	O artigo “Extração supercrítica de CO2 de sementes oleaginosas: revisão de modelos cinéticos e de equilíbrio” descreve modelos de transferência de massa na extração de óleos vegetais com dióxido de carbono supercrítico (SC-CO 2) que podem facilitar a ampliação de dados de laboratório para fins de design industrial.	2006
154	54	https://www.researchgate.net/publication/303573001_Isolation_of_proteins_from_sacha_inchi_Plukenetia_volubilis_L_in_presence_of_water_and_salt	This study details protein isolation from sacha inchi using isoelectric precipitation with water and salt, focusing on yield and protein electrophoretic profile.	2016
155	54	https://www.sciencedirect.com/science/article/pii/S1350417725000112	Compares mechanical pressing and solvent extraction for degreasing Andean lupin, enriching protein content up to 55%. Mechanical pressing is more sustainable, achieving nearly 66% oil extraction. This matches the mechanical pressing step in our process, providing data on protein enhancement.	2020
156	54	https://www.sciencedirect.com/science/article/abs/pii/S0268005X20317355	This study reviews and compares various lupin protein isolation techniques and examines how each method impacts the protein’s yield, chemical composition, and functional properties such as solubility, water-holding capacity, emulsification, gelling, and viscosity. It highlights the need for improved, scalable extraction methods to enhance the use of lupin protein in food applications.	2020
157	54	https://www.sciencedirect.com/science/article/abs/pii/S0308814621007640	This study evaluates how adding ultrasonicated and traditionally debittered lupin flour (0–20%) and resistant starch type 4 (RS4, 0–10%) affects pasta’s nutritional and functional qualities. It finds that using 15% ultrasonicated lupin flour with 5–10% RS4 improves protein, fiber, and mineral content, while maintaining acceptable cooking and sensory properties and reducing the glycemic index.	2024
158	54	https://www.sciencedirect.com/science/article/pii/S2772502224001550	This study compares conventional alkaline extraction and ultrasound-assisted extraction (optimized via response surface methodology) for recovering proteins from sacha inchi cake. While both methods yielded high protein content (∼77% for conventional, ∼72% for ultrasound), the ultrasound method produced protein with distinct structural and physicochemical properties, such as smaller particle size, higher surface area, and altered secondary structure. These findings support the development of optimized, functional sacha inchi protein ingredients for future food applications.	2024
159	54	https://www.researchgate.net/publication/379510805_Alkaline_Extraction_of_Protein_from_Sacha_Inchi_Oil_Press-cake_Effect_of_pH_Temperature_and_Extraction_Time	This study explores the valorization of sacha inchi oil press cake a protein-rich by product by optimizing alkaline extraction conditions. The highest protein recovery (83.57%) was achieved at pH 12, 60 °C, and 30 minutes. Findings confirm that sacha inchi press-cake is a valuable protein source and that conventional alkaline extraction is an effective method for its recovery.	2024
160	54	https://www.researchgate.net/publication/371709074_Isolation_and_Characterization_of_Protein_Fractions_for_Valorization_of_Sacha_Inchi_Oil_Press-Cake	This study investigates different extraction conditions to obtain protein fractions from sacha inchi oil press-cake, aiming to enhance its valorization within a circular economy model. Extraction at pH 11 without salt yielded the highest protein recovery and functional performance. The resulting protein fractions showed strong oil absorption, foaming, solubility, and emulsifying properties, with structure function relationships confirmed by correlation analysis. Findings support the use of sacha inchi press-cake as a valuable protein source for sustainable food applications.	2023
82	12	https://onlinelibrary.wiley.com/doi/abs/10.1111/j.1750-3841.2011.02415.x	Dabas, D., Elias, R.J., Lambert, J.D., y Ziegler, G. R. (2011). Un extracto de semilla de aguacate coloreado como posible colorante natural. Revista de ciencia de los alimentos, 76 (9), C1335-C1341.	2011
161	55	https://www.researchgate.net/publication/303573001_Isolation_of_proteins_from_sacha_inchi_Plukenetia_volubilis_L_in_presence_of_water_and_salt	Este estudio detalla el aislamiento de proteínas del sacha inchi mediante precipitación isoeléctrica con agua y sal, centrándose en el rendimiento y el perfil electroforético de las proteínas.	2016
162	55	https://www.sciencedirect.com/science/article/pii/S1350417725000112	Compara el prensado mecánico y la extracción con solventes para desengrasar el altramuz andino, lo que enriquece el contenido de proteína hasta en un 55%. El prensado mecánico es más sostenible, ya que logra una extracción de aceite de casi el 66%. Esto coincide con el paso de prensado mecánico de nuestro proceso y proporciona datos sobre la mejora de las proteínas.	2020
163	55	https://www.sciencedirect.com/science/article/abs/pii/S0268005X20317355	Este estudio revisa y compara varias técnicas de aislamiento de proteínas de altramuz y examina cómo cada método afecta el rendimiento, la composición química y las propiedades funcionales de la proteína, como la solubilidad, la capacidad de retención de agua, la emulsificación, la gelificación y la viscosidad. Destaca la necesidad de métodos de extracción mejorados y escalables para mejorar el uso de la proteína del altramuz en aplicaciones alimentarias.	2020
164	55	https://www.sciencedirect.com/science/article/abs/pii/S0308814621007640	Este estudio evalúa cómo la adición de harina de altramuz (0-20%) y almidón resistente tipo 4 (RS4, 0-10%) y almidón resistente de tipo 4 (RS4, 0-10%) afecta a las cualidades nutricionales y funcionales de la pasta. Se ha determinado que el uso de un 15% de harina de altramuz sometida a ultrasonidos con un 5 a un 10% de RS4 mejora el contenido de proteínas, fibra y minerales, a la vez que mantiene unas propiedades culinarias y sensoriales aceptables y reduce el índice glucémico.	2024
165	55	https://www.sciencedirect.com/science/article/pii/S2772502224001550	Este estudio compara la extracción alcalina convencional y la extracción asistida por ultrasonido (optimizada mediante la metodología de superficie de respuesta) para recuperar proteínas de la torta de sacha inchi. Si bien ambos métodos arrojaron un alto contenido de proteínas (~ 77% en el caso convencional y ~ 72% en el caso de la ecografía), el método de ultrasonido produjo proteínas con propiedades estructurales y fisicoquímicas distintas, como partículas de menor tamaño, mayor área de superficie y una estructura secundaria alterada. Estos hallazgos respaldan el desarrollo de ingredientes proteicos de sacha inchi funcionales y optimizados para futuras aplicaciones alimentarias.	2024
166	55	https://www.researchgate.net/publication/379510805_Alkaline_Extraction_of_Protein_from_Sacha_Inchi_Oil_Press-cake_Effect_of_pH_Temperature_and_Extraction_Time	Este estudio explora la valorización de la torta prensada de aceite de sacha inchi, un subproducto rico en proteínas, mediante la optimización de las condiciones de extracción alcalina. La mayor recuperación de proteínas (83,57%) se logró a un pH de 12, 60 °C y 30 minutos. Los hallazgos confirman que la torta prensada de sacha inchi es una fuente valiosa de proteínas y que la extracción alcalina convencional es un método eficaz para su recuperación.	2024
167	55	https://www.researchgate.net/publication/371709074_Isolation_and_Characterization_of_Protein_Fractions_for_Valorization_of_Sacha_Inchi_Oil_Press-Cake	Este estudio investiga diferentes condiciones de extracción para obtener fracciones de proteínas de la torta prensada de aceite de sacha inchi, con el objetivo de mejorar su valorización dentro de un modelo de economía circular. La extracción a un pH de 11 sin sal produjo la mayor recuperación de proteínas y rendimiento funcional. Las fracciones proteicas resultantes mostraron fuertes propiedades de absorción de aceite, formación de espuma, solubilidad y emulsificación, y las relaciones entre estructura y función se confirmaron mediante análisis de correlación. Los hallazgos respaldan el uso del bizcocho prensado de sacha inchi como una valiosa fuente de proteínas para aplicaciones alimentarias sostenibles.	2023
168	56	https://www.researchgate.net/publication/303573001_Isolation_of_proteins_from_sacha_inchi_Plukenetia_volubilis_L_in_presence_of_water_and_salt	Este estudo detalha o isolamento de proteínas de sacha inchi usando precipitação isoelétrica com água e sal, com foco no rendimento e no perfil eletroforético da proteína.	2016
169	56	https://www.sciencedirect.com/science/article/pii/S1350417725000112	Compara a prensagem mecânica e a extração por solvente para desengordurar o tremoço andino, enriquecendo o teor de proteína em até 55%. A prensagem mecânica é mais sustentável, alcançando quase 66% de extração de óleo. Isso corresponde à etapa de prensagem mecânica em nosso processo, fornecendo dados sobre o aprimoramento de proteínas.	2020
170	56	https://www.sciencedirect.com/science/article/abs/pii/S0268005X20317355	Este estudo analisa e compara várias técnicas de isolamento de proteínas de tremoço e examina como cada método afeta o rendimento, a composição química e as propriedades funcionais da proteína, como solubilidade, capacidade de retenção de água, emulsificação, gelificação e viscosidade. Ele destaca a necessidade de métodos de extração aprimorados e escaláveis para aprimorar o uso da proteína tremoço em aplicações alimentares.	2020
171	56	https://www.sciencedirect.com/science/article/abs/pii/S0308814621007640	Este estudo avalia como a adição de farinha de tremoço ultrassônica e tradicionalmente desamargada (0— 20%) e amido resistente tipo 4 (RS4, 0— 10%) afeta as qualidades nutricionais e funcionais da massa. Ele descobriu que o uso de 15% de farinha de tremoço ultrassônica com 5— 10% de RS4 melhora o conteúdo de proteínas, fibras e minerais, mantendo propriedades culinárias e sensoriais aceitáveis e reduzindo o índice glicêmico.	2024
172	56	https://www.sciencedirect.com/science/article/pii/S2772502224001550	Este estudo compara a extração alcalina convencional e a extração assistida por ultrassom (otimizada por meio da metodologia de superfície de resposta) para recuperar proteínas do bolo de sacha inchi. Embora ambos os métodos produzissem alto teor de proteína (77% para o convencional e 72% para o ultrassom), o método de ultrassom produziu proteínas com propriedades estruturais e físico-químicas distintas, como tamanho de partícula menor, maior área superficial e estrutura secundária alterada. Essas descobertas apoiam o desenvolvimento de ingredientes de proteína sacha inchi otimizados e funcionais para futuras aplicações em alimentos.	2024
173	56	https://www.researchgate.net/publication/379510805_Alkaline_Extraction_of_Protein_from_Sacha_Inchi_Oil_Press-cake_Effect_of_pH_Temperature_and_Extraction_Time	Este estudo explora a valorização da torta prensada de óleo de sacha inchi, um subproduto rico em proteínas, otimizando as condições de extração alcalina. A maior recuperação proteica (83,57%) foi alcançada em pH 12, 60 °C e 30 minutos. Os resultados confirmam que a torta de sacha inchi é uma valiosa fonte de proteína e que a extração alcalina convencional é um método eficaz para sua recuperação.	2024
174	56	https://www.researchgate.net/publication/371709074_Isolation_and_Characterization_of_Protein_Fractions_for_Valorization_of_Sacha_Inchi_Oil_Press-Cake	Este estudo investiga diferentes condições de extração para obter frações proteicas do bolo prensado de óleo de sacha inchi, com o objetivo de aumentar sua valorização dentro de um modelo de economia circular. A extração em pH 11 sem sal produziu a maior recuperação de proteína e desempenho funcional. As frações proteicas resultantes mostraram fortes propriedades de absorção de óleo, formação de espuma, solubilidade e emulsificação, com relações estrutura-função confirmadas pela análise de correlação. As descobertas apóiam o uso do bolo de sacha inchi como uma fonte de proteína valiosa para aplicações sustentáveis em alimentos.	2023
175	63	https://doi.org/10.1002/ardp.19913240103	Investigation of the Pigments of Pycnoporus sanguineus - Pycnosanguin and New Phenoxazin-3-ones	1991
176	63	https://doi.org/10.53346/wjbpr.2022.3.1.0039	Mycochemical analysis, anti-inflammatory and cytotoxic activities of Pycnoporus sanguineus (L.) Murrill, a medicinal mushroom from Gabon	2022
177	63	https://doi.org/10.1590/1983-21252022v35n201rc	Substrate With Lignocellulosic Residues For Pycnoporus Sanguineus Cultivation	2022
178	63	https://doi.org/10.1007/s00203-024-04213-y	Sawdust-based compost for production of Pycnoporus sanguineus basidiocarps	2024
179	64	https://doi.org/10.1002/ardp.19913240103	Investigation of the Pigments of Pycnoporus sanguineus - Pycnosanguin and New Phenoxazin-3-ones	1991
180	64	https://doi.org/10.53346/wjbpr.2022.3.1.0039	Mycochemical analysis, anti-inflammatory and cytotoxic activities of Pycnoporus sanguineus (L.) Murrill, a medicinal mushroom from Gabon	2022
181	64	https://doi.org/10.1590/1983-21252022v35n201rc	Substrate With Lignocellulosic Residues For Pycnoporus Sanguineus Cultivation	2022
182	64	https://doi.org/10.1007/s00203-024-04213-y	Sawdust-based compost for production of Pycnoporus sanguineus basidiocarps	2024
183	65	https://doi.org/10.1002/ardp.19913240103	Investigação dos pigmentos de Pycnoporus sanguineus - Pycnosanguin e novas fenoxazina-3-onas	1991
184	65	https://doi.org/10.53346/wjbpr.2022.3.1.0039	Análise micoquímica, atividades anti-inflamatórias e citotóxicas de Pycnoporus sanguineus (L.) Murrill, um cogumelo medicinal do Gabão	2022
185	65	https://doi.org/10.1590/1983-21252022v35n201rc	Substrato com resíduos lignocelulósicos para cultivo de Pycnoporus Sanguineus	2022
186	65	https://doi.org/10.1007/s00203-024-04213-y	Composto à base de serragem para produção de basidiocarpos de Pycnoporus sanguineus	2024
14	2	https://www.sciencedirect.com/science/article/pii/S0016236117313625	Guerrero, A. B., Ballesteros, I., & Ballesteros, M. (2018). The potential of agricultural banana waste for bioethanol production. Fuel, 213, 176-185.	2016
23	2	https://www.sciencedirect.com/science/article/pii/S0956053X13004996	Gabhane, J., William, S. P., Gadhe, A., Rath, R., Vaidya, A. N., & Wate, S. (2014). Pretreatment of banana agricultural waste for bio-ethanol production: individual and interactive effects of acid and alkali pretreatments with autoclaving, microwave heating and ultrasonication. Waste management, 34(2), 498-503.	2014
24	2	https://www.sciencedirect.com/science/article/pii/S0956053X11000742	Oberoi, H. S., Vadlani, P. V., Saida, L., Bansal, S., & Hughes, J. D. (2011). Ethanol production from banana peels using statistically optimized simultaneous saccharification and fermentation process. Waste management, 31(7), 1576-1584.	2011
27	3	https://www.sciencedirect.com/science/article/pii/S0016236117313625	Guerrero, A. B., Ballesteros, I. y Ballesteros, M. (2018). El potencial de los residuos agrícolas de banano para la producción de bioetanol. Combustible, 213, 176-185.	2016
36	3	https://www.sciencedirect.com/science/article/pii/S0956053X13004996	Gabhane, J., William, S. P., Gadhe, A., Rath, R., Vaidya, A. N. y Wate, S. (2014). Pretratamiento de residuos agrícolas de banano para la producción de bioetanol: efectos individuales e interactivos de los pretratamientos con ácidos y álcalis mediante autoclave, calentamiento por microondas y ultrasonicación. Gestión de residuos, 34 (2), 498-503.	2014
37	3	https://www.sciencedirect.com/science/article/pii/S0956053X11000742	Oberoi, H. S., Vadlani, P. V., Saida, L., Bansal, S. y Hughes, J.D. (2011). Producción de etanol a partir de cáscaras de plátano mediante un proceso simultáneo de sacarificación y fermentación estadísticamente optimizado. Gestión de residuos, 31 (7), 1576-1584.	2011
40	4	https://www.sciencedirect.com/science/article/pii/S0016236117313625	Guerrero, A. B., Ballesteros, I. e Ballesteros, M. (2018). O potencial dos resíduos agrícolas de banana para a produção de bioetanol. Combustível, 213, 176-185.	2016
49	4	https://www.sciencedirect.com/science/article/pii/S0956053X13004996	Gabhane, J., William, S. P., Gadhe, A., Rath, R., Vaidya, A. N., & Wate, S. (2014). Pré-tratamento de resíduos agrícolas de banana para produção de bioetanol: efeitos individuais e interativos de pré-tratamentos ácidos e alcalinos com autoclavagem, aquecimento por micro-ondas e ultrassonização. Gestão de resíduos, 34 (2), 498-503.	2014
50	4	https://www.sciencedirect.com/science/article/pii/S0956053X11000742	Oberoi, H. S., Vadlani, P. V., Saida, L., Bansal, S., & Hughes, JD (2011). Produção de etanol a partir de cascas de banana usando processo simultâneo de sacarificação e fermentação estatisticamente otimizado. Gestão de resíduos, 31 (7), 1576-1584.	2011
71	11	https://www.sciencedirect.com/science/article/pii/S096399690500092X	Coïsson, J. D., Travaglia, F., Piana, G., Capasso, M., & Arlorio, M. (2005). Euterpe oleracea juice as a functional pigment for yogurt. Food Research International, 38(8–9), 893–897.	2005
72	11	https://www.sciencedirect.com/science/article/pii/S0960852417309641	Dávila, J. A., Rosenberg, M., Castro, E., & Cardona, C. A. (2017). A model biorefinery for avocado (Persea americana mill.) processing. Bioresource technology, 243, 17-29.	2017
74	11	https://onlinelibrary.wiley.com/doi/abs/10.1111/j.1750-3841.2011.02415.x	Dabas, D., Elias, R. J., Lambert, J. D., & Ziegler, G. R. (2011). A colored avocado seed extract as a potential natural colorant. Journal of food science, 76(9), C1335-C1341.	2011
79	12	https://www.sciencedirect.com/science/article/pii/S096399690500092X	Coisson, J.D., Travaglia, F., Piana, G., Capasso, M. y Arlorio, M. (2005). El jugo de Euterpe oleracea como pigmento funcional para el yogur. Food Research International, 38 (8—9), 893—897.	2005
80	12	https://www.sciencedirect.com/science/article/pii/S0960852417309641	Dávila, J. A., Rosenberg, M., Castro, E. y Cardona, C. A. (2017). Una biorrefinería modelo para el procesamiento de aguacate (Persea americana mill.). Tecnología de biorecursos, 243, 17-29.	2017
87	13	https://www.sciencedirect.com/science/article/pii/S096399690500092X	Coïsson, J. D., Travaglia, F., Piana, G., Capasso, M. e Arlorio, M. (2005). Suco de Euterpe oleracea como pigmento funcional para iogurte. Food Research International, 38 (8—9), 893—897.	2005
88	13	https://www.sciencedirect.com/science/article/pii/S0960852417309641	Dávila, J. A., Rosenberg, M., Castro, E., & Cardona, C. A. (2017). Um modelo de biorrefinaria para processamento de abacate (Persea americana mill.). Tecnologia de biorrecursos, 243, 17-29.	2017
90	13	https://onlinelibrary.wiley.com/doi/abs/10.1111/j.1750-3841.2011.02415.x	Dabas, D., Elias, RJ, Lambert, JD e Ziegler, G.R. (2011). Um extrato de semente de abacate colorido como um potencial corante natural. Jornal de ciência de alimentos, 76 (9), C1335-C1341.	2011
\.


--
-- Data for Name: Language; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Language" (id_language, name, short_name, "default") FROM stdin;
1	English	en	t
2	Español	es	f
3	Português	pt	f
\.


--
-- Data for Name: Location; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Location" (id, id_language, name, short_name) FROM stdin;
1	1	Mauritania	MR
1	2	Mauritania	MR
1	3	Mauritânia	MR
2	1	Aruba	AW
2	2	Aruba	AW
2	3	Aruba	AW
3	1	Argentina	AR
3	2	Argentina	AR
3	3	Argentina	AR
4	1	Sweden	SE
4	2	Suecia	SE
4	3	Suécia	SE
5	1	Maldives	MV
5	2	Maldivas	MV
5	3	Maldivas	MV
6	1	Mexico	MX
6	2	México	MX
6	3	México	MX
7	1	New Zealand	NZ
7	2	Nueva Zelanda	NZ
7	3	Nova Zelândia	NZ
8	1	Ecuador	EC
8	2	Ecuador	EC
8	3	Equador	EC
9	1	Wallis and Futuna	WF
9	2	Wallis y Futuna	WF
9	3	Wallis e Futuna	WF
10	1	Åland Islands	AX
10	2	Alandia	AX
10	3	Alândia	AX
11	1	Montenegro	ME
11	2	Montenegro	ME
11	3	Montenegro	ME
12	1	Pakistan	PK
12	2	Pakistán	PK
12	3	Paquistão	PK
13	1	Pitcairn Islands	PN
13	2	Islas Pitcairn	PN
13	3	Ilhas Pitcairn	PN
14	1	Zambia	ZM
14	2	Zambia	ZM
14	3	Zâmbia	ZM
15	1	Seychelles	SC
15	2	Seychelles	SC
15	3	Seicheles	SC
16	1	Malaysia	MY
16	2	Malasia	MY
16	3	Malásia	MY
17	1	Norway	NO
17	2	Noruega	NO
17	3	Noruega	NO
18	1	Uzbekistan	UZ
18	2	Uzbekistán	UZ
18	3	Uzbequistão	UZ
19	1	Vanuatu	VU
19	2	Vanuatu	VU
19	3	Vanuatu	VU
20	1	French Southern and Antarctic Lands	TF
20	2	Tierras Australes y Antárticas Francesas	TF
20	3	Terras Austrais e Antárticas Francesas	TF
21	1	Christmas Island	CX
21	2	Isla de Navidad	CX
21	3	Ilha do Natal	CX
22	1	Singapore	SG
22	2	Singapur	SG
22	3	Singapura	SG
23	1	Suriname	SR
23	2	Surinam	SR
23	3	Suriname	SR
24	1	Western Sahara	EH
24	2	Sahara Occidental	EH
24	3	Saara Ocidental	EH
25	1	Saint Martin	MF
25	2	Saint Martin	MF
25	3	São Martinho	MF
26	1	Costa Rica	CR
26	2	Costa Rica	CR
26	3	Costa Rica	CR
27	1	Heard Island and McDonald Islands	HM
27	2	Islas Heard y McDonald	HM
27	3	Ilha Heard e Ilhas McDonald	HM
28	1	Ireland	IE
28	2	Irlanda	IE
28	3	Irlanda	IE
29	1	Antarctica	AQ
29	2	Antártida	AQ
29	3	Antártida	AQ
30	1	Australia	AU
30	2	Australia	AU
30	3	Austrália	AU
31	1	Libya	LY
31	2	Libia	LY
31	3	Líbia	LY
32	1	Qatar	QA
32	2	Catar	QA
32	3	Catar	QA
33	1	Greenland	GL
33	2	Groenlandia	GL
33	3	Gronelândia	GL
34	1	Mauritius	MU
34	2	Mauricio	MU
34	3	Maurício	MU
35	1	Kazakhstan	KZ
35	2	Kazajistán	KZ
35	3	Cazaquistão	KZ
36	1	British Indian Ocean Territory	IO
36	2	Territorio Británico del Océano Índico	IO
36	3	Território Britânico do Oceano Índico	IO
38	1	Bahrain	BH
38	2	Bahrein	BH
38	3	Bahrein	BH
39	1	Papua New Guinea	PG
39	2	Papúa Nueva Guinea	PG
39	3	Papua Nova Guiné	PG
40	1	Burundi	BI
40	2	Burundi	BI
40	3	Burundi	BI
41	1	India	IN
41	2	India	IN
41	3	Índia	IN
42	1	Uruguay	UY
42	2	Uruguay	UY
42	3	Uruguai	UY
43	1	Saint Lucia	LC
43	2	Santa Lucía	LC
43	3	Santa Lúcia	LC
44	1	Barbados	BB
44	2	Barbados	BB
44	3	Barbados	BB
45	1	New Caledonia	NC
45	2	Nueva Caledonia	NC
45	3	Nova Caledónia	NC
46	1	Latvia	LV
46	2	Letonia	LV
46	3	Letónia	LV
47	1	Estonia	EE
47	2	Estonia	EE
47	3	Estónia	EE
48	1	Niue	NU
48	2	Niue	NU
48	3	Niue	NU
49	1	Saint Barthélemy	BL
49	2	San Bartolomé	BL
49	3	São Bartolomeu	BL
50	1	Puerto Rico	PR
50	2	Puerto Rico	PR
37	2	Albania	AL
50	3	Porto Rico	PR
51	1	Grenada	GD
51	2	Grenada	GD
51	3	Granada	GD
52	1	Macau	MO
52	2	Macao	MO
52	3	Macau	MO
53	1	Cyprus	CY
53	2	Chipre	CY
53	3	Chipre	CY
54	1	Isle of Man	IM
54	2	Isla de Man	IM
54	3	Ilha de Man	IM
55	1	Greece	GR
55	2	Grecia	GR
55	3	Grécia	GR
56	1	Syria	SY
56	2	Siria	SY
56	3	Síria	SY
57	1	Lithuania	LT
57	2	Lituania	LT
57	3	Lituânia	LT
58	1	Curaçao	CW
58	2	Curazao	CW
58	3	ilha da Curação	CW
59	1	Dominica	DM
59	2	Dominica	DM
59	3	Dominica	DM
60	1	Niger	NE
60	2	Níger	NE
60	3	Níger	NE
61	1	Kyrgyzstan	KG
61	2	Kirguizistán	KG
61	3	Quirguistão	KG
62	1	Trinidad and Tobago	TT
62	2	Trinidad y Tobago	TT
62	3	Trinidade e Tobago	TT
63	1	Togo	TG
63	2	Togo	TG
63	3	Togo	TG
64	1	Palestine	PS
64	2	Palestina	PS
64	3	Palestina	PS
65	1	Madagascar	MG
65	2	Madagascar	MG
65	3	Madagáscar	MG
66	1	Croatia	HR
66	2	Croacia	HR
66	3	Croácia	HR
67	1	Faroe Islands	FO
67	2	Islas Faroe	FO
67	3	Ilhas Faroé	FO
68	1	Haiti	HT
68	2	Haití	HT
68	3	Haiti	HT
69	1	Montserrat	MS
69	2	Montserrat	MS
69	3	Montserrat	MS
70	1	Cook Islands	CK
70	2	Islas Cook	CK
70	3	Ilhas Cook	CK
71	1	Timor-Leste	TL
71	2	Timor Oriental	TL
71	3	Timor-Leste	TL
72	1	Martinique	MQ
72	2	Martinica	MQ
72	3	Martinica	MQ
73	1	Cuba	CU
73	2	Cuba	CU
73	3	Cuba	CU
74	1	Taiwan	TW
74	2	Taiwán	TW
74	3	Ilha Formosa	TW
75	1	Eswatini	SZ
75	2	Suazilandia	SZ
75	3	Suazilândia	SZ
76	1	Ukraine	UA
76	2	Ucrania	UA
76	3	Ucrânia	UA
77	1	Bermuda	BM
77	2	Bermudas	BM
77	3	Bermudas	BM
78	1	South Korea	KR
78	2	Corea del Sur	KR
78	3	Coreia do Sul	KR
79	1	Peru	PE
79	2	Perú	PE
79	3	Perú	PE
80	1	Iraq	IQ
80	2	Irak	IQ
80	3	Iraque	IQ
81	1	Moldova	MD
81	2	Moldavia	MD
81	3	Moldávia	MD
82	1	San Marino	SM
82	2	San Marino	SM
82	3	San Marino	SM
83	1	Venezuela	VE
83	2	Venezuela	VE
83	3	Venezuela	VE
84	1	Guyana	GY
84	2	Guyana	GY
84	3	Guiana	GY
85	1	Cayman Islands	KY
85	2	Islas Caimán	KY
85	3	Ilhas Caimão	KY
86	1	Cambodia	KH
86	2	Camboya	KH
86	3	Camboja	KH
87	1	Cocos (Keeling) Islands	CC
87	2	Islas Cocos o Islas Keeling	CC
87	3	Ilhas Cocos (Keeling)	CC
88	1	Malta	MT
88	2	Malta	MT
88	3	Malta	MT
89	1	Sri Lanka	LK
89	2	Sri Lanka	LK
89	3	Sri Lanka	LK
90	1	Israel	IL
90	2	Israel	IL
90	3	Israel	IL
91	1	Sudan	SD
91	2	Sudán	SD
91	3	Sudão	SD
92	1	United States Virgin Islands	VI
92	2	Islas Vírgenes de los Estados Unidos	VI
92	3	Ilhas Virgens dos Estados Unidos	VI
93	1	Eritrea	ER
93	2	Eritrea	ER
93	3	Eritreia	ER
94	1	Mali	ML
94	2	Mali	ML
94	3	Mali	ML
95	1	Somalia	SO
95	2	Somalia	SO
95	3	Somália	SO
96	1	Norfolk Island	NF
96	2	Isla de Norfolk	NF
96	3	Ilha Norfolk	NF
97	1	Comoros	KM
97	2	Comoras	KM
97	3	Comores	KM
98	1	Nicaragua	NI
98	2	Nicaragua	NI
98	3	Nicarágua	NI
99	1	Russia	RU
99	2	Rusia	RU
99	3	Rússia	RU
100	1	Uganda	UG
100	2	Uganda	UG
100	3	Uganda	UG
101	1	Nauru	NR
101	2	Nauru	NR
101	3	Nauru	NR
102	1	Switzerland	CH
102	2	Suiza	CH
102	3	Suíça	CH
103	1	Portugal	PT
103	2	Portugal	PT
103	3	Portugal	PT
104	1	Tajikistan	TJ
104	2	Tayikistán	TJ
104	3	Tajiquistão	TJ
105	1	South Sudan	SS
105	2	Sudán del Sur	SS
105	3	Sudão do Sul	SS
106	1	Bouvet Island	BV
106	2	Isla Bouvet	BV
106	3	Ilha Bouvet	BV
107	1	Micronesia	FM
107	2	Micronesia	FM
107	3	Micronésia	FM
108	1	American Samoa	AS
108	2	Samoa Americana	AS
108	3	Samoa Americana	AS
109	1	Czechia	CZ
109	2	Chequia	CZ
109	3	Chéquia	CZ
110	1	Botswana	BW
110	2	Botswana	BW
110	3	Botswana	BW
111	1	Tunisia	TN
111	2	Túnez	TN
111	3	Tunísia	TN
112	1	Anguilla	AI
112	2	Anguilla	AI
112	3	Anguilla	AI
113	1	Guinea-Bissau	GW
113	2	Guinea-Bisáu	GW
113	3	Guiné-Bissau	GW
114	1	Slovakia	SK
114	2	República Eslovaca	SK
114	3	Eslováquia	SK
115	1	Marshall Islands	MH
115	2	Islas Marshall	MH
115	3	Ilhas Marshall	MH
116	1	Algeria	DZ
116	2	Argelia	DZ
116	3	Argélia	DZ
117	1	Jamaica	JM
117	2	Jamaica	JM
117	3	Jamaica	JM
118	1	Mozambique	MZ
118	2	Mozambique	MZ
118	3	Moçambique	MZ
119	1	Spain	ES
119	2	España	ES
119	3	Espanha	ES
120	1	Honduras	HN
120	2	Honduras	HN
120	3	Honduras	HN
121	1	Netherlands	NL
121	2	Países Bajos	NL
121	3	Holanda	NL
122	1	South Africa	ZA
122	2	Sudáfrica	ZA
122	3	África do Sul	ZA
123	1	Azerbaijan	AZ
123	2	Azerbaiyán	AZ
123	3	Azerbeijão	AZ
124	1	North Macedonia	MK
124	2	Macedonia del Norte	MK
124	3	Macedónia do Norte	MK
125	1	Gambia	GM
125	2	Gambia	GM
125	3	Gâmbia	GM
126	1	Liberia	LR
126	2	Liberia	LR
126	3	Libéria	LR
127	1	Luxembourg	LU
127	2	Luxemburgo	LU
127	3	Luxemburgo	LU
128	1	Cape Verde	CV
128	2	Cabo Verde	CV
128	3	Cabo Verde	CV
129	1	Bahamas	BS
129	2	Bahamas	BS
129	3	Bahamas	BS
130	1	Georgia	GE
130	2	Georgia	GE
130	3	Geórgia	GE
131	1	Kiribati	KI
131	2	Kiribati	KI
131	3	Kiribati	KI
132	1	Tanzania	TZ
132	2	Tanzania	TZ
132	3	Tanzânia	TZ
133	1	China	CN
133	2	China	CN
133	3	China	CN
134	1	Guatemala	GT
134	2	Guatemala	GT
134	3	Guatemala	GT
135	1	São Tomé and Príncipe	ST
135	2	Santo Tomé y Príncipe	ST
135	3	São Tomé e Príncipe	ST
136	1	Germany	DE
136	2	Alemania	DE
136	3	Alemanha	DE
137	1	Sierra Leone	SL
137	2	Sierra Leone	SL
137	3	Serra Leoa	SL
138	1	Chad	TD
138	2	Chad	TD
138	3	Chade	TD
139	1	United Kingdom	GB
139	2	Reino Unido	GB
139	3	Reino Unido	GB
140	1	Slovenia	SI
140	2	Eslovenia	SI
140	3	Eslovénia	SI
141	1	Thailand	TH
141	2	Tailandia	TH
141	3	Tailândia	TH
142	1	Indonesia	ID
142	2	Indonesia	ID
142	3	Indonésia	ID
143	1	Northern Mariana Islands	MP
143	2	Islas Marianas del Norte	MP
143	3	Marianas Setentrionais	MP
144	1	Guam	GU
144	2	Guam	GU
144	3	Guam	GU
145	1	Finland	FI
145	2	Finlandia	FI
145	3	Finlândia	FI
146	1	Mayotte	YT
146	2	Mayotte	YT
146	3	Mayotte	YT
147	1	Gibraltar	GI
147	2	Gibraltar	GI
147	3	Gibraltar	GI
148	1	Turkmenistan	TM
148	2	Turkmenistán	TM
148	3	Turquemenistão	TM
149	1	Kosovo	XK
149	2	Kosovo	XK
149	3	Kosovo	XK
150	1	Ivory Coast	CI
150	2	Costa de Marfil	CI
150	3	Costa do Marfim	CI
151	1	Morocco	MA
151	2	Marruecos	MA
151	3	Marrocos	MA
152	1	Dominican Republic	DO
152	2	República Dominicana	DO
152	3	República Dominicana	DO
153	1	Ghana	GH
153	2	Ghana	GH
153	3	Gana	GH
154	1	Vatican City	VA
154	2	Ciudad del Vaticano	VA
154	3	Cidade do Vaticano	VA
155	1	Jersey	JE
155	2	Jersey	JE
155	3	Jersey	JE
156	1	Turkey	TR
156	2	Turquía	TR
156	3	Turquia	TR
157	1	Tuvalu	TV
157	2	Tuvalu	TV
157	3	Tuvalu	TV
158	1	Iran	IR
158	2	Iran	IR
158	3	Irão	IR
159	1	Egypt	EG
159	2	Egipto	EG
159	3	Egito	EG
160	1	Denmark	DK
160	2	Dinamarca	DK
160	3	Dinamarca	DK
161	1	Kenya	KE
161	2	Kenia	KE
161	3	Quénia	KE
162	1	Bulgaria	BG
162	2	Bulgaria	BG
162	3	Bulgária	BG
163	1	Zimbabwe	ZW
163	2	Zimbabue	ZW
163	3	Zimbabwe	ZW
164	1	Angola	AO
164	2	Angola	AO
164	3	Angola	AO
165	1	Nigeria	NG
165	2	Nigeria	NG
165	3	Nigéria	NG
166	1	Poland	PL
166	2	Polonia	PL
166	3	Polónia	PL
167	1	Senegal	SN
167	2	Senegal	SN
167	3	Senegal	SN
168	1	Saint Helena, Ascension and Tristan da Cunha	SH
168	2	Santa Elena, Ascensión y Tristán de Acuña	SH
168	3	Santa Helena, Ascensão e Tristão da Cunha	SH
169	1	Lebanon	LB
169	2	Líbano	LB
169	3	Líbano	LB
170	1	Samoa	WS
170	2	Samoa	WS
170	3	Samoa	WS
171	1	Philippines	PH
171	2	Filipinas	PH
171	3	Filipinas	PH
172	1	Guernsey	GG
172	2	Guernsey	GG
172	3	Guernsey	GG
173	1	El Salvador	SV
173	2	El Salvador	SV
173	3	El Salvador	SV
174	1	Kuwait	KW
174	2	Kuwait	KW
174	3	Kuwait	KW
175	1	Tonga	TO
175	2	Tonga	TO
175	3	Tonga	TO
176	1	Oman	OM
176	2	Omán	OM
176	3	Omã	OM
177	1	Afghanistan	AF
177	2	Afganistán	AF
177	3	Afeganistão	AF
178	1	Saint Kitts and Nevis	KN
178	2	San Cristóbal y Nieves	KN
178	3	São Cristóvão e Nevis	KN
179	1	Central African Republic	CF
179	2	República Centroafricana	CF
179	3	República Centro-Africana	CF
180	1	Serbia	RS
180	2	Serbia	RS
180	3	Sérvia	RS
181	1	Armenia	AM
181	2	Armenia	AM
181	3	Arménia	AM
182	1	Bangladesh	BD
182	2	Bangladesh	BD
182	3	Bangladesh	BD
183	1	Laos	LA
183	2	Laos	LA
183	3	Laos	LA
184	1	Chile	CL
184	2	Chile	CL
184	3	Chile	CL
185	1	French Polynesia	PF
185	2	Polinesia Francesa	PF
185	3	Polinésia Francesa	PF
186	1	Panama	PA
186	2	Panamá	PA
186	3	Panamá	PA
187	1	United States	US
187	2	Estados Unidos	US
187	3	Estados Unidos	US
188	1	Nepal	NP
188	2	Nepal	NP
188	3	Nepal	NP
189	1	Myanmar	MM
189	2	Myanmar	MM
189	3	Myanmar	MM
190	1	Falkland Islands	FK
190	2	Islas Malvinas	FK
190	3	Ilhas Malvinas	FK
191	1	Hungary	HU
191	2	Hungría	HU
191	3	Hungria	HU
192	1	Palau	PW
192	2	Palau	PW
192	3	Palau	PW
193	1	Equatorial Guinea	GQ
193	2	Guinea Ecuatorial	GQ
193	3	Guiné Equatorial	GQ
194	1	Guinea	GN
194	2	Guinea	GN
194	3	Guiné	GN
195	1	United Arab Emirates	AE
195	2	Emiratos Árabes Unidos	AE
195	3	Emirados Árabes Unidos	AE
196	1	Turks and Caicos Islands	TC
196	2	Islas Turks y Caicos	TC
196	3	Ilhas Turks e Caicos	TC
197	1	British Virgin Islands	VG
197	2	Islas Vírgenes del Reino Unido	VG
197	3	Ilhas Virgens	VG
198	1	Liechtenstein	LI
198	2	Liechtenstein	LI
198	3	Liechtenstein	LI
199	1	Bosnia and Herzegovina	BA
199	2	Bosnia y Herzegovina	BA
199	3	Bósnia e Herzegovina	BA
200	1	Malawi	MW
200	2	Malawi	MW
200	3	Malawi	MW
201	1	Bhutan	BT
201	2	Bután	BT
201	3	Butão	BT
202	1	Cameroon	CM
202	2	Camerún	CM
202	3	Camarões	CM
203	1	Andorra	AD
203	2	Andorra	AD
203	3	Andorra	AD
204	1	Guadeloupe	GP
204	2	Guadalupe	GP
204	3	Guadalupe	GP
205	1	Republic of the Congo	CG
205	2	Congo	CG
205	3	Congo	CG
206	1	Réunion	RE
206	2	Reunión	RE
206	3	Reunião	RE
207	1	Burkina Faso	BF
207	2	Burkina Faso	BF
207	3	Burkina Faso	BF
208	1	Jordan	JO
208	2	Jordania	JO
208	3	Jordânia	JO
209	1	DR Congo	CD
209	2	Congo (Rep. Dem.)	CD
209	3	República Democrática do Congo	CD
210	1	Tokelau	TK
210	2	Islas Tokelau	TK
210	3	Tokelau	TK
211	1	Vietnam	VN
211	2	Vietnam	VN
211	3	Vietname	VN
212	1	Sint Maarten	SX
212	2	Sint Maarten	SX
212	3	São Martinho	SX
213	1	Belgium	BE
213	2	Bélgica	BE
213	3	Bélgica	BE
214	1	United States Minor Outlying Islands	UM
214	2	Islas Ultramarinas Menores de Estados Unidos	UM
214	3	Ilhas Menores Distantes dos Estados Unidos	UM
215	1	Brazil	BR
215	2	Brasil	BR
215	3	Brasil	BR
216	1	Belize	BZ
216	2	Belice	BZ
216	3	Belize	BZ
217	1	Antigua and Barbuda	AG
217	2	Antigua y Barbuda	AG
217	3	Antígua e Barbuda	AG
218	1	Paraguay	PY
218	2	Paraguay	PY
218	3	Paraguai	PY
219	1	Benin	BJ
219	2	Benín	BJ
219	3	Benin	BJ
220	1	Brunei	BN
220	2	Brunei	BN
220	3	Brunei	BN
221	1	Bolivia	BO
221	2	Bolivia	BO
221	3	Bolívia	BO
222	1	Djibouti	DJ
222	2	Djibouti	DJ
222	3	Djibouti	DJ
223	1	French Guiana	GF
223	2	Guayana Francesa	GF
223	3	Guiana Francesa	GF
224	1	Canada	CA
224	2	Canadá	CA
224	3	Canadá	CA
225	1	Saint Pierre and Miquelon	PM
225	2	San Pedro y Miquelón	PM
225	3	Saint-Pierre e Miquelon	PM
226	1	Japan	JP
226	2	Japón	JP
226	3	Japão	JP
227	1	Rwanda	RW
227	2	Ruanda	RW
227	3	Ruanda	RW
228	1	Saint Vincent and the Grenadines	VC
228	2	San Vicente y Granadinas	VC
228	3	São Vincente e Granadinas	VC
229	1	Iceland	IS
229	2	Islandia	IS
229	3	Islândia	IS
230	1	Belarus	BY
230	2	Bielorrusia	BY
230	3	Bielorússia	BY
231	1	Hong Kong	HK
231	2	Hong Kong	HK
231	3	Hong Kong	HK
232	1	Lesotho	LS
232	2	Lesotho	LS
232	3	Lesoto	LS
233	1	Fiji	FJ
233	2	Fiyi	FJ
233	3	Fiji	FJ
234	1	Austria	AT
234	2	Austria	AT
234	3	Áustria	AT
235	1	Colombia	CO
235	2	Colombia	CO
235	3	Colômbia	CO
236	1	Gabon	GA
236	2	Gabón	GA
236	3	Gabão	GA
237	1	Saudi Arabia	SA
237	2	Arabia Saudí	SA
237	3	Arábia Saudita	SA
238	1	South Georgia	GS
238	2	Islas Georgias del Sur y Sandwich del Sur	GS
238	3	Ilhas Geórgia do Sul e Sandwich do Sul	GS
239	1	Ethiopia	ET
239	2	Etiopía	ET
239	3	Etiópia	ET
240	1	Caribbean Netherlands	BQ
240	2	Caribe Neerlandés	BQ
240	3	Países Baixos Caribenhos	BQ
241	1	Monaco	MC
241	2	Mónaco	MC
241	3	Mónaco	MC
242	1	North Korea	KP
242	2	Corea del Norte	KP
242	3	Coreia do Norte	KP
243	1	Italy	IT
243	2	Italia	IT
243	3	Itália	IT
244	1	Namibia	NA
244	2	Namibia	NA
244	3	Namíbia	NA
245	1	Mongolia	MN
245	2	Mongolia	MN
245	3	Mongólia	MN
246	1	Solomon Islands	SB
246	2	Islas Salomón	SB
246	3	Ilhas Salomão	SB
247	1	Yemen	YE
247	2	Yemen	YE
247	3	Iémen	YE
248	1	Romania	RO
248	2	Rumania	RO
248	3	Roménia	RO
249	1	Svalbard and Jan Mayen	SJ
249	2	Islas Svalbard y Jan Mayen	SJ
249	3	Ilhas Svalbard e Jan Mayen	SJ
250	1	France	FR
250	2	Francia	FR
250	3	França	FR
37	1	Albania	AL
37	3	Albânia	AL
\.


--
-- Data for Name: Market; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Market" (id, id_transformation, id_language, production_estimated_value, production_estimated_currency, production_estimated_unit, market_analysis, economical_estimated_value, economical_estimated_currency, economical_estimated_unit, structure_costs_analysis, referent_region_businesses, donors_financing_institutions) FROM stdin;
3	17	1	\N	\N	\N	\N	\N	\N	\N	\N	{APALE,SODERAL,PRODECARGO,CODANA}	{Cedia}
4	17	2	\N	\N	\N	\N	\N	\N	\N	\N	{PÁLIDA,SODERAL,PRODECARGO,CODANA}	{Cedia}
5	17	3	\N	\N	\N	\N	\N	\N	\N	\N	{"UM PÁLIDO",SODERAL,"PRODE CARGO",CODANA}	{Cedia}
9	86	1	10	\N	\N	NA	24	\N	\N	NA	{Ingelia}	{NA}
10	86	2	10	\N	\N	NA	24	\N	\N	NA	{Ingelia}	{NA}
11	86	3	10	\N	\N	NA	24	\N	\N	NA	{Ingelia}	{NA}
12	92	1	49.85	34	kg	The feasibility of the market is expected to be viable, not only because of the good reception that has been seen in the natural dyes market, but also because of its added value for the circular economy. It is expected that consumers, knowing the great advantage of the use of the natural additive in the peach yogurt offer, will be well received, even increasing the number of yogurt consumers. Expectations also in European market for BtoB enterprises, which provide additives to food and dairy industries.	69.43	34	kg	Production cost per unit (6 kg):\nEnergy 229,52\nRaw material 69,55\nTotal cost 299,08	{"Colorantes Levapan",Aromcolor,Aditmaq}	\N
13	92	2	49.85	34	kg	Se espera que la viabilidad del mercado sea viable, no solo por la buena acogida que se ha visto en el mercado de los colorantes naturales, sino también por su valor añadido para la economía circular. Se espera que los consumidores, conscientes de la gran ventaja que supone el uso del aditivo natural en la oferta de yogur de melocotón, tengan una buena acogida, aumentando incluso el número de consumidores de yogur. También hay expectativas en el mercado europeo para las empresas BtoB, que proporcionan aditivos a las industrias alimentaria y láctea.	69.43	34	kg	Coste de producción por unidad (6 kg):\nEnergía 229,52\nMateria prima 69,55\nCoste total 299,08€	{"Colorantes Levapan",Aromcolor,Aditmaq}	\N
14	92	3	49.85	34	kg	Espera-se que a viabilidade do mercado seja viável, não apenas por causa da boa recepção observada no mercado de corantes naturais, mas também por causa de seu valor agregado para a economia circular. Espera-se que os consumidores, conhecendo a grande vantagem do uso do aditivo natural na oferta de iogurte de pêssego, sejam bem recebidos, aumentando inclusive o número de consumidores de iogurte. Expectativas também no mercado europeu para empresas BtoB, que fornecem aditivos para indústrias de alimentos e laticínios.	69.43	34	kg	Custo de produção por unidade (6 kg):\nEnergia 229,52\nMatéria-prima 69,55\nCusto total: 299,08	{"Colorantes Levapan","Cor de aroma",Aditmaq}	\N
15	36	1	3	34	1	It is estimated that filters value does not exceed 3 dollars, and can be sold at 10 usd dollars	10	34	1	Transportation, columns, pretreatment.	{Yakupura}	{"Universidad San Francisco de Quito USFQ"}
16	36	2	3	34	1	Se estima que el valor de los filtros no supera los 3 dólares y se puede vender a 10 dólares estadounidenses	10	34	1	Transporte, columnas, pretratamiento.	{Yakupura}	{"Universidad San Francisco de Quito USFQ"}
17	36	3	3	34	1	Estima-se que o valor dos filtros não exceda 3 dólares e pode ser vendido a 10 dólares	10	34	1	Transporte, colunas, pré-tratamento.	{Yakupura}	{"Universidade São Francisco de Quito USFQ"}
18	117	1	16	34	1	The market for cellulose fibers extracted from pear peel has potential applications in the food, cosmetic, and healthcare\nindustries. The fibers can be used as natural food additives, thickener, stabilizer, and as an ingredient in skincare\nproducts due to its moisturizing and anti-aging properties. Additionally, the fibers can be used in wound dressings, drug\ndelivery systems, and immunostimulant products. The demand for natural and sustainable products is growing globally,\nbut challenges in scaling up the production process and ensuring consistent quality may impact growth. Further research\nand development may enable the market for cellulose fibers extracted from pear peel to grow and offer sustainable\nsolutions for various industries.	16	34	1	The structure cost analysis for the extraction of pear peel can be estimated as follows: the equipment cost is\napproximately $50,000 for a lyophilizer, sonicator, gas extraction cabin, and centrifuge. The raw material cost is around\n$16 per kg. The labor cost and overhead costs are not specified but can be estimated at around $200 and 10% of the\ntotal production cost, respectively. Using these estimates, the total cost for the extraction of 1 kg of pear peel is around\n$55,795.	{"Ceaori Inc Fiber","Lean Technologies Ltd",PaperFoam,Blopak,"Fruitleather Rotterdam","Ecovative Design"}	{CEDIA}
19	117	2	16	34	1	El mercado de fibras de celulosa extraídas de la cáscara de pera tiene aplicaciones potenciales en la alimentación, la cosmética y la atención médica\nindustrias. Las fibras se pueden utilizar como aditivos alimentarios naturales, espesantes, estabilizadores y como ingrediente en el cuidado de la piel\nproductos por sus propiedades hidratantes y antienvejecimiento. Además, las fibras se pueden utilizar en apósitos para heridas, fármacos.\nsistemas de administración y productos inmunoestimulantes. La demanda de productos naturales y sostenibles está creciendo a nivel mundial,\npero los desafíos para ampliar el proceso de producción y garantizar una calidad uniforme pueden afectar al crecimiento. Investigación adicional\ny el desarrollo puede permitir que el mercado de fibras de celulosa extraídas de la cáscara de pera crezca y ofrezca productos sostenibles\nsoluciones para diversas industrias.	16	34	1	El análisis del costo de la estructura para la extracción de la cáscara de pera se puede estimar de la siguiente manera: el costo del equipo es\naproximadamente 50.000 dólares para un liofilizador, un sonicador, una cabina de extracción de gas y una centrífuga. El costo de la materia prima ronda\n16$ por kg. El costo laboral y los gastos generales no están especificados, pero pueden estimarse en alrededor de 200 dólares y el 10% del\ncosto total de producción, respectivamente. Con estas estimaciones, el coste total de la extracción de 1 kg de cáscara de pera es de aproximadamente\n55.795 dólares.	{"Fibra Ceaori Inc","Lean Technologies Ltd","Espuma de papel",Blopak,"Fruitleather Róterdam","Diseño ecovativo"}	{CEDIA}
20	117	3	16	34	1	O mercado de fibras de celulose extraídas da casca de pêra tem aplicações potenciais em alimentos, cosméticos e saúde\nindústrias. As fibras podem ser usadas como aditivos alimentares naturais, espessantes, estabilizantes e como ingrediente em cuidados com a pele\nprodutos devido às suas propriedades hidratantes e antienvelhecimento. Além disso, as fibras podem ser usadas em curativos para feridas, medicamentos\nsistemas de administração e produtos imunoestimulantes. A demanda por produtos naturais e sustentáveis está crescendo globalmente,\nmas os desafios de ampliar o processo de produção e garantir uma qualidade consistente podem impactar o crescimento. Pesquisas adicionais\ne o desenvolvimento pode permitir que o mercado de fibras de celulose extraídas da casca de pera cresça e ofereça produtos sustentáveis\nsoluções para vários setores.	16	34	1	A análise do custo da estrutura para a extração da casca de pera pode ser estimada da seguinte forma: o custo do equipamento é\naproximadamente $50.000 para um liofilizador, sonicador, cabine de extração de gás e centrífuga. O custo da matéria-prima é de cerca de\n$16 por kg. O custo da mão de obra e os custos indiretos não são especificados, mas podem ser estimados em cerca de $200 e 10% do\ncusto total de produção, respectivamente. Usando essas estimativas, o custo total para a extração de 1 kg de casca de pera é de cerca de\n$55.795.	{"Fibra de zinco ceaori","Lean Technologies Ltd","Espuma de papel",Blopak,"Fruitleather Rotterdam","Design ecológico"}	{CEDIA}
21	72	1	3400000	34	1000 tons	Approximately, 543 (CIF=490,759 USD) and 553 (CIF=618,080 USD) t of FA and AA are imported per year, respectively. Mainly traded from China, Germany and Sweden, and none of them coming from renewable processes.	91.75	34	25 kg	An economic analysis determined a return of investment time lower than 5 years, which proves the feasibility of the project, with a sale price of USD 53.75 for 25 kg of Ace-tic Acid of 80% purity and USD 91.75 for 25 kg of Formic Acid 93% purity. This statement is also supported by the fact that NPV value is positive and IRR percent-age is higher than the interest rate proposed by investors or financial institutions. This project offers almost USD 600,000 in net benefit annually, which shows that the cash flow would not be a problem.	{https://www.oxfa.eu/en/technology/}	{N/A}
22	72	2	3400000	34	1000 tons	Cada año se importan aproximadamente 543 toneladas (CIF=490.759 USD) y 553 (CIF=618.080 USD) de FA y AA, respectivamente. Se comercializan principalmente desde China, Alemania y Suecia, y ninguna de ellas proviene de procesos renovables.	91.75	34	25 kg	Un análisis económico determinó un tiempo de retorno de la inversión inferior a 5 años, lo que demuestra la viabilidad del proyecto, con un precio de venta de 53,75 USD por 25 kg de ácido acético con una pureza del 80% y de 91,75 USD por 25 kg de ácido fórmico con una pureza del 93%. Esta afirmación también se ve respaldada por el hecho de que el valor del VAN es positivo y el porcentaje de la TIR es superior al tipo de interés propuesto por los inversores o las instituciones financieras. Este proyecto ofrece casi 600 000 USD en beneficios netos al año, lo que demuestra que el flujo de caja no sería un problema.	{https://www.oxfa.eu/en/technology/}	{N/A}
23	72	3	3400000	34	1000 tons	Aproximadamente, 543 (CIF = 490.759 USD) e 553 (CIF = 618.080 USD) t de FA e AA são importados por ano, respectivamente. Comercializado principalmente na China, Alemanha e Suécia, e nenhum deles vem de processos renováveis.	91.75	34	25 kg	Uma análise econômica determinou um retorno do tempo de investimento inferior a 5 anos, o que comprova a viabilidade do projeto, com um preço de venda de USD 53,75 para 25 kg de ácido acético de 80% de pureza e USD 91,75 para 25 kg de ácido fórmico com 93% de pureza. Esta afirmação também é apoiada pelo fato de que o valor do VPL é positivo e a porcentagem de IRR é maior do que a taxa de juros proposta por investidores ou instituições financeiras. Este projeto oferece quase USD 600.000 em benefícios líquidos anualmente, o que mostra que o fluxo de caixa não seria um problema.	{https://www.oxfa.eu/en/technology/}	{N/A}
24	78	1	\N	\N	\N	N/A	\N	\N	\N	N/A	{https://www.oxfa.eu/en/technology/}	{N/a}
25	78	2	\N	\N	\N	N/A	\N	\N	\N	N/A	{https://www.oxfa.eu/en/technology/}	{N/A}
26	78	3	\N	\N	\N	N/A	\N	\N	\N	N/A	{https://www.oxfa.eu/en/technology/}	{N/a}
27	141	1	500000	34	1000	Reduce importation of paper by producing locally.\nMore non-wood cellulose paper is needed to reduce logging and transportation costs.\nLocal communities can benefit from collection and job creation from paper manufacture.	1000000	34	1000	Profitability = (Paper products revenue) + (relevant byproducts revenue) + (saved electric power cost) + (saved steam cost)] − [(unit − level activity cost : total material cost + total expense + total direct labour cost + total machine cost) + (batch − level activity cost) + (product − level activity cost) + (total facility − level activity cost) + environmental management cost]	{Biofutura,Lifepack,"Chic Leaf",Releaf}	{FAO}
28	141	2	500000	34	1000	Reduzca la importación de papel mediante la producción local.\nSe necesita más papel de celulosa que no sea de madera para reducir los costos de tala y transporte.\nLas comunidades locales pueden beneficiarse de la recolección y la creación de empleo gracias a la fabricación de papel.	1000000	34	1000	Rentabilidad = (ingresos por productos de papel) + (ingresos por subproductos relevantes) + (coste de energía eléctrica ahorrado) + (coste de vapor ahorrado)] − [(coste de actividad unitario: coste total del material + gasto total + coste total de mano de obra directa + coste total de la máquina) + (coste de actividad a nivel de lote) + (coste total de la instalación a nivel de actividad) + (coste total de la instalación a nivel de actividad) + (coste de gestión medioambiental)	{Biofutura,Lifepack,"Hoja elegante",Relacionar}	{FAO}
39	160	1	0.08	\N	\N	The market analysis for banana peel powder as a poultry feed ingredient reveals significant potential across multiple segments, from commercial feed manufacturers to small-scale farmers with 100-500 birds. Ethiopia's growing poultry feed demand presents a substantial opportunity, particularly with the possibility of replacing 13-25% of corn in feed formulations. The product's competitive position is strengthened by its cost advantage, offering 5.84% savings at 13% replacement compared to traditional corn-based feed ($0.19/kg), while also providing environmental benefits through waste reduction. Market growth potential is driven by rising feed costs, expansion in the poultry sector, and increasing focus on sustainable waste management practices. However, the market faces several challenges, including quality perception issues, the need for consistent supply chains, and market education requirements. Growth constraints primarily revolve around seasonal availability, processing capacity limitations, and distribution infrastructure needs. A tiered pricing strategy has been developed to address different market segments: wholesale at $0.14/kg, medium volume at $0.15/kg, and small volume at $0.16/kg, ensuring accessibility while maintaining profitability across all segments. This pricing structure, combined with the product's cost advantages and sustainability benefits, positions banana peel powder as a viable alternative in the poultry feed market. \n\nThis study has been conducted in Ethiopy, however, it could be developed in ay other country since banana consumption is very popular worldwide, specially as children snack. Therefore, banana peels is an urban waste all over the world. On the other hand, chicken is also a popular meat whose consumption is growing as the population grows. It seems a good solution for both sides, reduction of banana urba wastes as source of protein for chicken feed.	0.18	\N	\N	Raw Material & Processing Cost Breakdown:\n\nRaw Material (Banana Peels):\n\n\nCollection cost/labor\nTransportation to facility\nEstimated cost: $0.02-0.03/kg (mostly labor cost as it's waste material)\n\n\nProcessing Costs:\n\n\nDrying (sun/air drying):\n\n\nLabor for spreading/collecting: $0.01/kg\nDrying space maintenance: $0.005/kg\n\n\nGrinding:\n\n\nElectricity consumption: $0.01/kg\nEquipment depreciation: $0.01/kg\nLabor: $0.01/kg\n\n\nQuality Control:\n\n\nTesting & monitoring: $0.01/kg\n\n\nPackaging & Storage:\n\n\nMaterials & labor: $0.01/kg\n\nTotal Estimated Production Cost:\n\nDirect costs: $0.075-0.085/kg\nOverhead (15%): $0.011-0.013/kg\nTotal: $0.086-0.098/kg (rounded to $0.09/kg)	{"Alema Koudijs Feed","Ethio-Feed PLC","Gasco Trading PLC","Akaki Animal Feed Factory","ELFORA Agro-Industries","Alema Farms","Genesis Farms","Ethiopian Fruit Processing Enterprises"}	{"African Development Bank","World Bank Group"}
29	141	3	500000	34	1000	Reduza a importação de papel produzindo localmente.\nÉ necessário mais papel de celulose não madeireira para reduzir os custos de extração e transporte.\nAs comunidades locais podem se beneficiar da coleta e da criação de empregos com a fabricação de papel.	1000000	34	1000	Rentabilidade = (receita de produtos de papel) + (receita de subprodutos relevantes) + (custo de energia elétrica economizado) + (custo de vapor economizado)] − [(custo unitário − nível de atividade: custo total do material + despesa total + custo total da mão de obra direta + custo total da máquina) + (lote − custo da atividade em nível) + (custo total da instalação − nível da atividade) + (custo total da instalação − nível da atividade) + (custo total da atividade em nível) + (custo total da instalação − nível da atividade) + (custo total da atividade em nível) + (custo total da instalação − nível da atividade) + (custo total da atividade em nível) + (custo total da instalação − nível da atividade) + (custo total da atividade do	{Biofutura,"Pacote salva-vidas","Folha chique",Repetição}	{FAO}
33	162	1	16	34	kg	Value Per Unit\nThe economic value of eucalyptus leaf extract is determined by market prices and production efficiency. Prices for eucalyptus leaf extract can vary widely based on quality and extraction methods (conventionl or organic).\nMarket Prices: Global market prices for eucalyptus essential oils range from $16 to $44 per kg for conventional oils, while organic oils can fluctuate between $45 to $135 per kg. \nYield Estimates: The extract yield from eucalyptus leaves is typically expressed in terms of oil yield per area over time. Yields can range from 2 to 4 kg of pure essential oil from 200 kg of foliage during distillation runs.\nThe economic value of eucalyptus oil depends on its application in various industries, including pharmaceuticals, cosmetics, aromatherapy, flavor ans odors in household products, contributing to its demand and price stability in the market.	44	34	kg	The total production cost of leaf eucalyptus extract could include capital investmets, and operational costs (direct and indirect costs). Direct costs could include raw materials (eucalyptus leaves), labor, and utilities, while indirect costs include overheads such as maintenance, administrative expenses, and financing costs.\nRaw Material Costs: Raw material consumption, material flow, and material balance\nLand and site costs: civil works, equpment cost, auxiliary equipment, engineerig and consulting charges, working capital\nVariable costs: raw material, utilities\nFixed costs: labor and wages, overhead expenses, maintenance charges.\n\nEconomic Value Per Unit Estimation\nThe economic viability of eucalyptus extract production shoul consider several factors:\nReturn on Investment (ROI): Economic analyses often calculate ROI based on net profits generated against total investment costs. For example, the total plant cost (TPC) combines both direct and indirect costs to provide a comprehensive view of financial viability.\nPayback Period: This metric assesses how long it will take for an investment to pay off through generated profits. Shorter payback periods indicate more favorable economic conditions for producers.\n\nhttps://www.procurementresource.com/cost-analysis/eucalyptus-oil-production-process-from-eucalyptus-plant\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/pdf/41598_2023_Article_40632.pdf	{"Young Living Essential Oils","doTERRA International","Plant Therapy","Healing Solutions","Edens Garden"}	{BID,"International Technical Assistance","bilateral organizations","Corporacion Financiera Nacional"}
34	162	2	16	34	kg	Valor por unidad\nEl valor económico del extracto de hoja de eucalipto está determinado por los precios de mercado y la eficiencia de la producción. Los precios del extracto de hoja de eucalipto pueden variar ampliamente según la calidad y los métodos de extracción (convencionales u orgánicos).\nPrecios de mercado: los precios de los aceites esenciales de eucalipto en el mercado mundial oscilan entre 16 y 44 dólares por kg en el caso de los aceites convencionales, mientras que los aceites orgánicos pueden fluctuar entre 45 y 135 dólares por kg. \nEstimaciones del rendimiento: El rendimiento del extracto de las hojas de eucalipto se suele expresar en términos del rendimiento de aceite por área a lo largo del tiempo. Los rendimientos pueden oscilar entre 2 y 4 kg de aceite esencial puro por cada 200 kg de follaje durante las operaciones de destilación.\nEl valor económico del aceite de eucalipto depende de su aplicación en diversas industrias, como la farmacéutica, la cosmética, la aromaterapia y el sabor y los olores en productos para el hogar, lo que contribuye a la estabilidad de su demanda y precios en el mercado.	44	34	kg	El costo total de producción del extracto de hoja de eucalipto podría incluir inversiones de capital y costos operativos (costos directos e indirectos). Los costos directos pueden incluir las materias primas (hojas de eucalipto), la mano de obra y los servicios públicos, mientras que los costos indirectos incluyen los gastos generales, como los gastos de mantenimiento, administrativos y financieros.\nCostos de materias primas: consumo de materias primas, flujo de materiales y balance de materiales\nCostos del terreno y del sitio: obras civiles, costos de equipo, equipos auxiliares, gastos de ingeniería y consultoría, capital circulante\nCostos variables: materia prima, servicios públicos\nCostos fijos: mano de obra y salarios, gastos generales, cargos de mantenimiento.\n\nEstimación del valor económico por unidad\nLa viabilidad económica de la producción de extracto de eucalipto debe considerar varios factores:\nRetorno de la inversión (ROI): Los análisis económicos suelen calcular el ROI en función de las ganancias netas generadas en comparación con los costos totales de inversión. Por ejemplo, el costo total de la planta (TPC) combina los costos directos e indirectos para ofrecer una visión integral de la viabilidad financiera.\nPeríodo de amortización: esta métrica evalúa cuánto tiempo tardará una inversión en amortizarse con las ganancias generadas. Los períodos de amortización más cortos indican condiciones económicas más favorables para los productores.\n\nhttps://www.procurementresource.com/cost-analysis/eucalyptus-oil-production-process-from-eucalyptus-plant\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/pdf/41598_2023_Article_40632.pdf	{"Aceites esenciales Young Living","doTERRA Internacional","Terapia con plantas","Soluciones curativas","Jardín Edens"}	{OFERTA,"Asistencia técnica internacional","organizaciones bilaterales","Corporación Financiera Nacional"}
35	162	3	16	34	kg	Valor por unidade\nO valor econômico do extrato de folhas de eucalipto é determinado pelos preços de mercado e pela eficiência da produção. Os preços do extrato de folhas de eucalipto podem variar amplamente com base na qualidade e nos métodos de extração (convencionais ou orgânicos).\nPreços de mercado: os preços do mercado global de óleos essenciais de eucalipto variam de $16 a $44 por kg para óleos convencionais, enquanto os óleos orgânicos podem flutuar entre $45 a $135 por kg. \nEstimativas de rendimento: O rendimento do extrato das folhas de eucalipto é normalmente expresso em termos de produção de óleo por área ao longo do tempo. Os rendimentos podem variar de 2 a 4 kg de óleo essencial puro a partir de 200 kg de folhagem durante os ciclos de destilação.\nO valor econômico do óleo de eucalipto depende de sua aplicação em diversos setores, incluindo produtos farmacêuticos, cosméticos, aromaterapia, sabores e odores em produtos domésticos, contribuindo para sua demanda e estabilidade de preços no mercado.	44	34	kg	O custo total de produção do extrato de folhas de eucalipto pode incluir investimentos de capital e custos operacionais (custos diretos e indiretos). Os custos diretos podem incluir matérias-primas (folhas de eucalipto), mão de obra e serviços públicos, enquanto os custos indiretos incluem despesas gerais, como manutenção, despesas administrativas e custos de financiamento.\nCustos de matéria-prima: consumo de matéria-prima, fluxo de material e equilíbrio de materiais\nCustos da terra e do local: obras civis, custos de equipamentos, equipamentos auxiliares, despesas de engenharia e consultoria, capital de giro\nCustos variáveis: matéria-prima, serviços públicos\nCustos fixos: mão de obra e salários, despesas gerais, despesas de manutenção.\n\nEstimativa do valor econômico por unidade\nA viabilidade econômica da produção de extrato de eucalipto deve considerar vários fatores:\nRetorno sobre o investimento (ROI): as análises econômicas geralmente calculam o ROI com base nos lucros líquidos gerados em relação aos custos totais de investimento. Por exemplo, o custo total da planta (TPC) combina custos diretos e indiretos para fornecer uma visão abrangente da viabilidade financeira.\nPeríodo de retorno: essa métrica avalia quanto tempo levará para que um investimento seja pago por meio dos lucros gerados. Períodos de retorno mais curtos indicam condições econômicas mais favoráveis para os produtores.\n\nhttps://www.procurementresource.com/cost-analysis/eucalyptus-oil-production-process-from-eucalyptus-plant\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/pdf/41598_2023_Article_40632.pdf	{"Óleos essenciais Young Living","doTERRA Internacional","Terapia vegetal","Soluções de cura","Jardim Edens"}	{LICITAR,"Assistência técnica internacional","organizações bilaterais","Corporação Financeira Nacional"}
36	161	1	3.44	34	kg	The global microfibrillated cellulose fiber industry will expand significantly by 14.80% Compound Annual Growth Rate (CAGR) between 2023 and 2030. The demand for microfibrillated cellulose fiber is rising due to rising investment by key players. North America will continue to lead, whereas the European microfibrillated cellulose fiber market will experience the most substantial growth until 2030.\nSource: https://www.cognitivemarketresearch.com/microfibrillated-cellulose-fiber-market-report	7.46	34	kg	Techno-Economic Considerations on Nanocellulose’s Future Progress: A Short Review\nhttps://www.mdpi.com/2227-9717/11/8/2312	{"Borregaard Chemicals Company","Norske Skog ASA",Valmet}	{BID,"International Technical Assistance","bilateral organizations","Corporación Financiera Nacional"}
37	161	2	3.44	34	kg	La industria mundial de fibras de celulosa microfibrilada se expandirá significativamente en una tasa de crecimiento anual compuesta (CAGR) del 14,80% entre 2023 y 2030. La demanda de fibra de celulosa microfibrilada está aumentando debido al aumento de la inversión de los principales actores. Norteamérica seguirá a la cabeza, mientras que el mercado europeo de fibras de celulosa microfibrilada experimentará el crecimiento más sustancial hasta 2030.\nFuente: https://www.cognitivemarketresearch.com/microfibrillated-cellulose-fiber-market-report	7.46	34	kg	Consideraciones tecnoeconómicas sobre el progreso futuro de la nanocelulosa: una breve reseña\nhttps://www.mdpi.com/2227-9717/11/8/2312	{"Compañía de productos químicos Borregaard","Norske Skog ASA",Valmet}	{OFERTA,"Asistencia técnica internacional","organizaciones bilaterales","Corporacion Financiera Nacional"}
38	161	3	3.44	34	kg	A indústria global de fibra de celulose microfibrilada se expandirá significativamente em 14,80% da Taxa Composta de Crescimento Anual (CAGR) entre 2023 e 2030. A demanda por fibra de celulose microfibrilada está aumentando devido ao aumento do investimento dos principais players. A América do Norte continuará liderando, enquanto o mercado europeu de fibra de celulose microfibrilada experimentará o crescimento mais substancial até 2030.\nFonte: https://www.cognitivemarketresearch.com/microfibrillated-cellulose-fiber-market-report	7.46	34	kg	Considerações técnico-econômicas sobre o progresso futuro da nanocelulose: uma breve revisão\nhttps://www.mdpi.com/2227-9717/11/8/2312	{"Companhia Química Borregaard","Norske Skog ASA",Valmet}	{LICITAR,"Assistência técnica internacional","organizações bilaterais","Corporação Financeira Nacional"}
40	160	2	0.08	\N	\N	El análisis de mercado de la cáscara de plátano en polvo como ingrediente de piensos para aves de corral revela un potencial significativo en múltiples segmentos, desde los fabricantes de piensos comerciales hasta los pequeños productores con entre 100 y 500 aves. La creciente demanda de piensos para aves de corral en Etiopía representa una oportunidad sustancial, en particular con la posibilidad de reemplazar entre el 13 y el 25% del maíz en las formulaciones de piensos. La posición competitiva del producto se ve reforzada por su ventaja económica, que permite ahorrar un 5,84%, lo que supone un 13% de sustitución en comparación con los piensos tradicionales a base de maíz (0,19 USD por kg), además de ofrecer beneficios medioambientales al reducir los residuos. El potencial de crecimiento del mercado está impulsado por el aumento de los costos de los piensos, la expansión del sector avícola y la creciente atención prestada a las prácticas sostenibles de gestión de residuos. Sin embargo, el mercado se enfrenta a varios desafíos, incluidos los problemas de percepción de la calidad, la necesidad de cadenas de suministro consistentes y los requisitos de educación sobre el mercado. Las restricciones de crecimiento giran principalmente en torno a la disponibilidad estacional, las limitaciones de la capacidad de procesamiento y las necesidades de infraestructura de distribución. Se ha desarrollado una estrategia de precios escalonados para abordar diferentes segmentos del mercado: venta al por mayor a 0,14 USD por kg, volumen medio a 0,15 USD por kg y volumen pequeño a 0,16 USD por kg, lo que garantiza la accesibilidad y, al mismo tiempo, mantiene la rentabilidad en todos los segmentos. Esta estructura de precios, combinada con las ventajas económicas y de sostenibilidad del producto, posiciona la cáscara de plátano en polvo como una alternativa viable en el mercado de piensos para aves de corral. \n\nEste estudio se ha realizado en Etiopía, sin embargo, podría desarrollarse en cualquier otro país, ya que el consumo de banano es muy popular en todo el mundo, especialmente como tentempié infantil. Por lo tanto, las cáscaras de plátano son un residuo urbano en todo el mundo. Por otro lado, el pollo también es una carne popular cuyo consumo crece a medida que crece la población. La reducción de los residuos urbanos del banano como fuente de proteínas para la alimentación de los pollos parece ser una buena solución para ambas partes.	0.18	\N	\N	Desglose de materias primas y costos de procesamiento:\n\nMateria prima (cáscaras de plátano):\n\n\nCoste y mano de obra de recolección\nTransporte a la instalación\nCosto estimado: 0,02 a 0,03 dólares/kg (principalmente costos laborales, ya que se trata de material de desecho)\n\n\nCostos de procesamiento:\n\n\nSecado (secado al sol/aire):\n\n\nMano de obra para esparcir/recolectar: 0,01 dólares/kg\nMantenimiento del espacio de secado: 0,05 dólares/kg\n\n\nMolienda:\n\n\nConsumo de electricidad: 0,01 dólares/kg\nDepreciación del equipo: 0,01 dólares/kg\nMano de obra: 0,01 dólares/kg\n\n\nControl de calidad:\n\n\nPruebas y monitoreo: 0,01 dólares/kg\n\n\nEmbalaje y almacenamiento:\n\n\nMateriales y mano de obra: 0,01 dólares/kg\n\nCoste total estimado de producción:\n\nCostes directos: 0,075 a 0,085 dólares/kg\nGastos generales (15%): 0,011 a 0,013 dólares/kg\nTotal: 0,086-0,098 USD/kg (redondeado a 0,09 US$ por kg)	{"Alema Koudijs Feed","PLC Ethio-Feed","Gasco Trading PLC","Fábrica de piensos para animales Akaki","ELFORA Agroindustrias","Granjas Alema","Granjas Genesis","Empresas procesadoras de frutas etíopes"}	{"Banco Africano de Desarrollo","Grupo del Banco Mundial"}
41	160	3	0.08	\N	\N	A análise de mercado do pó de casca de banana como ingrediente de ração para aves revela um potencial significativo em vários segmentos, desde fabricantes comerciais de ração até pequenos agricultores com 100-500 aves. A crescente demanda de ração para aves da Etiópia apresenta uma oportunidade substancial, particularmente com a possibilidade de substituir 13 a 25% do milho nas formulações de ração. A posição competitiva do produto é fortalecida por sua vantagem de custo, oferecendo 5,84% de economia com 13% de reposição em comparação com a ração tradicional à base de milho ($0,19/kg), além de proporcionar benefícios ambientais por meio da redução de resíduos. O potencial de crescimento do mercado é impulsionado pelo aumento dos custos de alimentação, pela expansão do setor avícola e pelo aumento do foco em práticas sustentáveis de gerenciamento de resíduos. No entanto, o mercado enfrenta vários desafios, incluindo problemas de percepção de qualidade, a necessidade de cadeias de suprimentos consistentes e requisitos de educação de mercado. As restrições de crescimento giram principalmente em torno da disponibilidade sazonal, das limitações da capacidade de processamento e das necessidades de infraestrutura de distribuição. Uma estratégia de preços hierárquica foi desenvolvida para atender a diferentes segmentos de mercado: atacado a $0,14/kg, volume médio a $0,15/kg e pequeno volume a $0,16/kg, garantindo acessibilidade e mantendo a lucratividade em todos os segmentos. Essa estrutura de preços, combinada com as vantagens de custo e os benefícios de sustentabilidade do produto, posiciona o pó de casca de banana como uma alternativa viável no mercado de ração para aves. \n\nEste estudo foi realizado na Etiópia, no entanto, poderia ser desenvolvido em qualquer outro país, já que o consumo de banana é muito popular em todo o mundo, especialmente como lanche infantil. Portanto, as cascas de banana são um lixo urbano em todo o mundo. Por outro lado, o frango também é uma carne popular cujo consumo cresce à medida que a população cresce. Parece uma boa solução para ambos os lados, a redução dos resíduos da banana urbana como fonte de proteína para a alimentação de frangos.	0.18	\N	\N	Repartição dos custos de matéria-prima e processamento:\n\nMatéria-prima (cascas de banana):\n\n\nCusto de coleta/mão de obra\nTransporte para a instalação\nCusto estimado: $0,02-0,03/kg (principalmente custo de mão de obra, pois é material residual)\n\n\nCustos de processamento:\n\n\nSecagem (secagem ao sol/ar):\n\n\nMão de obra para espalhar/coletar: $0,01/kg\nManutenção do espaço de secagem: $0,005/kg\n\n\nMoagem:\n\n\nConsumo de eletricidade: $0,01/kg\nDepreciação do equipamento: $0,01/kg\nMão de obra: $0,01/kg\n\n\nControle de qualidade:\n\n\nTeste e monitoramento: $0,01/kg\n\n\nEmbalagem e armazenamento:\n\n\nMateriais e mão de obra: $0,01/kg\n\nCusto total estimado de produção:\n\nCustos diretos: $0,075-0,085/kg\nDespesas gerais (15%): $0,011-0,013/kg\nTotal: $0,086-0,098/kg (arredondado para $0,09/kg)	{"Alimentação de Alema Koudijs","PLC Ethio-Feed","Gasco Trading PLC","Fábrica de ração animal Akaki","ELFORA Agroindústrias","Fazendas Alema","Fazendas Genesis","Empresas etíopes de processamento de frutas"}	{"Banco Africano de Desenvolvimento","Grupo Banco Mundial"}
42	159	1	250	34	\N	MFSO occupies a niche position in the specialty oils market, with primary applications in cosmetics (40-50%), food (20-30%), and pharmaceuticals (15-20%). Current market prices range from $200-600/kg depending on volume and quality. The market shows strong growth potential (8-12% annually) driven by increasing demand for natural and sustainable ingredients, particularly in luxury cosmetics and functional foods. However, growth is constrained by limited supply, high production costs, and complex processing requirements. The market structure features few major producers with high entry barriers, suggesting opportunities for early movers who can establish reliable production and quality standards.	1	34	mL	Direct Production Costs (per kg of oil)\n\nRaw Material Costs\n\nMiracle fruit seeds: $80-120/kg of seeds\nCO2 consumption (including losses): $15-25/kg oil\nOther consumables: $10-15/kg oil\nEstimated seed-to-oil ratio: 8-12% yield\n\n\nProcessing Costs\n\nEnergy consumption: $30-40/kg oil\nLabor: $40-60/kg oil\nEquipment maintenance: $20-30/kg oil\nQuality control: $15-25/kg oil\n\n\n\nFixed Costs (Annual)\n\nCapital Investment\n\nEquipment depreciation: $50,000-100,000\nFacility costs: $30,000-50,000\nLaboratory equipment: $20,000-30,000\nSafety systems: $10,000-20,000\n\n\nOperational Overhead\n\nInsurance: $15,000-25,000\nCertifications: $10,000-20,000\nAdministrative costs: $20,000-30,000\nTraining: $5,000-10,000\n\n\n\nCost Variables\n\nScale Factors\n\nProduction volume\nFacility utilization rate\nBatch size optimization\nProcessing efficiency\nEquipment capacity\nLabor efficiency\n\n\nMarket Factors\n\nRaw material availability\nSeasonal variations\nEnergy costs\nLabor rates\nRegulatory requirements\nMarket demand\n\n\n\nTotal Cost Estimation\n\nSmall Scale Production (<100kg/year)\n\nProduction cost: $200-250/kg oil\nOverhead allocation: $80-100/kg oil\nTotal cost: $280-350/kg oil\n\n\nMedium Scale Production (100-500kg/year)\n\nProduction cost: $150-200/kg oil\nOverhead allocation: $50-70/kg oil\nTotal cost: $200-270/kg oil\n\n\nLarge Scale Production (>500kg/year)\n\nProduction cost: $120-150/kg oil\nOverhead allocation: $30-50/kg oil\nTotal cost: $150-200/kg oil\n\n\nDu, L., Shen, Y., Zhang, X., Prinyawiwatkul, W., & Xu, Z. (2014). Antioxidant-rich phytochemicals in miracle berry (Synsepalum dulcificum) and antioxidant activity of its extracts. Food chemistry, 153, 279-284.\n\nThis paper discusses the chemical composition of miracle fruit\nIncludes information about seed components\nMethods of extraction discussed\n\n\nGutiérrez, L. F., Ratti, C., & Belkacemi, K. (2008). Effects of drying method on the extraction yields and quality of oils from Quebec sea buckthorn (Hippophae rhamnoides L.) seeds and pulp. Food Chemistry, 106(3), 896-904.\n\nThough not specifically about miracle fruit, this paper provides comparable data on supercritical CO2 extraction\nIncludes cost analysis for similar botanical extraction\nTechnical parameters for supercritical extraction	{"Miracle Fruit Oil"}	\N
43	159	2	250	34	\N	MFSO ocupa una posición de nicho en el mercado de aceites especiales, con aplicaciones principales en cosméticos (40-50%), alimentos (20-30%) y productos farmacéuticos (15-20%). Los precios actuales del mercado oscilan entre 200 y 600 dólares por kg, según el volumen y la calidad. El mercado muestra un fuerte potencial de crecimiento (entre un 8 y un 12% anual) impulsado por la creciente demanda de ingredientes naturales y sostenibles, especialmente en los cosméticos de lujo y los alimentos funcionales. Sin embargo, el crecimiento se ve limitado por la oferta limitada, los altos costos de producción y los complejos requisitos de procesamiento. La estructura del mercado presenta a pocos productores importantes con altas barreras de entrada, lo que sugiere oportunidades para los pioneros que pueden establecer estándares de producción y calidad confiables.	1	34	mL	Costos directos de producción (por kg de petróleo)\n\nCostos de materias primas\n\nSemillas de frutas milagrosas: entre 80 y 120 dólares por kg de semillas\nConsumo de CO2 (incluidas las pérdidas): entre 15 y 25 dólares/kg de aceite\nOtros consumibles: entre 10 y 15 dólares por kg de aceite\nProporción estimada de semillas y aceite: rendimiento del 8 al 12%\n\n\nCostos de procesamiento\n\nConsumo de energía: entre 30 y 40 dólares/kg de petróleo\nMano de obra: entre 40 y 60 dólares/kg de petróleo\nMantenimiento del equipo: entre 20 y 30 dólares/kg de aceite\nControl de calidad: entre 15 y 25 dólares/kg de aceite\n\n\n\nCostos fijos (anuales)\n\nInversión de capital\n\nDepreciación del equipo: entre 50 000 y 100 000 dólares\nCostos de las instalaciones: entre 30 000 y 50 000 dólares\nEquipo de laboratorio: entre 20 000 y 30 000 dólares\nSistemas de seguridad: entre 10 000 y 20 000 dólares\n\n\nGastos operativos\n\nSeguro: entre 15 000 y 25 000 dólares\nCertificaciones: entre 10 000 y 20 000 dólares\nCostos administrativos: entre 20 000 y 30 000 dólares\nCapacitación: entre 5000 y 10 000 dólares\n\n\n\nVariables de costo\n\nFactores de escala\n\nVolumen de producción\nTasa de utilización de las instalaciones\nOptimización del tamaño de los lotes\nEficiencia de procesamiento\nCapacidad del equipo\nEficiencia laboral\n\n\nFactores del mercado\n\nDisponibilidad de materia prima\nVariaciones estacionales\nCostos de energía\nTasas laborales\nRequisitos reglamentarios\nDemanda del mercado\n\n\n\nEstimación del costo total\n\nProducción a pequeña escala (<100 kg/año)\n\nCoste de producción: 200-250 dólares/kg de aceite\nAsignación de gastos generales: 80 a 100 dólares/kg de petróleo\nCoste total: 280 a 350 dólares/kg de aceite\n\n\nProducción a mediana escala (100-500 kg/año)\n\nCoste de producción: entre 150 y 200 dólares/kg de aceite\nAsignación de gastos generales: 50 a 70 dólares/kg de petróleo\nCoste total: 200 a 270 dólares/kg de aceite\n\n\nProducción a gran escala (> 500 kg/año)\n\nCoste de producción: entre 120 y 150 dólares por kg de aceite\nAsignación de gastos generales: entre 30 y 50 dólares/kg de petróleo\nCoste total: entre 150 y 200 dólares/kg de aceite\n\n\nDu, L., Shen, Y., Zhang, X., Prinyawiwatkul, W. y Xu, Z. (2014). Fitoquímicos ricos en antioxidantes en la baya milagrosa (Synsepalum dulcificum) y actividad antioxidante de sus extractos. Química alimentaria, 153, 279-284.\n\nEste artículo analiza la composición química de la fruta milagrosa\nIncluye información sobre los componentes de las semillas\nSe discuten los métodos de extracción\n\n\nGutiérrez, L. F., Ratti, C. y Belkacemi, K. (2008). Efectos del método de secado sobre los rendimientos de extracción y la calidad de los aceites de las semillas y la pulpa del espino amarillo de Quebec (Hippophae rhamnoides L.). Química alimentaria, 106 (3), 896-904.\n\nAunque no se refiere específicamente a la fruta milagrosa, este artículo proporciona datos comparables sobre la extracción de CO2 supercrítico\nIncluye un análisis de costos para una extracción botánica similar\nParámetros técnicos para la extracción supercrítica	{"Aceite de fruta milagrosa"}	\N
44	159	3	250	34	\N	A MFSO ocupa uma posição de nicho no mercado de óleos especiais, com aplicações primárias em cosméticos (40-50%), alimentos (20-30%) e produtos farmacêuticos (15-20%). Os preços atuais do mercado variam de $200-600/kg, dependendo do volume e da qualidade. O mercado mostra um forte potencial de crescimento (8 a 12% ao ano), impulsionado pela crescente demanda por ingredientes naturais e sustentáveis, particularmente em cosméticos de luxo e alimentos funcionais. No entanto, o crescimento é limitado pela oferta limitada, altos custos de produção e requisitos complexos de processamento. A estrutura do mercado apresenta poucos grandes produtores com altas barreiras de entrada, sugerindo oportunidades para os pioneiros que podem estabelecer padrões confiáveis de produção e qualidade.	1	34	mL	Custos diretos de produção (por kg de óleo)\n\nCustos de matéria-prima\n\nSementes de frutas milagrosas: $80-120/kg de sementes\nConsumo de CO2 (incluindo perdas): $15-25/kg de óleo\nOutros consumíveis: $10-15/kg de óleo\nProporção estimada de semente/óleo: 8-12% de rendimento\n\n\nCustos de processamento\n\nConsumo de energia: $30-40/kg de óleo\nMão de obra: $40-60/kg de óleo\nManutenção de equipamentos: $20-30/kg de óleo\nControle de qualidade: $15-25/kg de óleo\n\n\n\nCustos fixos (anuais)\n\nInvestimento de capital\n\nDepreciação do equipamento: $50.000-100.000\nCustos das instalações: $30.000-50.000\nEquipamento de laboratório: $20.000-30.000\nSistemas de segurança: $10.000 a 20.000\n\n\nSobrecarga operacional\n\nSeguro: $15.000 a 25.000\nCertificações: $10.000-20.000\nCustos administrativos: $20.000-30.000\nTreinamento: $5.000-10.000\n\n\n\nVariáveis de custo\n\nFatores de escala\n\nVolume de produção\nTaxa de utilização da instalação\nOtimização do tamanho do lote\nEficiência de processamento\nCapacidade do equipamento\nEficiência trabalhista\n\n\nFatores de mercado\n\nDisponibilidade de matéria-prima\nVariações sazonais\nCustos de energia\nTaxas trabalhistas\nRequisitos regulatórios\nDemanda do mercado\n\n\n\nEstimativa de custo total\n\nProdução em pequena escala (<100kg/ano)\n\nCusto de produção: $200-250/kg de óleo\nAlocação de despesas gerais: $80-100/kg de óleo\nCusto total: $280-350/kg de óleo\n\n\nProdução em média escala (100-500kg/ano)\n\nCusto de produção: $150-200/kg de óleo\nAlocação de despesas gerais: $50-70/kg de óleo\nCusto total: $200-270/kg de óleo\n\n\nProdução em grande escala (> 500kg/ano)\n\nCusto de produção: $120-150/kg de óleo\nAlocação de despesas gerais: $30-50/kg de óleo\nCusto total: $150-200/kg de óleo\n\n\nDu, L., Shen, Y., Zhang, X., Prinyawiwatkul, W. e Xu, Z. (2014). Fitoquímicos ricos em antioxidantes na baga milagrosa (Synsepalum dulcificum) e atividade antioxidante de seus extratos. Química alimentar, 153, 279-284.\n\nEste artigo discute a composição química da fruta milagrosa\nInclui informações sobre os componentes da semente\nMétodos de extração discutidos\n\n\nGutiérrez, L. F., Ratti, C. e Belkacemi, K. (2008). Efeitos do método de secagem nos rendimentos de extração e na qualidade dos óleos das sementes e polpa de espinheiro marítimo de Quebec (Hippophae rhamnoides L.). Química de Alimentos, 106 (3), 896-904.\n\nEmbora não seja especificamente sobre frutas milagrosas, este artigo fornece dados comparáveis sobre extração supercrítica de CO2\nInclui análise de custo para extração botânica similar\nParâmetros técnicos para extração supercrítica	{"Óleo de frutas milagrosas"}	\N
45	168	1	32	30	Metro Lineal	The demand for sustainable textiles is increasing due to environmental regulations and consumer awareness, Competitiveness depends on cost-efficiency, quality, and scalability, Market entry opportunities exist in eco-fashion, biodegradable packaging, and technical textiles.	\N	\N	\N	A breakdown of costs includes: Raw material procurement (cogollo collection), Processing (fiber extraction, treatment, blending with cotton), Labor and logistics, Energy and water usage, Equipment maintenance.	{Pyratex,Piñatex,"Ananas Anam","Orange Fiber"}	{"Potential Donors and Financing Institutions: CI Ventures",NESsT,"BID Lab","Regenerative Fund","Kering Fund for Nature","Inditex Sustainability Innovation Fund","as well as other fashion brand funds supporting sustainable textile initiatives."}
46	168	2	32	30	Metro Lineal	La demanda de textiles sostenibles está aumentando debido a las regulaciones ambientales y la conciencia de los consumidores. La competitividad depende de la rentabilidad, la calidad y la escalabilidad. Existen oportunidades de entrada en el mercado en la moda ecológica, los envases biodegradables y los textiles técnicos.	\N	\N	\N	Un desglose de los costos incluye: adquisición de materia prima (recolección de cogollo), procesamiento (extracción de fibra, tratamiento, mezcla con algodón), mano de obra y logística, uso de energía y agua, mantenimiento del equipo.	{Piratex,Piñatex,"Ananas Anam","Fibra naranja"}	{"Posibles donantes e instituciones financieras: CI Ventures",NESsT,"Laboratorio BID","Fondo regenerativo","Fondo Kering para la Naturaleza","Fondo de Innovación y Sostenibilidad de Inditex","así como otros fondos de marcas de moda que apoyan iniciativas textiles sostenibles."}
47	168	3	32	30	Metro Lineal	A demanda por têxteis sustentáveis está aumentando devido às regulamentações ambientais e à conscientização do consumidor. A competitividade depende da relação custo-eficiência, qualidade e escalabilidade. Existem oportunidades de entrada no mercado de moda ecológica, embalagens biodegradáveis e têxteis técnicos.	\N	\N	\N	Uma análise dos custos inclui: aquisição de matéria-prima (coleta de cogollo), processamento (extração de fibras, tratamento, mistura com algodão), mão de obra e logística, uso de energia e água, manutenção de equipamentos.	{Piratex,Piñatex,"Abacaxi Anam","Fibra de laranja"}	{"Potenciais doadores e instituições financeiras: CI Ventures",NessT,"Laboratório BID","Fundo Regenerativo","Fundo Kering para a Natureza","Fundo de Inovação em Sustentabilidade da Inditex","bem como outros fundos de marcas de moda que apoiam iniciativas têxteis sustentáveis."}
48	167	1	32	30	Metro Lineal	The demand for sustainable textiles is increasing due to environmental regulations and consumer awareness, Competitiveness depends on cost-efficiency, quality, and scalability, Market entry opportunities exist in eco-fashion, biodegradable packaging, and technical textiles.	\N	\N	\N	A breakdown of costs includes: Raw material procurement (cogollo collection), Processing (fiber extraction, treatment, blending with cotton), Labor and logistics, Energy and water usage, Equipment maintenance	{Pyratex,Piñatex,"Ananas Anam","Orange Fiber"}	{"Potential Donors and Financing Institutions: CI Ventures",NESsT,"BID Lab","Regenerative Fund","Kering Fund for Nature","Inditex Sustainability Innovation Fund","as well as other fashion brand funds supporting sustainable textile initiatives."}
49	167	2	32	30	Metro Lineal	La demanda de textiles sostenibles está aumentando debido a las regulaciones ambientales y la conciencia de los consumidores. La competitividad depende de la rentabilidad, la calidad y la escalabilidad. Existen oportunidades de entrada en el mercado en la moda ecológica, los envases biodegradables y los textiles técnicos.	\N	\N	\N	Un desglose de los costos incluye: adquisición de materia prima (recolección de cogollo), procesamiento (extracción de fibra, tratamiento, mezcla con algodón), mano de obra y logística, uso de energía y agua, mantenimiento del equipo	{Piratex,Piñatex,"Ananas Anam","Fibra naranja"}	{"Posibles donantes e instituciones financieras: CI Ventures",NESsT,"Laboratorio BID","Fondo regenerativo","Fondo Kering para la Naturaleza","Fondo de Innovación y Sostenibilidad de Inditex","así como otros fondos de marcas de moda que apoyan iniciativas textiles sostenibles."}
50	167	3	32	30	Metro Lineal	A demanda por têxteis sustentáveis está aumentando devido às regulamentações ambientais e à conscientização do consumidor. A competitividade depende da relação custo-eficiência, qualidade e escalabilidade. Existem oportunidades de entrada no mercado de moda ecológica, embalagens biodegradáveis e têxteis técnicos.	\N	\N	\N	Uma análise dos custos inclui: aquisição de matéria-prima (coleta de cogollo), processamento (extração de fibras, tratamento, mistura com algodão), mão de obra e logística, uso de energia e água, manutenção de equipamentos	{Piratex,Piñatex,"Abacaxi Anam","Fibra de laranja"}	{"Potenciais doadores e instituições financeiras: CI Ventures",NessT,"Laboratório BID","Fundo Regenerativo","Fundo Kering para a Natureza","Fundo de Inovação em Sustentabilidade da Inditex","bem como outros fundos de marcas de moda que apoiam iniciativas têxteis sustentáveis."}
51	166	1	32	30	Metro Lineal	The demand for sustainable textiles is increasing due to environmental regulations and consumer awareness, Competitiveness depends on cost-efficiency, quality, and scalability, Market entry opportunities exist in eco-fashion, biodegradable packaging, and technical textiles.	\N	\N	\N	A breakdown of costs includes: Raw material procurement (cogollo collection), Processing (fiber extraction, treatment, blending with cotton), Labor and logistics, Energy and water usage, Equipment maintenance	{Pyratex,Piñatex,"Ananas Anam","Orange Fiber"}	{"Potential Donors and Financing Institutions: CI Ventures",NESsT,"BID Lab","Regenerative Fund","Kering Fund for Nature","Inditex Sustainability Innovation Fund","as well as other fashion brand funds supporting sustainable textile initiatives."}
52	166	2	32	30	Metro Lineal	La demanda de textiles sostenibles está aumentando debido a las regulaciones ambientales y la conciencia de los consumidores. La competitividad depende de la rentabilidad, la calidad y la escalabilidad. Existen oportunidades de entrada en el mercado en la moda ecológica, los envases biodegradables y los textiles técnicos.	\N	\N	\N	Un desglose de los costos incluye: adquisición de materia prima (recolección de cogollo), procesamiento (extracción de fibra, tratamiento, mezcla con algodón), mano de obra y logística, uso de energía y agua, mantenimiento del equipo	{Piratex,Piñatex,"Ananas Anam","Fibra naranja"}	{"Posibles donantes e instituciones financieras: CI Ventures",NESsT,"Laboratorio BID","Fondo regenerativo","Fondo Kering para la Naturaleza","Fondo de Innovación y Sostenibilidad de Inditex","así como otros fondos de marcas de moda que apoyan iniciativas textiles sostenibles."}
53	166	3	32	30	Metro Lineal	A demanda por têxteis sustentáveis está aumentando devido às regulamentações ambientais e à conscientização do consumidor. A competitividade depende da relação custo-eficiência, qualidade e escalabilidade. Existem oportunidades de entrada no mercado de moda ecológica, embalagens biodegradáveis e têxteis técnicos.	\N	\N	\N	Uma análise dos custos inclui: aquisição de matéria-prima (coleta de cogollo), processamento (extração de fibras, tratamento, mistura com algodão), mão de obra e logística, uso de energia e água, manutenção de equipamentos	{Piratex,Piñatex,"Abacaxi Anam","Fibra de laranja"}	{"Potenciais doadores e instituições financeiras: CI Ventures",NessT,"Laboratório BID","Fundo Regenerativo","Fundo Kering para a Natureza","Fundo de Inovação em Sustentabilidade da Inditex","bem como outros fundos de marcas de moda que apoiam iniciativas têxteis sustentáveis."}
54	170	1	11	34	kg	AWÁ Nutrition focuses on expanding into high-potential international markets for plant-based proteins and functional foods. Global plant protein markets are projected to grow at a CAGR of 10.7% through 2028, driven by increasing consumer demand for natural, sustainable nutrition. Target markets include Panama, UAE, Saudi Arabia, Colombia, and Germany, selected based on market size, purchasing power, regulatory feasibility, and consumer trends. AWÁ has successfully entered Panama through Grupo Rey, with national distribution and strong marketing execution. In the UAE, AWÁ showcased at Organic & Natural Expo Dubai 2024 and held strategic B2B meetings.	15	34	kg	Raw materials represent approximately 50% of total costs, due to the premium price of sacha inchi and lupin. Specialized machinery accounts for 20%, while direct labor and R&D services make up 10%. Packaging and logistics represent 8%, quality control (lab tests, detectors, traceability) 7%, and administrative costs, including certifications and compliance, 5%. This cost structure reflects the complexity of working with high-value, underutilized crops while ensuring product quality and market competitiveness.	{Vega,Orgain,"Garden of Life",Kos,Kachava}	{"Inter-American Development Bank",GIZ,"Municipio de Quito (Conquito)"}
55	170	2	11	34	kg	AWÁ Nutrition se centra en expandirse a mercados internacionales de alto potencial para proteínas de origen vegetal y alimentos funcionales. Se prevé que los mercados mundiales de proteínas vegetales crezcan a una tasa compuesta anual del 10,7% hasta 2028, impulsados por la creciente demanda de los consumidores de una nutrición natural y sostenible. Los mercados objetivo incluyen Panamá, los Emiratos Árabes Unidos, Arabia Saudita, Colombia y Alemania, seleccionados en función del tamaño del mercado, el poder adquisitivo, la viabilidad regulatoria y las tendencias de los consumidores. AWÁ ha ingresado con éxito a Panamá a través de Grupo Rey, con una distribución nacional y una sólida ejecución de marketing. En los Emiratos Árabes Unidos, AWÁ participó en la Organic & Natural Expo Dubai 2024 y celebró reuniones estratégicas entre empresas.	15	34	kg	Las materias primas representan aproximadamente el 50% de los costos totales, debido al elevado precio del sacha inchi y el altramuz. La maquinaria especializada representa el 20%, mientras que la mano de obra directa y los servicios de I+D representan el 10%. El embalaje y la logística representan el 8%, el control de calidad (pruebas de laboratorio, detectores, trazabilidad) el 7% y los costos administrativos, incluidas las certificaciones y el cumplimiento, el 5%. Esta estructura de costos refleja la complejidad de trabajar con cultivos de alto valor e infrautilizados, al tiempo que garantiza la calidad del producto y la competitividad en el mercado.	{Vega,Organiza,"Jardín de la vida",Kos,Kachava}	{"Banco Interamericano de Desarrollo",GIZ,"Municipio de Quito (Conquito)"}
56	170	3	11	34	kg	A AWÁ Nutrition se concentra na expansão para mercados internacionais de alto potencial de proteínas vegetais e alimentos funcionais. Projeta-se que os mercados globais de proteína vegetal cresçam a um CAGR de 10,7% até 2028, impulsionados pela crescente demanda dos consumidores por nutrição natural e sustentável. Os mercados-alvo incluem Panamá, Emirados Árabes Unidos, Arábia Saudita, Colômbia e Alemanha, selecionados com base no tamanho do mercado, poder de compra, viabilidade regulatória e tendências de consumo. A AWÁ entrou com sucesso no Panamá por meio do Grupo Rey, com distribuição nacional e forte execução de marketing. Nos Emirados Árabes Unidos, a AWÁ se apresentou na Organic & Natural Expo Dubai 2024 e realizou reuniões estratégicas B2B.	15	34	kg	As matérias-primas representam aproximadamente 50% dos custos totais, devido ao preço premium do sacha inchi e do tremoço. O maquinário especializado representa 20%, enquanto a mão de obra direta e os serviços de P&D representam 10%. A embalagem e a logística representam 8%, o controle de qualidade (testes laboratoriais, detectores, rastreabilidade) 7% e os custos administrativos, incluindo certificações e conformidade, 5%. Essa estrutura de custos reflete a complexidade de trabalhar com culturas de alto valor e subutilizadas, garantindo a qualidade do produto e a competitividade no mercado.	{Vega,Orgain,"Jardim da Vida",Kos,Kachava}	{"Banco Interamericano de Desenvolvimento",GIZ,"Município de Quito (Conquito)"}
57	220	1	3	34	lt	The product is an instant-reconstitution, natural powder beverage made from quinoa and açaí. While the global plant-based beverage market is crowded, particularly in Europe, few competitors offer a product with comparable protein and antioxidant content. None currently offer an instant powder formula combining both quinoa and açaí. This positions the product as unique and without direct competition for the moment. The currently value of vegetal beverage is ~$26–33 billion, projected to reach ~$47–54 billion by 2030–2032. with a Strong annual growth (CAGR: 10.9–12.4%).\nAs an example, Europe: Mature market (~$9.8 billion, 28% global share). Consumers prioritize organic, natural, and sustainable products; North America: Largest regional share (42%). 74% of US consumers actively seek dairy alternatives. and Asia-Pacific: Fastest-growing, driven by lactose intolerance (68% global prevalence).\n\nOur patented-pending enzymatic process stabilizes the liquid early, preserving nutrients before conversion into an instantly soluble powder, energy-efficient. Furthermore, consumers seek minimally processed, instantly soluble options without artificial ingredients, our clean label is another plus.\n\nBoth inputs are entirely Bolivian. Quinoa is organically farmed in the high-Andes protecting wetlands; açaí is harvested through Amazonian agroforestry, preserving forest cover and biodiversity. In conclusion, major global players exist, but quinoa-based beverages remain a niche segment. The instant quinoa-açaí powder with high protein and antioxidants occupies a unique, uncontested position.	4	34	lt	Processing Equipment: Spray Dryer\n1. Spray drying is the core transformation technology for converting liquid into instant powder. Costs vary significantly by scale and origin,\nand goes from 2000 $us a small scale to a Larger capacity spray dryers can reach ~$120,000, depending on automation and throughput . Spray drying is energy-intensive. Novel steam-based systems claim up to 65% energy cost savings compared to conventional thermal drying, which could significantly impact long-term operating expenses .\n\n2. Packaging Equipment – Tetra Pak Aseptic Filling\nHigh-tech liquid packaging is a critical bottleneck and major capital investment, prices for Tetra Pak-compatible equipment range from $115,000–$220,000 for fully automatic aseptic lines with higher capacity and sterilization features .However, there are supplier alternatives: Indian and Chinese manufacturers offer aseptic fillers at 30–50% lower CAPEX than European equivalents. \nCapacity range: Industrial units typically handle 2,000 6,000 cartons per hour, with shelf life up to 12 months for aseptic filling .\n\n3. Raw Materials= Quinoa\nQuinoa is the stable, established input in your supply chain: Current EU import price: Average €2.41/kg (~$2.60/kg) .\nMarket context: Bolivian quinoa exports to the EU increased 19.1% in 2025/26, demonstrating strong export experience .\n\n4. Raw Materials = Açaí (Bolivian)\nAçaí represents the greater supply chain challenge:\nMarket availability: Bolivia has a developing açaí market with products available in frozen puree, powdered, and extract forms . Cost drivers: The cold chain remains under organization, and producers are still strengthening their operations. This creates potential volatility and higher logistics costs compared to established supply chains.However, we will buy from the Bolivian Food Company (EBA in Spanish), that buys from local associations and transform it in powder, this seems the best option for product raw material.\n\n Summary\nCost Category\tEstimated Range\tKey Considerations\nSpray Dryer (CAPEX)\t$2,000 – $120,000\tScale dependent; energy efficiency impacts long-term OPEX\nTetra Pak Filler (CAPEX) $1,100 – $220,000\tAseptic capability critical; Indian/Chinese alternatives offer cost savings\nQuinoa (Raw Material)\t~$2.60/kg\tStable supply; transport costs increased post-fuel subsidy removal\nAçaí (Raw Material)\tOther: Cold chain logistics and producer organization are key cost variables; personal and other material (heat incubators, bots, etc).	{"There are several companies that produces similar but not the same",Oatley,"Bolthouse Farms",NUWI}	{"Inter-American development bank","Andean forest biotech"}
58	220	2	3	34	lt	El producto es una bebida en polvo natural de reconstitución instantánea hecha de quinua y açaí. Si bien el mercado mundial de bebidas de origen vegetal está abarrotado, especialmente en Europa, pocos competidores ofrecen un producto con un contenido comparable de proteínas y antioxidantes. Actualmente, ninguno ofrece una fórmula instantánea en polvo que combine quinua y açaí. Esto posiciona al producto como único y sin competencia directa por el momento. El valor actual de las bebidas vegetales oscila entre 26 y 33 000 millones de dólares, y se prevé que alcance entre 47 y 54 000 millones de dólares en 2030-2032, con un fuerte crecimiento anual (tasa compuesta anual: del 10,9 al 12,4%).\nPor ejemplo, Europa: mercado maduro (aproximadamente 9 800 millones de dólares, 28% de cuota global). Los consumidores dan prioridad a los productos orgánicos, naturales y sostenibles; América del Norte: la mayor proporción regional (42%). El 74% de los consumidores estadounidenses buscan activamente alternativas a los productos lácteos. Y Asia y el Pacífico: la región de mayor crecimiento, impulsada por la intolerancia a la lactosa (prevalencia mundial del 68%).\n\nNuestro proceso enzimático, pendiente de patente, estabiliza el líquido de forma temprana, preservando los nutrientes antes de convertirlos en un polvo soluble al instante y de bajo consumo energético. Además, los consumidores buscan opciones mínimamente procesadas y solubles al instante sin ingredientes artificiales; nuestra etiqueta limpia es otra ventaja.\n\nAmbos insumos son totalmente bolivianos. La quinua se cultiva orgánicamente en los altos Andes para proteger los humedales; el açaí se cosecha mediante la agrosilvicultura amazónica, preservando la cubierta forestal y la biodiversidad. En conclusión, existen importantes actores mundiales, pero las bebidas a base de quinua siguen siendo un segmento de nicho. El polvo instantáneo de quinoa y açaí con alto contenido de proteínas y antioxidantes ocupa una posición única e indiscutible.	4	34	lt	Equipo de procesamiento: secador por pulverización\n1. El secado por pulverización es la tecnología de transformación central para convertir el líquido en polvo instantáneo. Los costos varían significativamente según la escala y el origen,\nLos secadores por atomización van desde los 2000 dólares estadounidenses en pequeña escala hasta los más grandes. Los secadores por pulverización pueden llegar a unos 120 000 dólares, según la automatización y el rendimiento. El secado por pulverización consume mucha energía. Los nuevos sistemas a base de vapor suponen un ahorro energético de hasta un 65% en comparación con el secado térmico convencional, lo que podría repercutir considerablemente en los gastos operativos a largo plazo.\n\n2. Equipo de envasado: llenado aséptico de Tetra Pak\nEl envasado de líquidos de alta tecnología es un obstáculo fundamental y una importante inversión de capital. Los precios de los equipos compatibles con Tetra Pak oscilan entre 115 000 y 220 000 dólares para las líneas asépticas totalmente automáticas con mayor capacidad y funciones de esterilización. Sin embargo, existen alternativas de proveedores: los fabricantes indios y chinos ofrecen llenadoras asépticas con un gasto de capital entre un 30 y un 50% más bajo que sus equivalentes europeos. \nRango de capacidad: las unidades industriales suelen manipular entre 2000 y 6000 cajas por hora, con una vida útil de hasta 12 meses para el llenado aséptico.\n\n3. Materias primas = quinua\nLa quinua es el insumo estable y establecido de su cadena de suministro: precio actual de importación de la UE: media de 2,41 €/kg (unos 2,60 dólares/kg).\nContexto del mercado: las exportaciones de quinua boliviana a la UE aumentaron un 19,1% en 2025/26, lo que demuestra una sólida experiencia exportadora.\n\n4. Materias primas = Açaí (boliviano)\nEl açaí representa el mayor desafío de la cadena de suministro:\nDisponibilidad de mercado: Bolivia tiene un mercado de açaí en desarrollo con productos disponibles en forma de puré, polvo y extracto congelado. Factores que impulsan los costos: La cadena de frío sigue siendo organizada y los productores siguen reforzando sus operaciones. Esto genera una volatilidad potencial y mayores costos logísticos en comparación con las cadenas de suministro establecidas. Sin embargo, compraremos a la Empresa Boliviana de Alimentos (EBA), que compra a asociaciones locales y lo transforma en polvo, que parece ser la mejor opción para la materia prima del producto.\n\n Resumen\nConsideraciones clave sobre el rango estimado de la categoría de costo\nSecador por atomización (CAPEX) de 2000 a 120 000 dólares Depende de la escala; la eficiencia energética repercute en los gastos operativos a largo plazo\nTetra Pak Filler (CAPEX) de 1100 a 220 000 dólares. Capacidad aséptica crítica; las alternativas indias y chinas permiten ahorrar costos\nQuinua (materia prima) aproximadamente 2,60 dólares/kg Suministro estable; los costos de transporte aumentaron después de la eliminación del subsidio al combustible\nAçaí (materia prima) Otros: La logística de la cadena de frío y la organización de los productores son variables clave en cuanto a costos; material personal y de otro tipo (incubadoras de calor, robots, etc.).	{"Hay varias empresas que producen productos similares pero no iguales",Oatley,"Granjas Bolthouse",NUWI}	{"Banco Interamericano de Desarrollo","Biotecnología de los bosques andinos"}
59	220	3	3	34	lt	O produto é uma bebida em pó natural de reconstituição instantânea feita de quinoa e açaí. Embora o mercado global de bebidas à base de plantas esteja lotado, principalmente na Europa, poucos concorrentes oferecem um produto com conteúdo comparável de proteínas e antioxidantes. Atualmente, nenhum oferece uma fórmula instantânea em pó combinando quinoa e açaí. Isso posiciona o produto como único e sem concorrência direta no momento. O valor atual da bebida vegetal é de ~ $26—33 bilhões, projetado para atingir ~ $47—54 bilhões em 2030—2032. com um forte crescimento anual (CAGR: 10,9— 12,4%).\nComo exemplo, Europa: mercado maduro (~ $9,8 bilhões, 28% de participação global). Os consumidores priorizam produtos orgânicos, naturais e sustentáveis; América do Norte: maior participação regional (42%). 74% dos consumidores dos EUA buscam ativamente alternativas aos laticínios. e Ásia-Pacífico: crescimento mais rápido, impulsionado pela intolerância à lactose (prevalência global de 68%).\n\nNosso processo enzimático patenteado e pendente estabiliza o líquido precocemente, preservando os nutrientes antes da conversão em um pó instantaneamente solúvel, com eficiência energética. Além disso, os consumidores buscam opções minimamente processadas e instantaneamente solúveis sem ingredientes artificiais. Nosso rótulo limpo é outra vantagem.\n\nAmbos os insumos são inteiramente bolivianos. A quinoa é cultivada organicamente nos Altos Andes, protegendo áreas úmidas; o açaí é colhido por meio da agrossilvicultura amazônica, preservando a cobertura florestal e a biodiversidade. Em conclusão, existem grandes players globais, mas as bebidas à base de quinoa continuam sendo um segmento de nicho. O pó instantâneo de quinoa-açaí com alto teor de proteína e antioxidantes ocupa uma posição única e incontestável.	4	34	lt	Equipamento de processamento: secador por pulverização\n1. A secagem por pulverização é a principal tecnologia de transformação para converter líquido em pó instantâneo. Os custos variam significativamente de acordo com a escala e a origem,\ne vai de 2.000$ em pequena escala para secadores por pulverização de maior capacidade podem chegar a ~ $120.000, dependendo da automação e do rendimento. A secagem por pulverização consome muita energia. Novos sistemas baseados em vapor garantem até 65% de economia de energia em comparação com a secagem térmica convencional, o que pode impactar significativamente as despesas operacionais de longo prazo.\n\n2. Equipamento de embalagem — Tetra Pak Aseptic Filling\nA embalagem de líquidos de alta tecnologia é um gargalo crítico e um grande investimento de capital. Os preços dos equipamentos compatíveis com a Tetra Pak variam de $115.000 a $220.000 para linhas assépticas totalmente automáticas com maior capacidade e características de esterilização. No entanto, existem alternativas de fornecedores: fabricantes indianos e chineses oferecem enchimentos assépticos com CAPEX 30 a 50% menor do que os equivalentes europeus. \nFaixa de capacidade: As unidades industriais normalmente lidam com 2.000 6.000 caixas por hora, com prazo de validade de até 12 meses para envase asséptico.\n\n3. Matérias-primas = Quinoa\nA quinoa é o insumo estável e estabelecido em sua cadeia de suprimentos: Preço atual de importação da UE: média de €2,41/kg (~ $2,60/kg).\nContexto de mercado: as exportações bolivianas de quinoa para a UE aumentaram 19,1% em 2025/26, demonstrando uma forte experiência de exportação.\n\n4. Matérias-primas = Açaí (boliviano)\nO açaí representa o maior desafio da cadeia de suprimentos:\nDisponibilidade de mercado: A Bolívia tem um mercado de açaí em desenvolvimento com produtos disponíveis nas formas de purê congelado, em pó e extrato. Geradores de custos: a cadeia de frio permanece organizada e os produtores ainda estão fortalecendo suas operações. Isso cria uma volatilidade potencial e maiores custos logísticos em comparação com as cadeias de suprimentos estabelecidas. No entanto, compraremos da Bolivian Food Company (EBA em espanhol), que compra de associações locais e a transforma em pó, essa parece a melhor opção para matéria-prima do produto.\n\n Resumo\nCategoria de custo: intervalo estimado: principais considerações\nSecador por pulverização (CAPEX), de $2.000 a $120.000, depende da escala; a eficiência energética afeta o OPEX a longo prazo\nTetra Pak Filler (CAPEX) $1.100 — $220.000 Capacidade asséptica crítica; alternativas indianas/chinesas oferecem economia de custos\nQuinoa (matéria-prima) ~ $2,60/kg Fornecimento estável; custos de transporte aumentaram após a remoção do subsídio de combustível\nAçaí (matéria-prima) Outros: A logística da cadeia de frio e a organização do produtor são as principais variáveis de custo; materiais pessoais e outros (incubadoras de calor, bots, etc.).	{"Existem várias empresas que produzem produtos semelhantes, mas não iguais",Oatley,"Fazendas Bolthouse",NUWI}	{"Banco interamericano de desenvolvimento","Biotecnologia florestal andina"}
60	219	1	4	30	m3	The market for comprehensive wastewater management has increased due to the requirement of environmental regulations, and as a result the demand for the implementation of wastewater treatment plants increased, with the agri-food sector being the most supervised and sometimes sanctioned. In addition, corporations are looking for technologies that provide them with a return on investment and that comply with obtaining clean water, being an excellent opportunity for our business model.	9.5	30	m3	The requirements are: Acquisition of raw materials (broom and/or palm fiber), supplies (compost bags, flour sacks, twine, earthworms, microbial consortium, Hermetia illucens larvae, earthworms), equipment and durable goods (multiparameter, rotary screen, shredder, motor cultivator, control board with variable frequency drives, pH and soil moisture sensors), electrical fluid, equipment maintenance, labor and logistics.	{AQUALIMPIA,RECASA,"SPENA GROUP",SYNERTECH}	{"IT PRODUCES",MINAM,GIZ,BID,"WORLD BANK",OAS,PROINNOVATE,"EUROPEAN UNION"}
61	219	2	4	30	m3	El mercado de gestión integral de agua residuales ha aumentado debido a la exigencia de la normativa ambiental, como consecuencia aumentó la demanda de implementación de plantas de tratamiento de aguas residuales, siendo el sector agroalimentario las más fiscalizadas y en ocasiones sancionadas. Asimismo, los corporativos buscan tecnologías que les brinde un retorno de la inversión y que cumplan con obtener agua limpia, siendo una excelente oportunidad para nuestro modelo de negocio.	9.5	30	m3	Los requerimientos son: Adquisición de materia prima (escobajo y/o fibra de palma), insumos (costales para abono, costales para harina, hilo pabilo, lombrices de tierra, consorcio microbiano, larvas de Hermetia illucens, lombrices de tierra), equipos y bienes duraderos (multiparámetro, zaranda rotativa, trituradora, motocultor, tablero de control con variadores de frecuencia, sensores de pH y humedad de suelo) fluido eléctrico, mantenimiento de equipos, mano de obra y logística.	{AQUALIMPIA,RECASA,"SPENA GROUP",SYNERTECH}	{PRODUCE,MINAM,GIZ,BID,"BANCO MUNDIAL",OEA,PROINNOVATE,"UNIÓN EUROPEA"}
62	219	3	4	30	m3	O mercado de gerenciamento abrangente de águas residuais aumentou devido à exigência de regulamentações ambientais e, como resultado, a demanda pela implementação de estações de tratamento de águas residuais aumentou, com o setor agroalimentar sendo o mais supervisionado e às vezes sancionado. Além disso, as empresas buscam tecnologias que lhes proporcionem um retorno sobre o investimento e que estejam em conformidade com a obtenção de água limpa, sendo uma excelente oportunidade para nosso modelo de negócios.	9.5	30	m3	Os requisitos são: aquisição de matérias-primas (fibra de vassoura e/ou palma), suprimentos (sacos de compostagem, sacos de farinha, barbante, minhocas, consórcio microbiano, larvas de Hermetia illucens, minhocas), equipamentos e bens duráveis (multiparâmetros, peneira rotativa, triturador, motocultivador, placa de controle com inversores de frequência, sensores de pH e umidade do solo), fluido elétrico, manutenção de equipamentos, mão de obra e logística.	{AQUALIMPIA,RECASA,"GRUPO SPENA","TECNOLOGIA DE SINERGIA"}	{PRODUZ,MINAM,GIZ,LICITAR,"BANCO MUNDIAL",OAS,PROINOVAR,"UNIÃO EUROPÉIA"}
63	211	1	17.65	34	kg	The P sanguineus Technology Transfer Package (PTT) is developed within a high-value opportunity for the cosmetics industry, especially in the premium/clean beauty segment. This sector, valued at $117.8 billion in 2024, has a consumer base of more than 47.1 billion dollars who prioritize natural, sustainable and ethical formulations. Within this macro-segment, the mycocosmetics niche, based on fungal metabolites with dermatological properties, projects growth to 2.8 billion USD by 2030, driven by the demand for exclusive and biosecure ingredients. PTT addresses a critical gap, where 97% of the fungal kingdom remains unexplored, representing a chemodiverse reservoir of approximately 4.85 million species with untapped bioactive potential. This lack of ethical and technological access limits innovation and causes the commoditization of natural cosmetics brands, dependent on a small range of species. Symbiont's biotechnology pipeline offers a structured response to this inefficiency through a model of fungal ethnobioprospecting and convergent biotechnology, aimed at transforming biodiversity into patentable and traceable bioactives. Its value proposition is based on the integration of indigenous Amazonian communities into the value chain as knowledge actors, where metabolomic analyses make it possible to translate local knowledge into a technical language compatible with responsible marketing standards. This process ensures compliance with the Nagoya Protocol, prevents bioepistemicide and consolidates a validated intercultural governance framework, positioning communities as sovereign partners within an inclusive biotechnological system. Under this architecture, the Amazon is consolidated as a living frontier of knowledge, in which ethnobioprospecting is configured as an engine of a just bioeconomy, based on traceability, ethical legitimacy and the generation of competitive biotechnological assets for high-value global markets.	86.7	34	PTT	The Technology Transfer Package (PTT) based on P. sanguineus for the cosmetics industry has an estimated unit cost of 17.67 USD/kg for the active ingredient, calculated using a standardized production model in the SipracSEF system, which integrates automated cultivation, extraction and formulation control. This value gives PTT a competitive advantage over international ranges of natural cosmetic bioactives (35—1,250 USD/kg). The business model is implemented under a B2B licensing strategy, with initial payments (Upfront Fees) projected between 13,000 and 160,000 USD, complemented by royalties of 3% to 5% on net sales. Scenario modeling shows a direct correlation between the level of contractual exclusivity and the economic value of the agreement. It includes a strategic investment in intellectual property, estimated between 6,300 and 9,000 USD, for patents and utility models, guaranteeing exclusivity, avoiding commoditization and maximizing bioactive returns.	{"Natura &Co",Clariant,Symrise,Givaudan,Citrleo,Candela,IZUNAI}	{"Inter-American Development Bank — IDB","Ministry of Science, Technology and Innovation of Colombia - Minciencias"}
64	211	2	17.65	34	kg	El Paquete de Transferencia Tecnológica (PTT) de P sanguineus se desarrolla dentro de una oportunidad de alto valor para la industria cosmética, especialmente en el segmento premium/clean beauty. Este sector, valorado en 117,8 mil millones USD en 2024, presenta una base de más de 47,1 mil millones USD de consumidores que priorizan formulaciones naturales, sostenibles y éticas. Dentro de este macrosegmento, el nicho de la micocosmética, basado en metabolitos fúngicos con propiedades dermatológicas, proyecta un crecimiento hasta 2,8 mil millones USD para 2030, impulsado por la demanda de ingredientes exclusivos y bioseguros. El PTT aborda una brecha crítica, donde el 97% del reino fúngico permanece inexplorado, lo que representa un reservorio quimiodiverso de aproximadamente 4,85 millones de especies con potencial bioactivo no aprovechado. Esta falta de acceso ético y tecnológico limita la innovación y provoca la comoditización de las marcas de cosmética natural, dependientes de un reducido repertorio de especies. El pipeline biotecnológico de Symbiont ofrece una respuesta estructurada a esta ineficiencia mediante un modelo de etnobioprospección fúngica y biotecnología convergente, orientado a transformar la biodiversidad en bioactivos patentables y trazables. Su propuesta de valor se fundamenta en la integración de comunidades indígenas amazónicas en la cadena de valor como actores de conocimiento, donde los análisis metabolómicos permiten traducir los saberes locales a un lenguaje técnico compatible con los estándares de comercialización responsable. Este proceso asegura el cumplimiento del Protocolo de Nagoya, previene el bioepistemicidio y consolida un marco de gobernanza intercultural validado, posicionando a las comunidades como socias soberanas dentro de un sistema biotecnológico inclusivo. Bajo esta arquitectura, la Amazonía se consolida como una frontera viva de conocimiento, en la cual la etnobioprospección se configura como motor de una bioeconomía justa, basada en la trazabilidad, legitimidad ética y generación de activos biotecnológicos competitivos para mercados globales de alto valor.	86.7	34	PTT	El Paquete de Transferencia Tecnológica (PTT) basado en P. sanguineus para la industria cosmética presenta un costo unitario estimado de 17,67 USD/kg para el ingrediente activo, calculado mediante un modelo de producción estandarizado en el sistema SipracSef, que integra control automatizado de cultivo, extracción y formulación. Este valor confiere al PTT una ventaja competitiva frente a los rangos internacionales de bioactivos cosméticos naturales (35–1.250 USD/kg). El modelo comercial se implementa bajo una estrategia de licenciamiento B2B, con pagos iniciales (Upfront Fees) proyectados entre 13.000 y 160.000 USD, complementados con regalías del 3 % al 5 % sobre ventas netas. La modelación de escenarios evidencia una correlación directa entre el nivel de exclusividad contractual y el valor económico del acuerdo. Se incluye una inversión estratégica en propiedad intelectual, estimada entre 6.300 y 9.000 USD, para patentes y modelos de utilidad, garantizando exclusividad, evitando la comoditización y maximizando los retornos del bioactivo.	{"Natura &Co",Clariant,Symrise,Givaudan,Citróleo,Candela,IZUNAI}	{"Banco Interamericano de Desarrollo – BID","Ministerio de Ciencia Tecnología e Innovación de Colombia - Minciencias"}
65	211	3	17.65	34	kg	O Pacote de Transferência de Tecnologia (PTT) P sanguineus foi desenvolvido dentro de uma oportunidade de alto valor para a indústria de cosméticos, especialmente no segmento de beleza premium/limpa. Esse setor, avaliado em 117,8 bilhões de dólares em 2024, tem uma base de consumidores de mais de 47,1 bilhões de dólares que priorizam formulações naturais, sustentáveis e éticas. Dentro desse macrosegmento, o nicho de micocosméticos, baseado em metabólitos fúngicos com propriedades dermatológicas, projeta um crescimento de 2,8 bilhões de dólares até 2030, impulsionado pela demanda por ingredientes exclusivos e biosseguros. O PTT aborda uma lacuna crítica, onde 97% do reino fúngico permanece inexplorado, representando um reservatório quimiodiverso de aproximadamente 4,85 milhões de espécies com potencial bioativo inexplorado. Essa falta de acesso ético e tecnológico limita a inovação e causa a mercantilização de marcas de cosméticos naturais, dependentes de uma pequena variedade de espécies. O pipeline de biotecnologia da Symbiont oferece uma resposta estruturada a essa ineficiência por meio de um modelo de etnobioprospecção fúngica e biotecnologia convergente, com o objetivo de transformar a biodiversidade em bioativos patenteáveis e rastreáveis. Sua proposta de valor é baseada na integração das comunidades indígenas da Amazônia na cadeia de valor como atores do conhecimento, onde as análises metabolômicas possibilitam traduzir o conhecimento local em uma linguagem técnica compatível com os padrões de marketing responsável. Esse processo garante a conformidade com o Protocolo de Nagoya, evita o bioepistemicídio e consolida uma estrutura de governança intercultural validada, posicionando as comunidades como parceiros soberanos dentro de um sistema biotecnológico inclusivo. Sob essa arquitetura, a Amazônia se consolida como uma fronteira viva do conhecimento, na qual a etnobioprospecção se configura como um motor de uma bioeconomia justa, baseada na rastreabilidade, legitimidade ética e geração de ativos biotecnológicos competitivos para mercados globais de alto valor.	86.7	34	PTT	O Pacote de Transferência de Tecnologia (PTT) baseado em P. sanguineus para a indústria de cosméticos tem um custo unitário estimado de 17,67 USD/kg para o ingrediente ativo, calculado usando um modelo de produção padronizado no sistema SipraCsef, que integra cultivo automatizado, extração e controle de formulação. Esse valor dá à PTT uma vantagem competitiva sobre as gamas internacionais de bioativos cosméticos naturais (35-1.250 USD/kg). O modelo de negócios é implementado sob uma estratégia de licenciamento B2B, com pagamentos iniciais (taxas iniciais) projetados entre 13.000 e 160.000 dólares, complementados por royalties de 3% a 5% sobre as vendas líquidas. A modelagem de cenários mostra uma correlação direta entre o nível de exclusividade contratual e o valor econômico do contrato. Inclui um investimento estratégico em propriedade intelectual, estimado entre 6.300 e 9.000 dólares, para patentes e modelos de utilidade, garantindo exclusividade, evitando a comoditização e maximizando os retornos bioativos.	{"Natura e Co",Clariant,Symrise,Givaudan,Citrleo,Candela,IZUNAI}	{"Banco Interamericano de Desenvolvimento — BID","Ministério da Ciência, Tecnologia e Inovação da Colômbia - Minciencias"}
\.


--
-- Data for Name: Regulations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Regulations" (id, id_transformation, id_language, indigenous_people_logistics, permissions_access_resource, regulations, certifications, quality_risks_standards, waste_management) FROM stdin;
3	17	1	N/A	N/A	The Ministry of the Environment prohibits the open burning of agro-industrial waste on a large scale and therefore companies are responsible for waste management, which in many cases represents additional management costs.	\N	Problems associated with low conversions due to accumulation of toxic products as well as other by-products.	Waste water plant for water re-circulation. Further recovery of subproducts.
4	17	2	N/A	N/A	El Ministerio de Medio Ambiente prohíbe la quema a cielo abierto de residuos agroindustriales a gran escala y, por lo tanto, las empresas son responsables de la gestión de los residuos, lo que en muchos casos representa costos de gestión adicionales.	\N	Problemas asociados a las bajas conversiones debido a la acumulación de productos tóxicos y otros subproductos.	Planta de aguas residuales para la recirculación del agua. Recuperación adicional de subproductos.
5	17	3	N/A	N/A	O Ministério do Meio Ambiente proíbe a queima a céu aberto de resíduos agroindustriais em grande escala e, portanto, as empresas são responsáveis pelo gerenciamento de resíduos, o que em muitos casos representa custos adicionais de gerenciamento.	\N	Problemas associados a baixas conversões devido ao acúmulo de produtos tóxicos e outros subprodutos.	Estação de águas residuais para recirculação de água. Recuperação adicional de subprodutos.
9	86	1	Areas where trees are planted can be surrounded by indigenous locations.	It depends on every country's laws, but mostly, when forest residues are used, it must be ensured that new trees are planted in the areas that were harvested.	When using converted biomass as biofuel pellets, these fuels must met the emission requirements according to the European Ecodesign limits (The European Commission, 2015. COMMISSION REGULATION (EU) 2015/1185 of 24 April 2015 implementing Directive 2009/125/EC of the European Parliament and of the Council with regard to ecodesign requirements for solid fuel local space heaters).	Biofuel pellet must met the pellet quality requirements according to the European Pellet Council, 2015. ENplus Handbook – Part 3: Pellet Quality Requirements. European Pellet Council, Brussels, Belgium.	High ash contents, which produces inorganic particulates when burned.	Using biomass-based fuels can reduce the use of fossil fuels.
10	86	2	Las áreas donde se plantan árboles pueden estar rodeadas de lugares indígenas.	Depende de las leyes de cada país, pero sobre todo, cuando se utilizan residuos forestales, se debe garantizar que se planten nuevos árboles en las áreas que se talaron.	Cuando se utilice biomasa convertida como gránulos de biocombustible, estos combustibles deben cumplir los requisitos de emisión de acuerdo con los límites de diseño ecológico europeos (Comisión Europea, 2015). REGLAMENTO (UE) 2015/1185 DE LA COMISIÓN, de 24 de abril de 2015, por el que se aplica la Directiva 2009/125/CE del Parlamento Europeo y del Consejo en lo que respecta a los requisitos de diseño ecológico de los aparatos de calefacción local de combustible sólido.	Los gránulos de biocombustible deben cumplir los requisitos de calidad de los gránulos según el Consejo Europeo de Pellets de 2015. Manual de ENPlus — Parte 3: Requisitos de calidad de los pellets. Consejo Europeo de Pellets, Bruselas, Bélgica.	Alto contenido de cenizas, que producen partículas inorgánicas cuando se queman.	El uso de combustibles a base de biomasa puede reducir el uso de combustibles fósiles.
11	86	3	As áreas onde as árvores são plantadas podem ser cercadas por locais indígenas.	Depende das leis de cada país, mas, principalmente, quando resíduos florestais são usados, é preciso garantir que novas árvores sejam plantadas nas áreas que foram colhidas.	Ao usar biomassa convertida como pellets de biocombustível, esses combustíveis devem atender aos requisitos de emissão de acordo com os limites de design ecológico europeu (Comissão Europeia, 2015). REGULAMENTO (UE) 2015/1185 DA COMISSÃO, de 24 de abril de 2015, que aplica a Diretiva 2009/125/CE do Parlamento Europeu e do Conselho no que diz respeito aos requisitos de concepção ecológica dos aquecedores de ambiente local a combustível sólido).	O pellet de biocombustível deve atender aos requisitos de qualidade de pellets de acordo com o Conselho Europeu de Pellets de 2015. Manual do ENplus — Parte 3: Requisitos de qualidade de pellets. Conselho Europeu de Pellets, Bruxelas, Bélgica.	Alto teor de cinzas, que produzem partículas inorgânicas quando queimadas.	O uso de combustíveis à base de biomassa pode reduzir o uso de combustíveis fósseis.
12	92	1	N/A	N/A	In some countries the expansion of avocado trees plantations would need a permission, as lately mass production represents an environmental risk for water basins.	For natural dye for food and dairy products use, it is necessary to get the sanitary registration (food consumption permissions).	\N	After the natural dye extraction, the dried solid residue could continue into the biorefinery process to the next step for the recovery of oil, cellulose, starch and another chemical components that can be include in paper, textile, chemical, bioplastcis, packing and packaging industries.
13	92	2	N/A	N/A	En algunos países, la expansión de las plantaciones de aguacates necesitaría un permiso, ya que últimamente la producción en masa representa un riesgo ambiental para las cuencas hidrográficas.	Para el uso de colorantes naturales para alimentos y productos lácteos, es necesario obtener el registro sanitario (permisos de consumo de alimentos).	\N	Tras la extracción del colorante natural, el residuo sólido seco podría continuar en el proceso de biorrefinería y pasar al siguiente paso para la recuperación del petróleo, la celulosa, el almidón y otros componentes químicos que pueden incluirse en las industrias papelera, textil, química, bioplástica, de embalaje y embalaje.
14	92	3	N/A	N/A	Em alguns países, a expansão das plantações de abacateiros precisaria de uma permissão, pois ultimamente a produção em massa representa um risco ambiental para as bacias hidrográficas.	Para uso de corantes naturais para uso em alimentos e laticínios, é necessário obter o registro sanitário (permissões de consumo de alimentos).	\N	Após a extração natural do corante, o resíduo sólido seco poderia continuar no processo de biorrefinaria até a próxima etapa de recuperação de óleo, celulose, amido e outros componentes químicos que podem ser incluídos nas indústrias de papel, têxtil, química, bioplásticos, embalagens e embalagens.
15	36	1	N/A	N/A	There are no regulations regarding this crop.	Sello verde	Possible cross contamination	It is a direct example of a waste that is now giving a new use
16	36	2	N/A	N/A	No hay regulaciones con respecto a este cultivo.	Sello verde	Posible contaminación cruzada	Es un ejemplo directo de un residuo que ahora está dando un nuevo uso.
17	36	3	N/A	N/A	Não há regulamentos sobre esta safra.	Selo verde	Possível contaminação cruzada	É um exemplo direto de um desperdício que agora está dando um novo uso.
18	117	1	Indigenous people in Ecuador play a significant role in pear production in the highland regions. Tungurahua is the\nprovince where the largest amount of pears is grown in Ecuador. It ranks first with 1,110 hectares. It is followed by the\nprovinces of Cotopax, Azuay and Cañar. The main Many communities rely on pear production for income and\nsubsistence. Indigenous farmers have developed traditional knowledge and sustainable farming practices related to pear\ncultivation. Indigenous community members promote agroecology and environmental care in Tungurahua.	No, there is no law or regulation in Ecuador.	No, there are no regulations	To build and run a biomass treatment business in Ecuador, it is important to obtain critical certifications.\nEnvironmental licenses from the Ministry of Environment are required to ensure compliance with environmental\nregulations and standards.Quality certifications such as ISO 9001 can help improve operational efficiency and customer\nsatisfaction.\nSafety certifications such as ISO 14001 and OHSAS 18001 can help ensure compliance with safety regulations. Carbon\ncredits can generate additional revenue streams and promote environmental sustainability.	The use of pear peel in the obtention of cellulose fibers can cause quality risks because pear peel contains non-cellulosic components such as hemicelluloses, lignin, pectin, and extractives that can affect the quality and properties of\nthe cellulose fibers obtained. These components can interfere with the chemical and physical processes used to extract\nand refine the cellulose fibers, resulting in lower yields, reduced purity, and lower quality fibers.	To manage the waste generated during the cellulose extraction process using solvents and chemicals several measures\ncan be taken to attain sustainable development. These include recycling solvents, treating waste to remove harmful\ncomponents, using waste as a source of energy, composting solid waste, and properly disposing of waste that cannot be\nmanaged in other ways. By adopting these environmentally friendly practices, the impact of waste on the environment\ncan be minimized, and sustainable development can be achieved.
19	117	2	Los pueblos indígenas de Ecuador desempeñan un papel importante en la producción de peras en las regiones montañosas. Tungurahua es el\nprovincia donde se cultiva la mayor cantidad de peras en Ecuador. Ocupa el primer lugar con 1.110 hectáreas. Le sigue el\nprovincias de Cotopax, Azuay y Cañar. Las principales Muchas comunidades dependen de la producción de peras para obtener ingresos y\nsubsistencia. Los agricultores indígenas han desarrollado conocimientos tradicionales y prácticas agrícolas sostenibles relacionadas con la pera\ncultivo. Los miembros de la comunidad indígena promueven la agroecología y el cuidado ambiental en Tungurahua.	No, no hay ley ni reglamento en Ecuador.	No, no hay ningún reglamento	Para construir y administrar un negocio de tratamiento de biomasa en Ecuador, es importante obtener certificaciones críticas.\nSe requieren licencias ambientales del Ministerio de Medio Ambiente para garantizar el cumplimiento de la normativa ambiental\nreglamentos y estándares. Las certificaciones de calidad, como la ISO 9001, pueden ayudar a mejorar la eficiencia operativa y el cliente\nsatisfacción.\nLas certificaciones de seguridad, como la ISO 14001 y la OHSAS 18001, pueden ayudar a garantizar el cumplimiento de las normas de seguridad. Carbono\nlos créditos pueden generar fuentes de ingresos adicionales y promover la sostenibilidad ambiental.	El uso de cáscara de pera en la obtención de fibras de celulosa puede provocar riesgos de calidad porque la cáscara de pera contiene componentes no celulósicos como hemicelulosas, lignina, pectina y extractos que pueden afectar la calidad y las propiedades de\nlas fibras de celulosa obtenidas. Estos componentes pueden interferir con los procesos químicos y físicos utilizados para extraer\ny refina las fibras de celulosa, lo que resulta en menores rendimientos, pureza reducida y fibras de menor calidad.	Para gestionar los residuos generados durante el proceso de extracción de celulosa mediante el uso de disolventes y productos químicos, se adoptan varias medidas.\nse puede utilizar para lograr un desarrollo sostenible. Estos incluyen el reciclaje de solventes y el tratamiento de residuos para eliminar los dañinos\ncomponentes, utilizar los residuos como fuente de energía, compostar los residuos sólidos y eliminar adecuadamente los residuos que no pueden ser\ngestionados de otras maneras. Al adoptar estas prácticas respetuosas con el medio ambiente, el impacto de los residuos en el medio ambiente\nse puede minimizar y se puede lograr el desarrollo sostenible.
20	117	3	Os povos indígenas do Equador desempenham um papel significativo na produção de pêra nas regiões montanhosas. Tungurahua é o\nprovíncia onde a maior quantidade de peras é cultivada no Equador. Ele ocupa o primeiro lugar com 1.110 hectares. É seguido pelo\nprovíncias de Cotopax, Azuay e Cañar. O principal Muitas comunidades dependem da produção de pêra para obter renda e\nsubsistência. Agricultores indígenas desenvolveram conhecimentos tradicionais e práticas agrícolas sustentáveis relacionadas à pera\ncultivo. Membros da comunidade indígena promovem a agroecologia e o cuidado ambiental em Tungurahua.	Não, não há lei ou regulamentação no Equador.	Não, não há regulamentos	Para construir e administrar uma empresa de tratamento de biomassa no Equador, é importante obter certificações críticas.\nAs licenças ambientais do Ministério do Meio Ambiente são necessárias para garantir a conformidade com as normas ambientais\nregulamentos e padrões. Certificações de qualidade, como a ISO 9001, podem ajudar a melhorar a eficiência operacional e o cliente\nsatisfação.\nCertificações de segurança, como ISO 14001 e OHSAS 18001, podem ajudar a garantir a conformidade com os regulamentos de segurança. Carbono\nos créditos podem gerar fluxos de receita adicionais e promover a sustentabilidade ambiental.	O uso da casca de pera na obtenção de fibras de celulose pode causar riscos de qualidade, pois a casca de pera contém componentes não celulósicos, como hemiceluloses, lignina, pectina e extrativos que podem afetar a qualidade e as propriedades de\nas fibras de celulose obtidas. Esses componentes podem interferir nos processos químicos e físicos usados para extrair\ne refinar as fibras de celulose, resultando em menores rendimentos, pureza reduzida e fibras de menor qualidade.	Para gerenciar os resíduos gerados durante o processo de extração de celulose usando solventes e produtos químicos, várias medidas\npode ser usado para alcançar o desenvolvimento sustentável. Isso inclui a reciclagem de solventes, o tratamento de resíduos para remover substâncias nocivas\ncomponentes, usando resíduos como fonte de energia, compostando resíduos sólidos e descartando adequadamente resíduos que não podem ser\ngerenciado de outras formas. Ao adotar essas práticas ecológicas, o impacto dos resíduos no meio ambiente\npode ser minimizado e o desenvolvimento sustentável pode ser alcançado.
21	72	1	The second study related to TEA, include agro-residues from El Oro, where not indigenpus people are represented	N/A	Ecuadorian constitution	N/A	N/A	N/A
22	72	2	El segundo estudio, relacionado con la TEA, incluye residuos agrícolas de El Oro, donde no están representados los pueblos indígenas	N/A	Constitución ecuatoriana	N/A	N/A	N/A
23	72	3	O segundo estudo, relacionado ao TEA, inclui agro-resíduos de El Oro, onde não estão representados povos indígenas.	N/A	Constituição equatoriana	N/A	N/A	N/A
24	78	1	The TEA was developed with biomass from el ORo, where not indigenous people are represented	N/A	Ecuadorian constitution	N/A	N/A	Planst should be closer to the farm residues producers
25	78	2	El TEA se desarrolló con biomasa de El Oro, donde no están representados los pueblos indígenas	N/A	Constitución ecuatoriana	N/A	N/A	Las plantas deberían estar más cerca de los productores de residuos agrícolas
26	78	3	O TEA foi desenvolvido com biomassa de el oRo, onde não estão representados povos indígenas	N/A	Constituição equatoriana	N/A	N/A	As plantas devem estar mais próximas dos produtores de resíduos agrícolas
27	141	1	Farmers and locals can cut down the leaves and call and arrange for collection. This requires less transportation costs than logging.	No	N/A	N/A	Incomplete removal of lignin from the leaf veins can lead to yellowing of the paper.\nSmooth surfaces needed for drying for uniform surface of paper.	Spent liquor must be treated and evaporate water to reduce the volume before environmental release.
28	141	2	Los agricultores y los lugareños pueden cortar las hojas y llamar y organizar la recolección. Esto requiere menos costos de transporte que la tala.	No	N/A	N/A	La eliminación incompleta de la lignina de las venas de las hojas puede provocar que el papel se ponga amarillento.\nSe necesitan superficies lisas para el secado para obtener una superficie uniforme del papel.	El licor gastado debe tratarse y evaporarse el agua para reducir el volumen antes de su liberación al medio ambiente.
29	141	3	Agricultores e moradores locais podem cortar as folhas, ligar e organizar a coleta. Isso requer menos custos de transporte do que a extração de madeira.	Não	N/A	N/A	A remoção incompleta da lignina das nervuras das folhas pode levar ao amarelecimento do papel.\nSuperfícies lisas necessárias para secagem para obter uma superfície uniforme do papel.	O licor usado deve ser tratado e evaporar a água para reduzir o volume antes da liberação ambiental.
33	162	1	Indigenous and local communties play and important role, specially in the production, collection and transportation of great volumes of eucalyptus leaves from the forest/crops areas to the extraction plant. Also in the transformation process, handlig the equipment and the wastes of the Eucalyptus leaf extract processing.	Yes, a permit for bioresource management from the Ministry of Evironment, Water and Ecological Transition of Ecuador is needed.	Regulations are administered by the Ministry of Evironment, Water and Ecological Transition of Ecuador.	International certifications including the Green Deal agreement, and FairTrade are recommended.	The quality of raw materials significantly impacts the scalability of eucalyptus extract production, influencing both the efficiency of extraction processes and the quality of the final products. The key aspects of how raw material quality affects scalability:\n- Composition of Eucalyptus Leaves: Eucalyptus leaves' chemical composition varies among species and even within individual trees, affecting the yield and quality of extracted compounds.\n- Freshness and Processing\nThe freshness of eucalyptus leaves at the time of processing is crucial. Generally, fresh leaves contain higher concentrations of essential oils and other bioactive compounds compared to older or dried leaves.\n- Environmental Factors\nEnvironmental conditions during cultivation, such as soil quality, climate, and water availability, directly influence the growth and chemical profile of eucalyptus trees.\n- Harvesting Techniques\nThe methods used for harvesting eucalyptus leaves can also affect their quality.	Eucalyptus leaves that are rich in valuable compounds can be fully utilized across various processes, reducing waste and increasing overall profitability. For example, by-products from essential oil extraction can be further processed into other valuable chemicals or used as biomass for energy production.
34	162	2	Las comunidades indígenas y locales desempeñan un papel importante, especialmente en la producción, recolección y transporte de grandes volúmenes de hojas de eucalipto desde las áreas de bosque/cultivos hasta la planta de extracción. También en el proceso de transformación, manipulando el equipo y los residuos del procesamiento del extracto de hoja de eucalipto.	Sí, se necesita un permiso para la gestión de recursos biológicos del Ministerio de Medio Ambiente, Agua y Transición Ecológica de Ecuador.	Las regulaciones son administradas por el Ministerio de Medio Ambiente, Agua y Transición Ecológica de Ecuador.	Se recomiendan las certificaciones internacionales, incluido el acuerdo Green Deal y FairTrade.	La calidad de las materias primas tiene un impacto significativo en la escalabilidad de la producción de extracto de eucalipto, lo que influye tanto en la eficiencia de los procesos de extracción como en la calidad de los productos finales. Los aspectos clave de cómo la calidad de la materia prima afecta a la escalabilidad:\n- Composición de las hojas de eucalipto: la composición química de las hojas de eucalipto varía entre las especies e incluso dentro de los árboles individuales, lo que afecta al rendimiento y la calidad de los compuestos extraídos.\n- Frescura y procesamiento\nLa frescura de las hojas de eucalipto en el momento del procesamiento es crucial. En general, las hojas frescas contienen concentraciones más altas de aceites esenciales y otros compuestos bioactivos en comparación con las hojas más viejas o secas.\n- Factores ambientales\nLas condiciones ambientales durante el cultivo, como la calidad del suelo, el clima y la disponibilidad de agua, influyen directamente en el crecimiento y el perfil químico de los eucaliptos.\n- Técnicas de recolección\nLos métodos utilizados para cosechar las hojas de eucalipto también pueden afectar a su calidad.	Las hojas de eucalipto ricas en compuestos valiosos se pueden utilizar plenamente en varios procesos, lo que reduce el desperdicio y aumenta la rentabilidad general. Por ejemplo, los subproductos de la extracción de aceites esenciales pueden procesarse posteriormente para obtener otros productos químicos valiosos o usarse como biomasa para la producción de energía.
45	168	1	Local and indigenous communities play a key role in sourcing Chelyocarpus Ulei sustainably. This initiative supports community-based economies and incentivizes conservation.	Certification of Origin	Textile industry safety and environmental standards	N/A	Variability in fiber quality due to environmental conditions, Processing inconsistencies affecting textile quality, Contaminants in raw materials affecting final product quality.	Circular solutions can be applied to textile end-of-life management (recycling, composting).
46	168	2	Las comunidades locales e indígenas desempeñan un papel clave en el abastecimiento sostenible de Chelyocarpus Ulei. Esta iniciativa apoya las economías basadas en la comunidad e incentiva la conservación.	Certificación de origen	Normas ambientales y de seguridad de la industria textil	N/A	Variabilidad en la calidad de la fibra debido a las condiciones ambientales, inconsistencias en el procesamiento que afectan a la calidad textil, contaminantes en las materias primas que afectan a la calidad del producto final.	Las soluciones circulares se pueden aplicar a la gestión del final de la vida útil de los textiles (reciclaje, compostaje).
35	162	3	As comunidades indígenas e locais desempenham um papel importante, especialmente na produção, coleta e transporte de grandes volumes de folhas de eucalipto das áreas de floresta/plantações para a planta de extração. Também no processo de transformação, manuseando os equipamentos e os resíduos do processamento do extrato da folha de eucalipto.	Sim, é necessária uma licença para gestão de recursos biológicos do Ministério do Meio Ambiente, Água e Transição Ecológica do Equador.	Os regulamentos são administrados pelo Ministério do Meio Ambiente, Água e Transição Ecológica do Equador.	Certificações internacionais, incluindo o acordo Green Deal e o FairTrade, são recomendadas.	A qualidade das matérias-primas impacta significativamente a escalabilidade da produção de extrato de eucalipto, influenciando tanto a eficiência dos processos de extração quanto a qualidade dos produtos finais. Os principais aspectos de como a qualidade da matéria-prima afeta a escalabilidade:\n- Composição das folhas de eucalipto: a composição química das folhas de eucalipto varia entre as espécies e até mesmo dentro de árvores individuais, afetando o rendimento e a qualidade dos compostos extraídos.\n- Frescura e processamento\nO frescor das folhas de eucalipto no momento do processamento é crucial. Geralmente, as folhas frescas contêm maiores concentrações de óleos essenciais e outros compostos bioativos em comparação com as folhas mais velhas ou secas.\n- Fatores ambientais\nAs condições ambientais durante o cultivo, como qualidade do solo, clima e disponibilidade de água, influenciam diretamente o crescimento e o perfil químico dos eucaliptos.\n- Técnicas de colheita\nOs métodos usados para colher folhas de eucalipto também podem afetar sua qualidade.	As folhas de eucalipto ricas em compostos valiosos podem ser totalmente utilizadas em vários processos, reduzindo o desperdício e aumentando a lucratividade geral. Por exemplo, os subprodutos da extração de óleo essencial podem ser posteriormente processados em outros produtos químicos valiosos ou usados como biomassa para produção de energia.
36	161	1	The local communities will play a very importat role in the production of MFC from cocoa pod husks, specially in the production and collection of these bioresidues. The production of MFC fro agri/wastes will need labour from local peple, creating new jobs and new income and incrementing their quality of life, access to education for their children and an overall better standard of living.	No, since it is a waste	The Ministry of Environment, Water and Ecological Trasition is working in the regulations of the sustainable use of bioresources	Certifications such as Green Deal, Fairtarde and other international certifications are needed if the exportation of MFC is desired.	The initial moisture content of the raw material is very important when working with organic matter. High mositure contents (> 80%) will require a drying process to avoid biodegradation (molding, fungi, etc). This can decrease the yield of the process and compromise the quality of the final product (MFC).	The process of MFC production may have liquid wastes (acid hydrolysis, alkalie hydrolisys, bleaching tretament, washing water, etc.), therefore, iti s important to have a save and clea management of these liquids.
37	161	2	Las comunidades locales desempeñarán un papel muy importante en la producción de MFC a partir de cáscaras de vaina de cacao, especialmente en la producción y recolección de estos residuos biológicos. La producción de MFC a partir de residuos agrícolas requerirá la mano de obra de la población local, lo que creará nuevos empleos y nuevos ingresos y mejorará su calidad de vida, el acceso de sus hijos a la educación y, en general, un mejor nivel de vida.	No, ya que es un desperdicio	El Ministerio de Medio Ambiente, Agua y Transición Ecológica trabaja en la regulación del uso sostenible de los recursos biológicos	Se necesitan certificaciones como Green Deal, Fairtarde y otras certificaciones internacionales si se desea exportar MFC.	El contenido inicial de humedad de la materia prima es muy importante cuando se trabaja con materia orgánica. Los altos contenidos de humedad (> 80%) requerirán un proceso de secado para evitar la biodegradación (moho, hongos, etc.). Esto puede reducir el rendimiento del proceso y comprometer la calidad del producto final (MFC).	El proceso de producción de MFC puede contener residuos líquidos (hidrólisis ácida, hidrólisis alcalina, tratamientos de blanqueo, agua de lavado, etc.), por lo que es importante gestionar estos líquidos de forma limpia y segura.
38	161	3	As comunidades locais desempenharão um papel muito importante na produção de MFC a partir de cascas de cacau, especialmente na produção e coleta desses biorresíduos. A produção de MFC a partir de resíduos agropecuários precisará de mão de obra da população local, criando novos empregos e novas rendas e incrementando sua qualidade de vida, acesso à educação para seus filhos e um melhor padrão de vida geral.	Não, já que é um desperdício	O Ministério do Meio Ambiente, Água e Transição Ecológica está trabalhando na regulamentação do uso sustentável de recursos biológicos	Certificações como Green Deal, Fairtarde e outras certificações internacionais são necessárias se a exportação do MFC for desejada.	O teor inicial de umidade da matéria-prima é muito importante quando se trabalha com matéria orgânica. Altos teores de umidade (> 80%) exigirão um processo de secagem para evitar a biodegradação (moldagem, fungos, etc.). Isso pode diminuir o rendimento do processo e comprometer a qualidade do produto final (MFC).	O processo de produção de MFC pode conter resíduos líquidos (hidrólise ácida, hidrólise alcalina, tratamento de branqueamento, água de lavagem, etc.), portanto, é importante ter um gerenciamento seguro e limpo desses líquidos.
39	160	1	Local communities play vital roles in the banana peel transformation chain, primarily through urban households and markets generating the raw material, informal waste collectors and community groups managing collection, and small-scale farmers and cooperatives handling processing and utilization. This creates a circular economy model that generates employment, particularly for urban waste collectors and women's groups, while reducing feed costs for local poultry farmers and improving community waste management. The process strengthens urban-rural linkages and provides income opportunities across the value chain.	N/A	N/A	N/A	Quality risks in banana peel powder production center on three main areas: raw material variability (ripeness levels, pesticide residues, and urban waste contamination), processing challenges (inconsistent drying, moisture control, and grinding uniformity), and final product issues (nutritional variations, particle size consistency, and shelf-life stability). The lack of detailed quality control measures in the research highlights the need for implementing comprehensive quality management systems, particularly focusing on collection methods, drying process control, storage conditions, and regular testing procedures to ensure consistent feed quality.	The production process of banana peel flour generates minimal waste. The main residues include washing water (which is biodegradable), some discarded peels due to poor quality, small material losses during processing, and milling dust. However, these wastes are minimal compared to the processed volume, and most can be easily managed or are biodegradable. The process itself is designed to be efficient and minimize waste, as the main objective is to convert a waste product (banana peels) into a valuable product. Therefore, while there is some waste generation in specific steps, it is not significant and does not pose environmental concerns.\nThe system transforms urban organic waste into valuable feed input while minimizing landfill use and environmental contamination. Primary waste reduction strategies focus on optimizing collection, improving processing efficiency, and managing rejected materials through quality controls and byproduct recycling.
47	168	3	As comunidades locais e indígenas desempenham um papel fundamental no fornecimento sustentável de Chelyocarpus Ulei. Essa iniciativa apoia economias baseadas na comunidade e incentiva a conservação.	Certificação de origem	Padrões ambientais e de segurança da indústria têxtil	N/A	Variabilidade na qualidade da fibra devido às condições ambientais, inconsistências de processamento que afetam a qualidade têxtil, contaminantes nas matérias-primas que afetam a qualidade do produto final.	As soluções circulares podem ser aplicadas à gestão do fim da vida útil dos têxteis (reciclagem, compostagem).
40	160	2	Las comunidades locales desempeñan un papel vital en la cadena de transformación de la cáscara del plátano, principalmente a través de los hogares y mercados urbanos que generan la materia prima, los recolectores informales de residuos y los grupos comunitarios que gestionan la recolección, y los pequeños agricultores y cooperativas que se encargan del procesamiento y la utilización. Esto crea un modelo de economía circular que genera empleo, especialmente para los recolectores de residuos urbanos y los grupos de mujeres, al tiempo que reduce los costos de alimentación para los avicultores locales y mejora la gestión de los residuos comunitarios. El proceso fortalece los vínculos entre las zonas urbanas y rurales y brinda oportunidades de ingresos en toda la cadena de valor.	N/A	N/A	N/A	Los riesgos de calidad en la producción de cáscara de plátano en polvo se centran en tres áreas principales: variabilidad de la materia prima (niveles de madurez, residuos de pesticidas y contaminación de residuos urbanos), desafíos de procesamiento (secado inconsistente, control de humedad y uniformidad de molienda) y problemas con el producto final (variaciones nutricionales, consistencia del tamaño de las partículas y estabilidad de la vida útil). La falta de medidas de control de calidad detalladas en la investigación resalta la necesidad de implementar sistemas integrales de gestión de la calidad, centrándose particularmente en los métodos de recolección, el control del proceso de secado, las condiciones de almacenamiento y los procedimientos de prueba regulares para garantizar una calidad constante del alimento.	El proceso de producción de la harina de cáscara de plátano genera un mínimo de residuos. Los principales residuos incluyen el agua de lavado (que es biodegradable), algunas cáscaras desechadas debido a su mala calidad, las pequeñas pérdidas de material durante el procesamiento y el polvo de molienda. Sin embargo, estos residuos son mínimos en comparación con el volumen procesado, y la mayoría se pueden gestionar fácilmente o son biodegradables. El proceso en sí está diseñado para ser eficiente y minimizar los residuos, ya que el objetivo principal es convertir un producto de desecho (cáscaras de plátano) en un producto valioso. Por lo tanto, si bien se generan algunos residuos en etapas específicas, no es significativa y no plantea problemas ambientales.\nEl sistema transforma los residuos orgánicos urbanos en valiosos insumos alimenticios y, al mismo tiempo, minimiza el uso de vertederos y la contaminación ambiental. Las principales estrategias de reducción de residuos se centran en optimizar la recolección, mejorar la eficiencia del procesamiento y gestionar los materiales rechazados mediante controles de calidad y el reciclaje de subproductos.
41	160	3	As comunidades locais desempenham papéis vitais na cadeia de transformação da casca de banana, principalmente por meio de famílias e mercados urbanos que geram a matéria-prima, coletores informais de lixo e grupos comunitários que gerenciam a coleta, e pequenos agricultores e cooperativas que lidam com o processamento e utilização. Isso cria um modelo de economia circular que gera empregos, especialmente para coletores de lixo urbano e grupos de mulheres, ao mesmo tempo em que reduz os custos de alimentação para avicultores locais e melhora a gestão comunitária de resíduos. O processo fortalece os vínculos urbano-rurais e oferece oportunidades de renda em toda a cadeia de valor.	N/A	N/A	N/A	Os riscos de qualidade na produção de pó de casca de banana se concentram em três áreas principais: variabilidade da matéria-prima (níveis de maturação, resíduos de pesticidas e contaminação de resíduos urbanos), desafios de processamento (secagem inconsistente, controle de umidade e uniformidade de moagem) e problemas do produto final (variações nutricionais, consistência do tamanho das partículas e estabilidade no prazo de validade). A falta de medidas detalhadas de controle de qualidade na pesquisa destaca a necessidade de implementar sistemas abrangentes de gerenciamento de qualidade, especialmente com foco em métodos de coleta, controle do processo de secagem, condições de armazenamento e procedimentos de teste regulares para garantir a qualidade consistente da ração.	O processo de produção da farinha de casca de banana gera o mínimo de desperdício. Os principais resíduos incluem água de lavagem (que é biodegradável), algumas cascas descartadas devido à baixa qualidade, pequenas perdas de material durante o processamento e poeira de moagem. No entanto, esses resíduos são mínimos em comparação com o volume processado, e a maioria pode ser facilmente gerenciada ou é biodegradável. O processo em si foi projetado para ser eficiente e minimizar o desperdício, pois o objetivo principal é converter um produto residual (cascas de banana) em um produto valioso. Portanto, embora haja alguma geração de resíduos em etapas específicas, ela não é significativa e não representa preocupações ambientais.\nO sistema transforma resíduos orgânicos urbanos em valiosos insumos de alimentação, minimizando o uso de aterros sanitários e a contaminação ambiental. As estratégias primárias de redução de resíduos se concentram em otimizar a coleta, melhorar a eficiência do processamento e gerenciar materiais rejeitados por meio de controles de qualidade e reciclagem de subprodutos.
42	159	1	Local and indigenous communities are essential to miracle fruit production, combining traditional knowledge of cultivation, harvesting, and seed handling with modern processing methods. They primarily handle seed collection, plant cultivation, harvesting, and initial processing, while maintaining quality standards and storage practices. This involvement provides economic benefits through employment and local enterprise development, while preserving cultural heritage. However, these communities face challenges like limited resources, technical knowledge gaps, and market access difficulties. Success in MFSO production depends on supporting communities through training, financial access, market connections, and certification assistance. Integrating traditional expertise with modern extraction techniques requires fair trade practices and proper benefit-sharing to ensure community empowerment and sustainable development.	\N	The United States regulates access to biological and genetic resources. While not ratifying the Nagoya Protocol (international agreement for fair genetic resource sharing), U.S. researchers must follow regulations in their research countries. The Access and Benefit-sharing Clearing-House facilitates information exchange and connects users with providers. Regulations include review processes to protect endangered species, stakeholder consultation, and compliance with funding agency policies. Researchers must note that resource access doesn't grant automatic use of associated knowledge. They need to negotiate terms with stakeholders, obtain prior informed consent, and get approval from indigenous communities for traditional knowledge use. These measures ensure ethical resource use while protecting stakeholder rights and conservation efforts.	Organic Certification	The production of miracle fruit (Synsepalum dulcificum) seed oil via supercritical fluid extraction faces several quality risks throughout its production chain. These include processing risks such as temperature and pressure control issues, CO2 purity, and exposure time; raw material risks involving seed quality, moisture content, and preparation; and storage risks like oxidation, contamination, and packaging integrity. These risks can be mitigated through strict process controls, high-purity CO2 usage, proper seed quality specifications, appropriate storage conditions, validated extraction parameters, and regular quality testing.	Sustainable management of miracle fruit seed waste after supercritical CO2 extraction offers multiple valorization opportunities that support circular economy principles. The spent seed material can be transformed into valuable agricultural inputs such as organic fertilizers, soil amendments, or biochar, improving soil health and reducing waste. Industrial applications include the recovery of remaining bioactive compounds, proteins, and fibers for use in various sectors. The waste can also be converted into bioenergy through biogas generation or biomass fuel production, contributing to renewable energy goals. These approaches not only minimize environmental impact through reduced waste disposal but also create additional revenue streams through value-added products. This comprehensive waste management strategy supports sustainable development by closing resource loops, reducing environmental impact, creating economic opportunities, and promoting resource efficiency in the production chain.
43	159	2	Las comunidades locales e indígenas son esenciales para la producción de frutas milagrosas, ya que combinan los conocimientos tradicionales de cultivo, cosecha y manipulación de semillas con métodos de procesamiento modernos. Se ocupan principalmente de la recolección de semillas, el cultivo de plantas, la cosecha y el procesamiento inicial, al tiempo que mantienen los estándares de calidad y las prácticas de almacenamiento. Esta participación proporciona beneficios económicos a través del empleo y el desarrollo empresarial local, al tiempo que preserva el patrimonio cultural. Sin embargo, estas comunidades enfrentan desafíos como la limitación de recursos, las brechas de conocimiento técnico y las dificultades de acceso al mercado. El éxito en la producción de MFSO depende del apoyo a las comunidades mediante la capacitación, el acceso financiero, las conexiones con el mercado y la asistencia para la certificación. La integración de la experiencia tradicional con las técnicas de extracción modernas requiere prácticas comerciales justas y una distribución adecuada de los beneficios para garantizar el empoderamiento de la comunidad y el desarrollo sostenible.	\N	Los Estados Unidos regulan el acceso a los recursos biológicos y genéticos. Si bien no han ratificado el Protocolo de Nagoya (acuerdo internacional para el intercambio justo de los recursos genéticos), los investigadores estadounidenses deben seguir las regulaciones de sus países de investigación. El centro de intercambio de información sobre el acceso y la distribución de beneficios facilita el intercambio de información y conecta a los usuarios con los proveedores. Las regulaciones incluyen los procesos de revisión para proteger las especies en peligro de extinción, la consulta con las partes interesadas y el cumplimiento de las políticas de los organismos de financiación. Los investigadores deben tener en cuenta que el acceso a los recursos no permite el uso automático del conocimiento asociado. Deben negociar las condiciones con las partes interesadas, obtener el consentimiento fundamentado previo y obtener la aprobación de las comunidades indígenas para el uso del conocimiento tradicional. Estas medidas garantizan el uso ético de los recursos al tiempo que protegen los derechos de las partes interesadas y los esfuerzos de conservación.	Certificación orgánica	La producción de aceite de semillas de frutos milagrosos (Synsepalum dulcificum) mediante la extracción con fluido supercrítico se enfrenta a varios riesgos de calidad a lo largo de su cadena de producción. Estos incluyen los riesgos de procesamiento, como los problemas de control de la temperatura y la presión, la pureza del CO2 y el tiempo de exposición; los riesgos de las materias primas relacionados con la calidad, el contenido de humedad y la preparación de las semillas; y los riesgos de almacenamiento, como la oxidación, la contaminación y la integridad del empaque. Estos riesgos se pueden mitigar mediante estrictos controles de proceso, el uso de CO2 de alta pureza, las especificaciones adecuadas de calidad de las semillas, las condiciones de almacenamiento adecuadas, los parámetros de extracción validados y las pruebas de calidad periódicas.	La gestión sostenible de los residuos de semillas de frutos milagrosos tras la extracción de CO2 supercrítico ofrece múltiples oportunidades de valorización que respaldan los principios de la economía circular. El material de semilla usado se puede transformar en valiosos insumos agrícolas, como fertilizantes orgánicos, enmiendas del suelo o biocarbón, lo que mejora la salud del suelo y reduce los residuos. Las aplicaciones industriales incluyen la recuperación de los compuestos bioactivos, proteínas y fibras restantes para su uso en diversos sectores. Los residuos también se pueden convertir en bioenergía mediante la generación de biogás o la producción de combustible de biomasa, lo que contribuye a los objetivos de energía renovable. Estos enfoques no solo minimizan el impacto ambiental al reducir la eliminación de desechos, sino que también crean fuentes de ingresos adicionales a través de productos de valor agregado. Esta estrategia integral de gestión de residuos apoya el desarrollo sostenible al cerrar los circuitos de recursos, reducir el impacto ambiental, crear oportunidades económicas y promover la eficiencia de los recursos en la cadena de producción.
44	159	3	As comunidades locais e indígenas são essenciais para a produção de frutas milagrosas, combinando o conhecimento tradicional de cultivo, colheita e manuseio de sementes com métodos modernos de processamento. Eles lidam principalmente com a coleta de sementes, o cultivo de plantas, a colheita e o processamento inicial, mantendo os padrões de qualidade e as práticas de armazenamento. Esse envolvimento proporciona benefícios econômicos por meio do emprego e do desenvolvimento empresarial local, preservando o patrimônio cultural. No entanto, essas comunidades enfrentam desafios como recursos limitados, lacunas de conhecimento técnico e dificuldades de acesso ao mercado. O sucesso na produção de MFSO depende do apoio às comunidades por meio de treinamento, acesso financeiro, conexões de mercado e assistência à certificação. A integração da expertise tradicional com técnicas modernas de extração requer práticas de comércio justo e compartilhamento adequado de benefícios para garantir o empoderamento da comunidade e o desenvolvimento sustentável.	\N	Os Estados Unidos regulam o acesso aos recursos biológicos e genéticos. Embora não ratifiquem o Protocolo de Nagoya (acordo internacional para o compartilhamento justo de recursos genéticos), os pesquisadores dos EUA devem seguir as regulamentações de seus países de pesquisa. A Câmara de Compensação de Acesso e Compartilhamento de Benefícios facilita a troca de informações e conecta usuários a provedores. Os regulamentos incluem processos de revisão para proteger espécies ameaçadas de extinção, consulta às partes interessadas e conformidade com as políticas da agência financiadora. Os pesquisadores devem observar que o acesso a recursos não permite o uso automático do conhecimento associado. Eles precisam negociar os termos com as partes interessadas, obter o consentimento prévio informado e obter a aprovação das comunidades indígenas para o uso do conhecimento tradicional. Essas medidas garantem o uso ético dos recursos e, ao mesmo tempo, protegem os direitos das partes interessadas e os esforços de conservação.	Certificação orgânica	A produção de óleo de semente de fruta milagrosa (Synsepalum dulcificum) por meio da extração de fluido supercrítico enfrenta vários riscos de qualidade em toda a sua cadeia de produção. Isso inclui riscos de processamento, como problemas de controle de temperatura e pressão, pureza de CO2 e tempo de exposição; riscos de matéria-prima envolvendo qualidade de sementes, teor de umidade e preparação; e riscos de armazenamento, como oxidação, contaminação e integridade da embalagem. Esses riscos podem ser mitigados por meio de controles rígidos de processo, uso de CO2 de alta pureza, especificações adequadas de qualidade de sementes, condições de armazenamento apropriadas, parâmetros de extração validados e testes regulares de qualidade.	O gerenciamento sustentável de resíduos de sementes de frutas milagrosas após a extração supercrítica de CO2 oferece várias oportunidades de valorização que apoiam os princípios da economia circular. O material de semente usado pode ser transformado em insumos agrícolas valiosos, como fertilizantes orgânicos, corretivos de solo ou biocarvão, melhorando a saúde do solo e reduzindo o desperdício. As aplicações industriais incluem a recuperação de compostos bioativos, proteínas e fibras remanescentes para uso em vários setores. Os resíduos também podem ser convertidos em bioenergia por meio da geração de biogás ou da produção de combustível de biomassa, contribuindo para as metas de energia renovável. Essas abordagens não apenas minimizam o impacto ambiental por meio da redução do descarte de resíduos, mas também criam fontes de receita adicionais por meio de produtos de valor agregado. Essa estratégia abrangente de gerenciamento de resíduos apoia o desenvolvimento sustentável fechando os ciclos de recursos, reduzindo o impacto ambiental, criando oportunidades econômicas e promovendo a eficiência de recursos na cadeia de produção.
48	167	1	Local and indigenous communities play a key role in sourcing Astrocaryum Chambira sustainably. This initiative supports community-based economies and incentivizes conservation.	Certification of Origin	Textile industry safety and environmental standards	N/A	Variability in fiber quality due to environmental conditions, Processing inconsistencies affecting textile quality, Contaminants in raw materials affecting final product quality.	Circular solutions can be applied to textile end-of-life management (recycling, composting).
49	167	2	Las comunidades locales e indígenas desempeñan un papel clave en el abastecimiento sostenible de Astrocaryum Chambira. Esta iniciativa apoya las economías basadas en la comunidad e incentiva la conservación.	Certificación de origen	Normas ambientales y de seguridad de la industria textil	N/A	Variabilidad en la calidad de la fibra debido a las condiciones ambientales, inconsistencias en el procesamiento que afectan a la calidad textil, contaminantes en las materias primas que afectan a la calidad del producto final.	Las soluciones circulares se pueden aplicar a la gestión del final de la vida útil de los textiles (reciclaje, compostaje).
50	167	3	As comunidades locais e indígenas desempenham um papel fundamental no fornecimento sustentável de Astrocaryum Chambira. Essa iniciativa apoia economias baseadas na comunidade e incentiva a conservação.	Certificação de origem	Padrões ambientais e de segurança da indústria têxtil	N/A	Variabilidade na qualidade da fibra devido às condições ambientais, inconsistências de processamento que afetam a qualidade têxtil, contaminantes nas matérias-primas que afetam a qualidade do produto final.	As soluções circulares podem ser aplicadas à gestão do fim da vida útil dos têxteis (reciclagem, compostagem).
51	166	1	Local and indigenous communities play a key role in sourcing Mauritia flexuosa sustainably. This initiative supports community-based economies and incentivizes conservation.	Certification of Origin	Textile industry safety and environmental standards	N/A	Variability in fiber quality due to environmental conditions, Processing inconsistencies affecting textile quality, Contaminants in raw materials affecting final product quality.	Circular solutions can be applied to textile end-of-life management (recycling, composting).
52	166	2	Las comunidades locales e indígenas desempeñan un papel clave en el abastecimiento sostenible de Mauritia flexuosa. Esta iniciativa apoya las economías basadas en la comunidad e incentiva la conservación.	Certificación de origen	Normas ambientales y de seguridad de la industria textil	N/A	Variabilidad en la calidad de la fibra debido a las condiciones ambientales, inconsistencias en el procesamiento que afectan a la calidad textil, contaminantes en las materias primas que afectan a la calidad del producto final.	Las soluciones circulares se pueden aplicar a la gestión del final de la vida útil de los textiles (reciclaje, compostaje).
53	166	3	As comunidades locais e indígenas desempenham um papel fundamental no abastecimento sustentável da Mauritia flexuosa. Essa iniciativa apoia economias baseadas na comunidade e incentiva a conservação.	Certificação de origem	Padrões ambientais e de segurança da indústria têxtil	N/A	Variabilidade na qualidade da fibra devido às condições ambientais, inconsistências de processamento que afetam a qualidade têxtil, contaminantes nas matérias-primas que afetam a qualidade do produto final.	As soluções circulares podem ser aplicadas à gestão do fim da vida útil dos têxteis (reciclagem, compostagem).
54	170	1	Local and indigenous communities in Ecuador play a vital role in the cultivation, harvesting, and early-stage processing of native crops such as lupin (chocho) and sacha inchi. Their ancestral knowledge supports sustainable and regenerative agricultural practices that align with the local ecosystem. As part of our model, we aim to empower these communities to carry out the initial handling and pre-treatment of raw materials such as cleaning, drying, and sorting at the farm level. This not only enhances the quality of the biomass entering the value chain but also creates opportunities for fair trade, income generation, and long-term rural development.	N/A	Environmental Regulations, compliance with the Unified Text of Secondary Environmental Legislation (TULSMA) issued by the Ministry of Environment, which governs the sustainable use of natural resources, waste management, emissions, and environmental impact assessments.\n\nSanitary and Food Safety Regulations, all production must meet the requirements of ARCSA (Agencia Nacional de Regulación, Control y Vigilancia Sanitaria), including product registration, labeling, and good manufacturing practices (BPM/GMP).\n\nAgricultural and Organic Certification, if applying for organic or sustainable certifications, compliance with MAG (Ministry of Agriculture and Livestock) regulations is required, along with international standards like USDA Organic or EU Organic when exporting.\n\nTrade and Commercial Regulations, compliance with local and international trade laws, customs procedures, and intellectual property protections, including trademarks and technical patents related to biomass transformation.	AWA Nutrition is seeking key certifications to strengthen the quality and sustainability of its production. We already hold Good Manufacturing Practices (GMP) certification, which guarantees food safety and consistent production standards, and are in the process of considering B Corp certification, which assesses the company's overall social and environmental performance, governance, and community impact. While certifications such as Non-GMO Project Verified, Vegan, and Gluten-Free were considered, they were deemed less suitable at this stage of product development.	Organic raw materials may have variability in composition, contamination by pests or microbes, and inconsistent quality due to environmental factors, which affect the final product's safety and performance if not properly controlled.	Waste from the transformation process can be managed through valorization strategies such as composting, bioenergy production, or creating by-products like animal feed or biofertilizers, minimizing environmental impact and promoting circular economy principles.
55	170	2	Las comunidades locales e indígenas de Ecuador desempeñan un papel vital en el cultivo, la cosecha y el procesamiento inicial de cultivos nativos como el altramuz (chocho) y el sacha inchi. Sus conocimientos ancestrales respaldan prácticas agrícolas sostenibles y regenerativas que se alinean con el ecosistema local. Como parte de nuestro modelo, nuestro objetivo es empoderar a estas comunidades para que lleven a cabo la manipulación inicial y el pretratamiento de las materias primas, como la limpieza, el secado y la clasificación a nivel de granja. Esto no solo mejora la calidad de la biomasa que entra en la cadena de valor, sino que también crea oportunidades para el comercio justo, la generación de ingresos y el desarrollo rural a largo plazo.	N/A	Regulaciones ambientales, cumplimiento del Texto Unificado de Legislación Ambiental Secundaria (TULSMA) emitido por el Ministerio de Medio Ambiente, que rige el uso sostenible de los recursos naturales, la gestión de residuos, las emisiones y las evaluaciones de impacto ambiental.\n\nSegún las normas sanitarias y de seguridad alimentaria, toda la producción debe cumplir con los requisitos de la ARCSA (Agencia Nacional de Regulación, Control y Vigilancia Sanitaria), incluidos el registro de los productos, el etiquetado y las buenas prácticas de fabricación (BPM/GMP).\n\nCertificación agrícola y orgánica: si se solicita una certificación orgánica o sostenible, es necesario cumplir con las normas del MAG (Ministerio de Agricultura y Ganadería), junto con las normas internacionales, como las del USDA Organic o EU Organic, a la hora de exportar.\n\nLas normas comerciales y comerciales, el cumplimiento de las leyes comerciales locales e internacionales, los procedimientos aduaneros y las protecciones de la propiedad intelectual, incluidas las marcas comerciales y las patentes técnicas relacionadas con la transformación de la biomasa.	AWA Nutrition busca certificaciones clave para fortalecer la calidad y la sostenibilidad de su producción. Ya contamos con la certificación de buenas prácticas de fabricación (GMP), que garantiza la seguridad alimentaria y estándares de producción consistentes, y estamos considerando la posibilidad de obtener la certificación B Corp, que evalúa el desempeño social y ambiental general de la empresa, la gobernanza y el impacto comunitario. Si bien se tuvieron en cuenta las certificaciones Non-GMO Project Verified, Vegan y Gluten, estas se consideraron menos adecuadas en esta etapa del desarrollo del producto.	Las materias primas orgánicas pueden tener variabilidad en la composición, contaminación por plagas o microbios y una calidad inconsistente debido a factores ambientales, que afectan la seguridad y el rendimiento del producto final si no se controlan adecuadamente.	Los residuos del proceso de transformación se pueden gestionar mediante estrategias de valorización como el compostaje, la producción de bioenergía o la creación de subproductos como piensos para animales o biofertilizantes, minimizando el impacto ambiental y promoviendo los principios de la economía circular.
56	170	3	As comunidades locais e indígenas no Equador desempenham um papel vital no cultivo, na colheita e no processamento inicial de culturas nativas, como tremoço (chocho) e sacha inchi. Seu conhecimento ancestral apóia práticas agrícolas sustentáveis e regenerativas que se alinham com o ecossistema local. Como parte do nosso modelo, pretendemos capacitar essas comunidades a realizar o manuseio inicial e o pré-tratamento de matérias-primas, como limpeza, secagem e triagem no nível da fazenda. Isso não apenas melhora a qualidade da biomassa que entra na cadeia de valor, mas também cria oportunidades para comércio justo, geração de renda e desenvolvimento rural de longo prazo.	N/A	Regulamentos ambientais, em conformidade com o Texto Unificado de Legislação Ambiental Secundária (TULSMA) emitido pelo Ministério do Meio Ambiente, que rege o uso sustentável de recursos naturais, gestão de resíduos, emissões e avaliações de impacto ambiental.\n\nRegulamentos Sanitários e de Segurança Alimentar, toda a produção deve atender aos requisitos da ARCSA (Agencia Nacional de Regulación, Controle e Vigilância Sanitária), incluindo registro de produtos, rotulagem e boas práticas de fabricação (BPM/GMP).\n\nCertificação Agrícola e Orgânica, ao solicitar certificações orgânicas ou sustentáveis, é necessária a conformidade com os regulamentos do MAG (Ministério da Agricultura e Pecuária), juntamente com padrões internacionais como USDA Organic ou EU Organic ao exportar.\n\nRegulamentos comerciais e comerciais, conformidade com leis comerciais locais e internacionais, procedimentos alfandegários e proteções de propriedade intelectual, incluindo marcas registradas e patentes técnicas relacionadas à transformação de biomassa.	A AWA Nutrition está buscando certificações importantes para fortalecer a qualidade e a sustentabilidade de sua produção. Já possuímos a certificação Good Manufacturing Practices (GMP), que garante a segurança alimentar e padrões de produção consistentes, e estamos considerando a certificação B Corp, que avalia o desempenho social e ambiental geral da empresa, a governança e o impacto na comunidade. Embora certificações como Non-GMO Project Verified, Vegan e Gluten-Free tenham sido consideradas, elas foram consideradas menos adequadas nesse estágio de desenvolvimento do produto.	As matérias-primas orgânicas podem ter variabilidade na composição, contaminação por pragas ou micróbios e qualidade inconsistente devido a fatores ambientais, que afetam a segurança e o desempenho do produto final se não forem controlados adequadamente.	Os resíduos do processo de transformação podem ser gerenciados por meio de estratégias de valorização, como compostagem, produção de bioenergia ou criação de subprodutos, como ração animal ou biofertilizantes, minimizando o impacto ambiental e promovendo os princípios da economia circular.
57	220	1	Local communities play an important role; For açaí, local and indigenous communities in the Bolivian Amazon harvest the fruit from agroforestry systems (SAF), ensuring it comes from standing forests rather than cleared land. These communities are organized into producer associations, which sell directly to the state-owned Bolivian food company. We mandate that all açaí purchased through this channel originates from sustainable, forest-friendly systems that protect biodiversity and support local livelihoods.\nFor quinoa, high-Andean indigenous communities produce the grain using traditional organic methods protecting native prairies and wetlands (bofedales). They sell their harvest to beneficiadoras, companies that clean the quinoa . We select source from communities meeting our quality and sustainability standards. In both supply chains, communities are active stewards of their ecosystems, and our sourcing model reinforces their role while ensuring product quality and traceability.	In Bolivia, there were not specific law to access biomass, specially for food.	This used to be regulated by the Ministry of Environment and Water, however, with the new government this ministry was removed.	N/A	Even with certified organic production, crops can absorb synthetic pesticide residues from the environment, through contaminated soil, water, or airborne drift from neighboring conventional farms.  During production, processing, or storage, unintended botanical impurities can enter the supply chain. This includes cross-contact with allergens or commingling with conventional materials, posing risks for consumers with sensitivities \nTherefore, for us is a key component to have a rigorous supplier verification, traceability systems, and supplemental testing help safeguard organic integrity.	Since we purchase pre-cleaned quinoa (beneficiada) and lyophilized açaí, on-site organic waste is minimal. Our primary waste stream is packaging materials. Management focuses on circular principles: ensuring suppliers valorize quinoa husks and saponins locally, and exploring partnerships to recycle or repurpose used aseptic packaging like Tetra Pak. In any case, we will ensure that waste is minimized and any residual materials are reintegrated into productive cycles.
58	220	2	Las comunidades locales desempeñan un papel importante; en el caso del açaí, las comunidades locales e indígenas de la Amazonía boliviana cosechan la fruta de los sistemas agroforestales (SAF), asegurándose de que provenga de bosques en pie y no de tierras taladas. Estas comunidades están organizadas en asociaciones de productores, que venden directamente a la empresa estatal de alimentos boliviana. Exigimos que todo el açaí comprado a través de este canal provenga de sistemas sostenibles y respetuosos con los bosques que protegen la biodiversidad y apoyan los medios de vida locales.\nEn el caso de la quinua, las comunidades indígenas altoandinas producen el grano utilizando métodos orgánicos tradicionales que protegen las praderas y humedales nativos (bofedales). Venden su cosecha a las beneficiadoras, empresas que limpian la quinua. Seleccionamos productos de comunidades que cumplen con nuestros estándares de calidad y sostenibilidad. En ambas cadenas de suministro, las comunidades son guardianas activas de sus ecosistemas, y nuestro modelo de abastecimiento refuerza su papel al tiempo que garantiza la calidad y la trazabilidad de los productos.	En Bolivia, no había una ley específica para acceder a la biomasa, especialmente para la alimentación.	Esto solía estar regulado por el Ministerio de Medio Ambiente y Agua, sin embargo, con el nuevo gobierno, este ministerio fue eliminado.	N/A	Incluso con una producción orgánica certificada, los cultivos pueden absorber los residuos de pesticidas sintéticos del medio ambiente, a través del suelo contaminado, el agua o la deriva aérea de las granjas convencionales vecinas. Durante la producción, el procesamiento o el almacenamiento, las impurezas botánicas no deseadas pueden entrar en la cadena de suministro. Esto incluye el contacto cruzado con alérgenos o la mezcla con materiales convencionales, lo que supone un riesgo para los consumidores sensibles \nPor lo tanto, para nosotros es un componente clave contar con una rigurosa verificación de los proveedores, sistemas de trazabilidad y pruebas complementarias que ayuden a proteger la integridad orgánica.	Dado que compramos quinua previamente limpiada (beneficiada) y açaí liofilizado, los residuos orgánicos in situ son mínimos. Nuestro principal flujo de residuos son los materiales de envasado. La gestión se centra en principios circulares: garantizar que los proveedores valorizan las cáscaras de quinua y las saponinas a nivel local y explorar asociaciones para reciclar o reutilizar los envases asépticos usados, como Tetra Pak. En cualquier caso, nos aseguraremos de minimizar los residuos y de que cualquier material residual se reintegre en los ciclos productivos.
59	220	3	As comunidades locais desempenham um papel importante; Para o açaí, as comunidades locais e indígenas da Amazônia boliviana colhem a fruta dos sistemas agroflorestais (SAF), garantindo que ela venha de florestas em pé e não de terras desmatadas. Essas comunidades são organizadas em associações de produtores, que vendem diretamente para a empresa estatal boliviana de alimentos. Exigimos que todo o açaí comprado por meio desse canal seja proveniente de sistemas sustentáveis e favoráveis à floresta que protegem a biodiversidade e apoiam os meios de subsistência locais.\nPara a quinoa, as comunidades indígenas dos Altos Andes produzem o grão usando métodos orgânicos tradicionais que protegem as pradarias e zonas úmidas nativas (bofedales). Eles vendem sua colheita para beneficiadoras, empresas que limpam a quinoa. Selecionamos fontes de comunidades que atendem aos nossos padrões de qualidade e sustentabilidade. Em ambas as cadeias de suprimentos, as comunidades administram ativamente seus ecossistemas, e nosso modelo de fornecimento reforça seu papel, garantindo a qualidade e a rastreabilidade do produto.	Na Bolívia, não havia uma lei específica para acessar a biomassa, especialmente para alimentos.	Isso costumava ser regulamentado pelo Ministério do Meio Ambiente e da Água, no entanto, com o novo governo, esse ministério foi removido.	N/A	Mesmo com a produção orgânica certificada, as plantações podem absorver resíduos de pesticidas sintéticos do meio ambiente, por meio de solo contaminado, água ou deriva aérea de fazendas convencionais vizinhas. Durante a produção, processamento ou armazenamento, impurezas botânicas não intencionais podem entrar na cadeia de suprimentos. Isso inclui o contato cruzado com alérgenos ou a mistura com materiais convencionais, representando riscos para consumidores com sensibilidades \nPortanto, para nós é um componente essencial ter uma verificação rigorosa do fornecedor, sistemas de rastreabilidade e testes complementares que ajudem a proteger a integridade orgânica.	Como compramos quinoa pré-limpa (beneficiada) e açaí liofilizado, o desperdício orgânico no local é mínimo. Nosso principal fluxo de resíduos são materiais de embalagem. A administração se concentra em princípios circulares: garantir que os fornecedores valorizem as cascas e saponinas de quinoa localmente e explorar parcerias para reciclar ou reutilizar embalagens assépticas usadas, como a Tetra Pak. Em qualquer caso, garantiremos que o desperdício seja minimizado e que quaisquer materiais residuais sejam reintegrados aos ciclos produtivos.
60	219	1	It does not apply.	In the case of Microbial Consortium, the consultation of the INIA will be consulted if any permit applies, since it is extracted from the same bacteria and fungi found in wastewater from industries extracting crude palm oil. In addition, SERFOR will be consulted for the use of Hermetia illucens larval biomass for the production of feed.	- Supreme Decree No. 004-2017-MINAM - Environmental Quality Standards for Water and establishes complementary provisions.\n- Guidelines on environment, health and safety VEGETABLE OIL PROCESSING from the World Bank's International Financial Cooperation.	- Solid Waste Operating Company awarded by MINAM.\n- ISO 14001 and 9001.	High concentrations of heavy metals in wastewater and solid waste (broom and palm fiber), due to poor agricultural practices in the fertilization of plantations, poor practices during the crude palm oil extraction process, and inputs not suitable for the treatment process.	STARI YAQUA technology allows palm industries to value solid waste (broom and fiber) and wastewater, as they are transformed into clean water, organic fertilizer and alternative protein source.
61	219	2	No aplica.	En el caso de Consorcio microbiano se realizará la consulta la consulta al INIA si aplica algún permiso, puesto que es extraído a partir de las mismas bacterias y hongos que se encuentran en el agua residual de industrias extractoras de aceite crudo de palma. Además, se realizará la consulta al SERFOR para el uso de la biomasa de larvas de Hermetia illucens para la elaboración de piensos.	- Decreto Supremo N° 004-2017-MINAM - Estándares de Calidad Ambiental para Agua y establece disposiciones complementarias.\n- Guías sobre medio ambiente, salud y seguridad   PROCESAMIENTO DE ACEITE VEGETAL de la Cooperación Financiera Internacional del Banco Mundial.	- Empresa Operadora de Residuos Sólidos otorgado por el MINAM.\n- ISO 14001 y 9001.	Altas concentraciones de metales pesados en aguas residuales y residuos sólidos (escobajo y fibra de palma), debido a malas prácticas agrícolas en la fertilización de las plantaciones, malas prácticas durante el proceso de extracción de aceite crudo de palma, insumos no adecuado para el proceso de tratamiento.	La tecnología STARI YAQUA permite a las industrias de palma valorizar los residuos sólidos (escobajo y fibra) y aguas residuales, ya que son transformados en agua limpia, abono orgánico y fuente de proteína alternativa.
62	219	3	Isso não se aplica.	No caso do Consórcio Microbiano, a consulta do INIA será consultada se houver autorização, uma vez que é extraída das mesmas bactérias e fungos encontrados nas águas residuais das indústrias que extraem óleo de palma bruto. Além disso, o SERFOR será consultado para o uso da biomassa larval de Hermetia illucens para a produção de ração.	- Decreto Supremo nº 004-2017-MINAM - Padrões de Qualidade Ambiental da Água e estabelece disposições complementares.\n- Diretrizes sobre meio ambiente, saúde e segurança PROCESSAMENTO DE ÓLEO VEGETAL da Cooperação Financeira Internacional do Banco Mundial.	- Empresa Operadora de Resíduos Sólidos premiada pelo MINAM.\n- ISO 14001 e 9001.	Altas concentrações de metais pesados em águas residuais e resíduos sólidos (fibra de vassoura e palma), devido às más práticas agrícolas na fertilização das plantações, às más práticas durante o processo de extração do óleo de palma bruto e aos insumos inadequados para o processo de tratamento.	A tecnologia STARI YAQUA permite que as indústrias de palmeiras valorizem resíduos sólidos (vassoura e fibra) e águas residuais, à medida que são transformados em água limpa, fertilizante orgânico e fonte alternativa de proteína.
63	211	1	The intervention of CTeI in territories with high biocultural density was based on epistemic justice. Through Knowledge Dialogues, the translation between Traditional (CT) and Scientific (CC) Knowledge was enabled, in a community-validated process to strengthen technical autonomy in the sustainable management of fungal resources. This governance framework promotes multiversality to overcome historical asymmetries and the CT-CC dichotomy. On this basis, the Intercultural Polycentric Governance Model (MGPI) was co-created, which integrates Intellectual Property (IP) management tables and the figure of the Technological Ambassador (ET). As a bicultural bridge, ET is key to continuous feedback, local technological appropriation and the co-development of cultivation systems. In this way, it seeks to ensure that communities are integrated into the value chain not as suppliers of raw materials, but as knowledge actors.	The initiative has implemented a comprehensive stakeholder management plan, consolidating a technical and regulatory dialogue with government entities such as the Government and Mayor's Office of Inírida, together with environmental and health authorities (CDA and ICA), ensuring coordination and institutional feedback. At the community level, permanent communication is maintained with the different levels of indigenous governance, from the CIMTARAI Council to local assemblies, formalizing a Framework Agreement for Cooperation with the community. Through Resolution ST-1324 of October 16, 2024, the Ministry of the Interior determined that prior consultation was not necessary, confirming the legitimacy of the process. With regard to Access to Genetic Resources, Symbiont processed the research phase, while the other commercial phase will be managed by ASOEICO, ensuring its role as guardian of the resource and consistency with the MGPI.	The Intercultural Polycentric Governance Model (MGPI) operates under a logic of multiversality with autonomous and interdependent decision centers. It conceives resources as biocultural heritage, not as market assets. The model articulates two nodes: the business one, focused on the viability of R+D+i to generate high-value products; and the community one, as the sovereign guardian of heritage, which exercises epistemic and territorial sovereignty. Both operate without hierarchy, coordinated by co-created rules and articulated by a Technological Ambassador who translates and executes the agreements. The system ensures an equitable redistribution of benefits, reinvesting surpluses in collective well-being and socio-ecological integrity, while ensuring financial returns greater than the opportunity cost of the capital invested.	Union for Ethical BioTrade - UEBT\nNatural and Organic Certification For Cosmetics - COSMOS	The central challenge of the initiative is not technological, but rather the construction of trust and the equitable integration of ancient knowledge. The challenge lies in ensuring the scientific replicability of traditional knowledge without subjecting it to the exclusive validation of Western science, guaranteeing the robustness of the results. The current regulatory framework, such as Andean Decision 391, is strategically insufficient, its procedural and state-centric approach regulates “access” to resources, but omits the “relationship” with their guardians. By treating communities as consulted third parties and not as sovereign partners, this framework perpetuates asymmetries of power and hinders the social license to operate. Consequently, regulatory compliance is a necessary but insufficient condition for the sustainability of initiatives. To overcome this structural barrier, the MGPI was implemented as a methodological strategy that builds intercultural governance and genuine cooperation.	Crop waste, once the mycelium loses its capacity to produce basidiocarps and after the primary extraction process, is used as waste biomass in digester systems implemented by the community. The resulting compost is then used in their family productive units (conucos or chagras).
64	211	2	La intervención de CTeI en territorios de alta densidad biocultural se fundamentó en la justicia epistémica. A través de Diálogos de Saberes se habilitó la traducción entre Conocimiento Tradicional (CT) y Científico (CC), en un proceso validado comunitariamente para fortalecer la autonomía técnica en el manejo sostenible de recursos fúngicos. Este marco de gobernanza promueve la pluriversalidad para superar asimetrías históricas y la dicotomía CT-CC. Sobre esta base se co-creó el Modelo de Gobernanza Policéntrico Intercultural (MGPI), que integra mesas de gestión de Propiedad Intelectual (PI) y la figura del Embajador Tecnológico (ET). Como puente bicultural, el ET resulta clave para la retroalimentación continua, la apropiación tecnológica local y el co-desarrollo de los sistemas de cultivo. De esta manera se busca que las comunidades se integren a la cadena de valor no cómo proveedores de materia prima, sino como actores de conocimiento.	La iniciativa ha implementado un plan integral de gestión de interesados, consolidando un diálogo técnico y regulatorio con entidades gubernamentales como la Gobernación y Alcaldía de Inírida, junto con autoridades ambientales y sanitarias (CDA e ICA), garantizando articulación y retroalimentación institucional. En el ámbito comunitario, se mantiene comunicación permanente con los distintos niveles de gobernanza indígena, desde el Consejo CIMTARAI hasta las asambleas locales, formalizando un Convenio Marco de Cooperación con la comunidad. Mediante la Resolución ST-1324 del 16 de octubre de 2024, el Ministerio del Interior determinó que no era necesaria la consulta previa, ratificando la legitimidad del proceso. En materia de Acceso a Recursos Genéticos, Symbiont tramitó la fase investigativa, mientras que el otro sí comercial será gestionado por ASOEICO, asegurando su rol como custodio del recurso y la coherencia con el MGPI.	El Modelo de Gobernanza Policéntrico Intercultural (MGPI) opera bajo una lógica de pluriversalidad con centros de decisión autónomos e interdependientes. Concibe los recursos como patrimonio biocultural, no como activos de mercado. El modelo articula dos nodos: el empresarial, enfocado en la viabilidad de I+D+i para generar productos de alto valor; y el comunitario, como custodio soberano del patrimonio, que ejerce soberanía epistémica y territorial. Ambos operan sin jerarquía, coordinados por reglas co-creadas y articulados por un Embajador Tecnológico que traduce y ejecuta los acuerdos. El sistema asegura una redistribución equitativa de beneficios, reinvirtiendo excedentes en el bienestar colectivo e integridad socioecológica, al tiempo que garantiza retornos financieros superiores al costo de oportunidad del capital invertido.	Union for Ethical BioTrade - UEBT\nNatural and Organic Certification For Cosmetics - COSMOS	El desafío central de la iniciativa no es tecnológico, sino la construcción de confianza y la integración equitativa del conocimiento ancestral. El reto radica en asegurar la replicabilidad científica de los saberes tradicionales sin subyugarlos a la validación exclusiva de la ciencia occidental, garantizando la robustez de los resultados. El marco normativo vigente, como la Decisión Andina 391, resulta estratégicamente insuficiente, su enfoque procedimental y estatal-céntrico regula el “acceso” a los recursos, pero omite la “relación” con sus custodios. Al tratar a las comunidades como terceros consultados y no como socios soberanos, este marco perpetúa asimetrías de poder y obstaculiza la licencia social para operar. En consecuencia, el cumplimiento normativo es una condición necesaria pero insuficiente para la sostenibilidad de las iniciativas. Para superar esta barrera estructural, se implementó el MGPI como estrategia metodológica que construye gobernanza intercultural y cooperación genuina.	Los residuos del cultivo, una vez que el micelio pierde su capacidad de producir basidiocarpos y tras el proceso de extracción primaria, se aprovechan como biomasa residual en sistemas de pacas digestoras implementados por la comunidad. El compost resultante se utiliza posteriormente en sus unidades productivas familiares (conucos o chagras).
65	211	3	A intervenção do CTEi em territórios com alta densidade biocultural foi baseada na justiça epistêmica. Por meio de Diálogos de Conhecimento, a tradução entre o conhecimento tradicional (CT) e o científico (CC) foi possibilitada, em um processo validado pela comunidade para fortalecer a autonomia técnica no manejo sustentável dos recursos fúngicos. Essa estrutura de governança promove a multiversalidade para superar as assimetrias históricas e a dicotomia CT-CC. Com base nisso, foi co-criado o Modelo de Governança Policêntrica Intercultural (MGPI), que integra tabelas de gerenciamento de Propriedade Intelectual (IP) e a figura do Embaixador Tecnológico (ET). Como uma ponte bicultural, a ET é fundamental para o feedback contínuo, a apropriação tecnológica local e o co-desenvolvimento de sistemas de cultivo. Dessa forma, busca garantir que as comunidades sejam integradas à cadeia de valor não como fornecedoras de matérias-primas, mas como atores do conhecimento.	A iniciativa implementou um plano abrangente de gestão das partes interessadas, consolidando um diálogo técnico e regulatório com entidades governamentais, como o Governo e a Prefeitura de Inírida, juntamente com as autoridades ambientais e de saúde (CDA e ICA), garantindo a coordenação e o feedback institucional. No nível da comunidade, a comunicação permanente é mantida com os diferentes níveis de governança indígena, do Conselho CIMTARAI às assembleias locais, formalizando um Acordo-Quadro de Cooperação com a comunidade. Por meio da Resolução ST-1324 de 16 de outubro de 2024, o Ministério do Interior determinou que a consulta prévia não era necessária, confirmando a legitimidade do processo. Com relação ao Acesso aos Recursos Genéticos, a Symbiont processou a fase de pesquisa, enquanto a outra fase comercial será gerenciada pela ASOEICO, garantindo seu papel de guardiã do recurso e consistência com o MGPI.	O Modelo de Governança Policêntrica Intercultural (MGPI) opera sob uma lógica de multiversalidade com centros de decisão autônomos e interdependentes. Ela concebe os recursos como patrimônio biocultural, não como ativos de mercado. O modelo articula dois nós: o empresarial, focado na viabilidade da P+D+i para gerar produtos de alto valor; e o comunitário, como guardião soberano do patrimônio, que exerce soberania epistêmica e territorial. Ambos operam sem hierarquia, coordenados por regras co-criadas e articulados por um Embaixador Tecnológico que traduz e executa os acordos. O sistema garante uma redistribuição equitativa dos benefícios, reinvestindo os excedentes no bem-estar coletivo e na integridade socioecológica, ao mesmo tempo em que garante retornos financeiros maiores do que o custo de oportunidade do capital investido.	União para o BioComércio Ético - UEBT\nCertificação natural e orgânica para cosméticos - COSMOS	O desafio central da iniciativa não é tecnológico, mas sim a construção da confiança e a integração equitativa do conhecimento antigo. O desafio está em garantir a replicabilidade científica do conhecimento tradicional sem submetê-lo à validação exclusiva da ciência ocidental, garantindo a robustez dos resultados. O marco regulatório atual, como a Decisão Andina 391, é estrategicamente insuficiente, sua abordagem processual e centrada no estado regula o “acesso” aos recursos, mas omite o “relacionamento” com seus guardiões. Ao tratar as comunidades como terceiros consultados e não como parceiros soberanos, essa estrutura perpetua assimetrias de poder e dificulta a licença social para operar. Consequentemente, a conformidade regulatória é uma condição necessária, mas insuficiente, para a sustentabilidade das iniciativas. Para superar essa barreira estrutural, o MGPI foi implementado como uma estratégia metodológica que constrói governança intercultural e cooperação genuína.	Resíduos agrícolas, uma vez que o micélio perde sua capacidade de produzir basidiocarpos e após o processo primário de extração, são usados como biomassa residual em sistemas digestores implementados pela comunidade. O composto resultante é então usado em suas unidades produtivas familiares (conucos ou chagras).
\.


--
-- Data for Name: Scalability; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Scalability" (id, id_transformation, id_language, id_climate, technical_scalability, technical_scalability_challenges, required_equipment, required_supplies, required_skills, min_value, min_unit, max_value, max_unit, logistical_scalability, logistical_scalability_challenges, economical_scalability, economical_scalability_challenges, geographical_location, annual_availability) FROM stdin;
3	17	1	8	yes	The scalability could have problems associated with low conversions due to accumulation of toxic products as well as other by-products in the fermentation broth.	{mill,drier}	{"strong acid","strong base"}	{"chemical engineering","industrial plant design"}	1	kg	10	kg	yes	Banana waste has a high water content, so it would be a potential challenge to transport it to the milling and drying facilities.	no	The circular economy is a new global trend, and sometimes a complex subject to understand, so it becomes a challenge to attract private domestic or foreign investment focused on waste utilization. In many cases, investors do not trust the value of agro-industrial waste.	\N	4095
4	17	2	8	yes	La escalabilidad podría tener problemas asociados con las bajas conversiones debido a la acumulación de productos tóxicos y otros subproductos en el caldo de fermentación.	{molino,"más seco"}	{"ácido fuerte","base fuerte"}	{"ingeniería química","diseño de planta industrial"}	1	kg	10	kg	yes	Los residuos de banano tienen un alto contenido de agua, por lo que transportarlos a las instalaciones de molienda y secado sería un desafío potencial.	no	La economía circular es una nueva tendencia mundial y, a veces, un tema complejo de entender, por lo que se convierte en un desafío atraer inversiones privadas nacionales o extranjeras centradas en la utilización de residuos. En muchos casos, los inversores no confían en el valor de los residuos agroindustriales.	\N	4095
5	17	3	8	yes	A escalabilidade pode ter problemas associados a baixas conversões devido ao acúmulo de produtos tóxicos e outros subprodutos no caldo de fermentação.	{moinho,secador}	{"ácido forte","base forte"}	{"engenharia química","projeto de planta industrial"}	1	kg	10	kg	yes	Os resíduos de banana têm um alto teor de água, portanto, seria um desafio potencial transportá-los para as instalações de moagem e secagem.	no	A economia circular é uma nova tendência global e, às vezes, um assunto complexo de entender, por isso se torna um desafio atrair investimentos privados nacionais ou estrangeiros com foco na utilização de resíduos. Em muitos casos, os investidores não confiam no valor dos resíduos agroindustriais.	\N	4095
9	86	1	15	yes	Designing a continuous reactor for hydrothermal conversion, which contains a screw auger to simulate the pressure conditions obtained in laboratory scale (performed in batch operation with high-pressure reactors).	{"Screw auger-based continuous reactor."}	{"Subcritical water injection (temperature range between 180-250°C)"}	{"thermochemical conversion","large-scale biomass conversion","life cycle assessment","wastewater treatment"}	100	\N	1000	\N	no	The construction of the continuous reactor.	no	No techno-economical analysis of this technology is clear when comparing to other technologies. Is it really profiteable?	\N	4095
10	86	2	15	yes	Diseño de un reactor continuo de conversión hidrotérmica, que contiene un tornillo sinfín para simular las condiciones de presión obtenidas a escala de laboratorio (realizado en funcionamiento por lotes con reactores de alta presión).	{"Reactor continuo a base de tornillo sinfín."}	{"Inyección de agua subcrítica (rango de temperatura entre 180-250 °C)"}	{"conversión termoquímica","conversión de biomasa a gran escala","evaluación del ciclo de vida","tratamiento de aguas residuales"}	100	\N	1000	\N	no	La construcción del reactor continuo.	no	Ningún análisis tecnoeconómico de esta tecnología es claro si se compara con otras tecnologías. ¿Es realmente rentable?	\N	4095
11	86	3	15	yes	Projetando um reator contínuo para conversão hidrotérmica, que contém uma rosca helicoidal para simular as condições de pressão obtidas em escala de laboratório (realizadas em operação em lote com reatores de alta pressão).	{"Reator contínuo baseado em trado helicoidal."}	{"Injeção de água subcrítica (faixa de temperatura entre 180-250° C)"}	{"conversão termoquímica","conversão de biomassa em grande escala","avaliação do ciclo de vida","tratamento de águas residuais"}	100	\N	1000	\N	no	A construção do reator contínuo.	no	Nenhuma análise técnico-econômica dessa tecnologia é clara quando comparada com outras tecnologias. É realmente lucrativo?	\N	4095
12	92	1	5	yes	In order to scale up, it is necessary to perform stability studies over longer periods of time and test more variables such as different pH, high temperatures and different water contents. The use of NADESs in large scale become an economical limitation, therefore ethanol has been identified as the most feasible solvent.\nEnergy consumption can be reduced with the implementation of heating systems using steam or hot fluids rather than electrical heating elements.	{"Thermo Scientific Centrifuge","Thermo Scientific vacuum pump","Mixing Tank",Shaker,Grinder,Dryer,Filters,Evaporator,Condenser}	{OxiSelectTM,"Total Antioxidant Capacity (TAC)","Assay Kit Cell Biolabs",Filters,"Antibacterial assays","cytotoxic assays."}	{"chemical engineering","industrial plant design","food sciences and engineering"}	0.7	m3	9.1	m3	yes	To supply one month's demand of dye, it is necessary to visit 92 locations that use at least 100 avocados per day.\nStorage should be in a dark room at a temperature of 15-20°C, avoiding contact with sunlight	yes	The yield is 23%, which is low, but by choosing a relatively cheap raw material it is not so significant in the process, but this can be increased with the addition of a freeze-drying after washing, to extract all the moisture from the seed, which would be optimal for the extraction to be much more effective.\nIn terms of extraction time, this would decrease by 30%, which is a significant percentage for energy consumption, since the extractor is the equipment with the highest energy consumption.\nThe performance of the plant can be improved by implementing a plant for secondary products such as bioplastics, from the starch of the biomass residues obtained in the production of the dye, thus closing the cycle and obtaining two different high value-added products with potential applications in the pharmaceutical, nutraceutical, cosmetic, textile, paper and cardboard, packaging, inks, etc. industries.	\N	4095
13	92	2	5	yes	Para escalar, es necesario realizar estudios de estabilidad durante períodos de tiempo más prolongados y probar más variables, como diferentes niveles de pH, altas temperaturas y diferentes contenidos de agua. El uso de NADES a gran escala se convierte en una limitación económica, por lo que se ha identificado el etanol como el disolvente más factible.\nEl consumo de energía se puede reducir con la implementación de sistemas de calefacción que utilicen vapor o fluidos calientes en lugar de elementos de calefacción eléctricos.	{"Centrífuga Thermo Scientific","Bomba de vacío Thermo Scientific","Tanque de mezcla",Coctelera,Amoladora,Secadora,Filtros,Evaporador,Condensador}	{"OxiSelect TM","Capacidad antioxidante total (TAC)","Kit de ensayo Cell Biolabs",Filtros,"Ensayos antibacterianos","ensayos citotóxicos."}	{"ingeniería química","diseño de planta industrial","ciencias e ingeniería de los alimentos"}	0.7	m3	9.1	m3	yes	Para abastecer la demanda de colorante para un mes, es necesario visitar 92 lugares que utilizan al menos 100 aguacates por día.\nEl almacenamiento debe realizarse en una habitación oscura a una temperatura de 15-20° C, evitando el contacto con la luz solar	yes	El rendimiento es del 23%, lo cual es bajo, pero al elegir una materia prima relativamente barata no es tan significativo en el proceso, pero esto se puede aumentar añadiendo una liofilización después del lavado, para extraer toda la humedad de la semilla, lo que sería óptimo para que la extracción fuera mucho más eficaz.\nEn términos de tiempo de extracción, este disminuiría en un 30%, lo que es un porcentaje importante para el consumo de energía, ya que el extractor es el equipo con mayor consumo de energía.\nEl rendimiento de la planta puede mejorarse mediante la implementación de una planta para productos secundarios como los bioplásticos, a partir del almidón de los residuos de biomasa obtenidos en la producción del colorante, cerrando así el ciclo y obteniendo dos productos diferentes de alto valor añadido con posibles aplicaciones en las industrias farmacéutica, nutracéutica, cosmética, textil, papel y cartón, envases, tintas, etc.	\N	4095
14	92	3	5	yes	Para aumentar a escala, é necessário realizar estudos de estabilidade por longos períodos de tempo e testar mais variáveis, como diferentes pHs, altas temperaturas e diferentes teores de água. O uso de NADess em larga escala se torna uma limitação econômica, portanto, o etanol foi identificado como o solvente mais viável.\nO consumo de energia pode ser reduzido com a implementação de sistemas de aquecimento usando vapor ou fluidos quentes em vez de elementos de aquecimento elétrico.	{"Centrífuga Thermo Scientific","Bomba de vácuo Thermo Scientific","Tanque de mistura",Agitador,Moedor,Secador,Filtros,Evaporador,Condensador}	{"OxiSelect TM","Capacidade antioxidante total (TAC)","Kit de ensaio Cell Biolabs",Filtros,"Ensaios antibacterianos","ensaios citotóxicos."}	{"engenharia química","projeto de planta industrial","ciências e engenharia de alimentos"}	0.7	m3	9.1	m3	yes	Para suprir a demanda de corante de um mês, é necessário visitar 92 locais que usam pelo menos 100 abacates por dia.\nO armazenamento deve ser em uma sala escura a uma temperatura de 15-20°C, evitando o contato com a luz solar	yes	O rendimento é de 23%, o que é baixo, mas ao escolher uma matéria-prima relativamente barata, ela não é tão significativa no processo, mas isso pode ser aumentado com a adição de uma liofilização após a lavagem, para extrair toda a umidade da semente, o que seria ideal para que a extração fosse muito mais eficaz.\nEm termos de tempo de extração, isso diminuiria em 30%, o que é uma porcentagem significativa para o consumo de energia, já que o extrator é o equipamento com maior consumo de energia.\nO desempenho da planta pode ser melhorado com a implementação de uma planta para produtos secundários, como bioplásticos, a partir do amido dos resíduos de biomassa obtidos na produção do corante, fechando assim o ciclo e obtendo dois produtos diferentes de alto valor agregado com potenciais aplicações nas indústrias farmacêutica, nutracêutica, cosmética, têxtil, de papel e papelão, embalagens, tintas, etc.	\N	4095
15	36	1	5	no	Moringa husk is available as residue in certain months. The scale is for rural purposes.	{"borosilicate columns",pumps,columns,tanks}	{"polluted water","industrial waste water","ground water","crude water"}	{"chemical engineering","chemical engineering knowledge",biochemistry,chemistry,engineering,"environmental engineering"}	200	filters	500	filters	no	Not yet	no	N/A	\N	252
16	36	2	5	no	La cáscara de moringa está disponible como residuo en ciertos meses. La báscula es para fines rurales.	{"columnas de borosilicato",bombas,columnas,tanques}	{"agua contaminada","aguas residuales industriales","aguas subterráneas","agua cruda"}	{"ingeniería química","conocimientos de ingeniería química",bioquímica,química,ingeniería,"ingeniería ambiental"}	200	filters	500	filters	no	Aún no	no	N/A	\N	252
17	36	3	5	no	A casca de moringa está disponível como resíduo em determinados meses. A escala é para fins rurais.	{"colunas de borossilicato",bombas,colunas,tanques}	{"água poluída","águas residuais industriais","água subterrânea","água bruta"}	{"engenharia química","conhecimento de engenharia química",bioquímica,química,engenharia,"engenharia ambiental"}	200	filters	500	filters	no	Ainda não	no	N/A	\N	252
27	141	1	5	yes	Moulds for pressing paper pulp into food containers and addition of wet strength additives	{Shredder,boiler,"filtration system","paper making machinery"}	{NaOH,HCl,"household bleach","30% hydrogen peroxide"}	{"Paper making"}	100	100 kg	100	30 kg	yes	Equipment and factories for efficiency	yes	Lack of equipment and paper pulp Mills in LAC countries.	\N	4095
18	117	1	8	no	However, scaling up this process presents technical challenges, including environmental concerns related to the use of solvents and the high energy and time required for the lyophilization step. Possible solutions include using green solvents, optimizing the process parameters, and exploring alternative dying techniques.	{sonicator,lyophylizer,refrigerator,centrifuge}	{"pear peel","organic solvents","acid solution","base solution",chlorine,"distilled water"}	{"lab technician","experience in scale-up processes","knowledge of analytical techniques",FTIR,XRD,SEM,"Familiarity with green chemistry"}	16	1	16	1	no	The logistical scalability challenges includes solvent and chemical availability, energy and water consumption, and equipment and infrastructure. To address these challenges, possible alternatives include using sustainable and environmentally friendly extraction methods, implementing energy and water efficiency measures, and exploring modular or flexible production systems.	no	There are several scalability challenges that need to be addressed, such as the cost of organic solvents and chemicals used in the reaction and bleaching steps, as well as the energy-intensive liofilization step. To overcome these challenges, possible solutions include exploring alternative solvents, optimizing reaction conditions, using alternative bleaching agents, and exploring alternative drying methods.	\N	3711
19	117	2	8	no	Sin embargo, ampliar este proceso presenta desafíos técnicos, incluidos los problemas ambientales relacionados con el uso de disolventes y la alta energía y el tiempo requeridos para la etapa de liofilización. Las posibles soluciones incluyen el uso de disolventes verdes, la optimización de los parámetros del proceso y la exploración de técnicas de teñido alternativas.	{sonicador,liofilizador,frigorífico,centrífuga}	{"cáscara de pera","disolventes orgánicos","solución ácida","solución base",cloro,"agua destilada"}	{"técnico de laboratorio","experiencia en procesos de escalado","conocimiento de técnicas analíticas",FTIR,XRD,SEM,"Familiaridad con la química verde"}	16	1	16	1	no	Los desafíos de escalabilidad logística incluyen la disponibilidad de disolventes y productos químicos, el consumo de energía y agua, y el equipo y la infraestructura. Para abordar estos desafíos, las posibles alternativas incluyen el uso de métodos de extracción sostenibles y respetuosos con el medio ambiente, la implementación de medidas de eficiencia energética y del agua y la exploración de sistemas de producción modulares o flexibles.	no	Hay varios desafíos de escalabilidad que deben abordarse, como el costo de los disolventes orgánicos y los productos químicos utilizados en las etapas de reacción y blanqueo, así como la etapa de liofilización, que consume mucha energía. Para superar estos desafíos, las posibles soluciones incluyen explorar disolventes alternativos, optimizar las condiciones de reacción, usar agentes blanqueadores alternativos y explorar métodos de secado alternativos.	\N	3711
28	141	2	5	yes	Moldes para prensar pulpa de papel en envases de alimentos y añadir aditivos resistentes a la humedad	{Trituradora,caldera,"sistema de filtración","maquinaria de fabricación de papel"}	{NaOH,HCl,"lejía doméstica","30% de peróxido de hidrógeno"}	{"Fabricación de papel"}	100	100 kg	100	30 kg	yes	Equipos y fábricas para una mayor eficiencia	yes	Falta de equipos y fábricas de pasta de papel en los países de América Latina y el Caribe.	\N	4095
29	141	3	5	yes	Moldes para prensagem de polpa de papel em recipientes para alimentos e adição de aditivos de resistência à umidade	{Destruidor,caldeira,"sistema de filtração","máquinas de fabricação de papel"}	{NaOH,HCl,"lixívia doméstica","30% de peróxido de hidrogênio"}	{"Fabricação de papel"}	100	100 kg	100	30 kg	yes	Equipamentos e fábricas para eficiência	yes	Falta de equipamentos e fábricas de celulose nos países da LAC.	\N	4095
20	117	3	8	no	No entanto, a expansão desse processo apresenta desafios técnicos, incluindo preocupações ambientais relacionadas ao uso de solventes e à alta energia e tempo necessários para a etapa de liofilização. As soluções possíveis incluem o uso de solventes verdes, a otimização dos parâmetros do processo e a exploração de técnicas alternativas de tingimento.	{sonicador,liofilizador,geladeira,centrífuga}	{"casca de pêra","solventes orgânicos","solução ácida","solução básica",cloro,"água destilada"}	{"técnico de laboratório","experiência em processos de expansão","conhecimento de técnicas analíticas",FTIR,XRD,SEM,"Familiaridade com a química verde"}	16	1	16	1	no	Os desafios da escalabilidade logística incluem disponibilidade de solventes e produtos químicos, consumo de energia e água, equipamentos e infraestrutura. Para enfrentar esses desafios, as alternativas possíveis incluem o uso de métodos de extração sustentáveis e ecológicos, a implementação de medidas de eficiência energética e hídrica e a exploração de sistemas de produção modulares ou flexíveis.	no	Há vários desafios de escalabilidade que precisam ser enfrentados, como o custo de solventes orgânicos e produtos químicos usados nas etapas de reação e branqueamento, bem como a etapa de liofilização que consome muita energia. Para superar esses desafios, as soluções possíveis incluem explorar solventes alternativos, otimizar as condições de reação, usar agentes clareadores alternativos e explorar métodos alternativos de secagem.	\N	3711
21	72	1	5	yes	Raw material availabitliy --> contratcs with farm owners\nSolvents import --> proper storage\nPressure reactor --> proper safety methods	{"milling machine for reducing particle size","drying machine for avoiding humidity","actor for performing catalyst reoxidation","flash distillation for separating catalyst and solvent",mixer,"extractive distillation for deparating both products (formic and acetic acid)"}	{solvents,"heteropolyacid catalyst"}	{"proccess enginer","chemical engineer with experience in scale-up","safety engineer with experience in pressure systems"}	1000	ton/year	5000	ton/year	no	Biomass availability: for large-scale production, residual biomass transportation and storage might be problem\nProduct transportation: formic and acetic are used in many different industries, thus, a complex delivery system might be necessary\nmaterials storage: formic and acetic require a controlled storage due to purity requirements	yes	Solvent imports: most solvent in the process are not available in the ecuadorian market. Variability of prices are also a problem.\nMachine costs: most equipment shoould be imported from USA or China	\N	2145
22	72	2	5	yes	Disponibilidad de materias primas --> contratos con propietarios de fincas\nImportación de disolventes --> almacenamiento adecuado\nReactor a presión --> métodos de seguridad adecuados	{"fresadora para reducir el tamaño de partículas","secadora para evitar la humedad","actor para realizar la reoxidación del catalizador","destilación instantánea para separar el catalizador y el disolvente",batidora,"destilación extractiva para separar ambos productos (ácido fórmico y acético)"}	{disolventes,"catalizador de heteropoliácido"}	{"ingeniero de procesos","ingeniero químico con experiencia en escalamiento","ingeniero de seguridad con experiencia en sistemas de presión"}	1000	ton/year	5000	ton/year	no	Disponibilidad de biomasa: para la producción a gran escala, el transporte y el almacenamiento de biomasa residual pueden ser un problema\nTransporte de productos: el fórmico y el acético se utilizan en muchas industrias diferentes, por lo que podría ser necesario un sistema de suministro complejo\nalmacenamiento de materiales: fórmico y acético requieren un almacenamiento controlado debido a los requisitos de pureza	yes	Importaciones de solventes: la mayoría de los solventes del proceso no están disponibles en el mercado ecuatoriano. La variabilidad de los precios también es un problema.\nCostes de la máquina: la mayoría de los equipos deben importarse de EE. UU. o China	\N	2145
23	72	3	5	yes	Disponibilidade de matéria-prima -> contratos com proprietários de fazendas\nImportação de solventes --> armazenamento adequado\nReator de pressão --> métodos de segurança adequados	{"fresadora para reduzir o tamanho das partículas","máquina de secar para evitar a umidade","Fator para realizar a reoxidação do catalisador","destilação instantânea para separar catalisador e solvente",batedeira,"destilação extrativa para separar os dois produtos (ácido fórmico e acético)"}	{solventes,"catalisador heteropoliácido"}	{"engenheiro de processo","engenheiro químico com experiência em aumento de escala","engenheiro de segurança com experiência em sistemas de pressão"}	1000	ton/year	5000	ton/year	no	Disponibilidade de biomassa: para produção em grande escala, o transporte e armazenamento de biomassa residual podem ser um problema\nTransporte de produtos: fórmico e acético são usados em muitas indústrias diferentes, portanto, um sistema de entrega complexo pode ser necessário\narmazenamento de materiais: fórmico e acético requerem um armazenamento controlado devido aos requisitos de pureza	yes	Importação de solventes: a maioria dos solventes no processo não está disponível no mercado equatoriano. A variabilidade dos preços também é um problema.\nCustos da máquina: a maioria dos equipamentos deve ser importada dos EUA ou da China	\N	2145
24	78	1	5	no	raw material feed, products storage, solvent import, catalyst import	{"milling machine","pressure reactor","flash and extractive distillation"}	{"Raw biomass residues",solvents,"catalyst (HPA)"}	{"Chemical engineer","process engineer","safety process development"}	1000	tons	5000	tons	yes	solvents import, catalyst cost	yes	import costs, social unstability	\N	2113
25	78	2	5	no	alimentación de materias primas, almacenamiento de productos, importación de disolventes, importación de catalizadores	{fresadora,"reactor a presión","destilación ultrarrápida y extractiva"}	{"Residuos de biomasa bruta",disolventes,"catalizador (HPA)"}	{"Ingeniero químico","ingeniero de procesos","desarrollo de procesos de seguridad"}	1000	tons	5000	tons	yes	importación de disolventes, costo del catalizador	yes	costos de importación, inestabilidad social	\N	2113
26	78	3	5	no	alimentação de matérias-primas, armazenamento de produtos, importação de solventes, importação de catalisadores	{fresadora,"reator de pressão","destilação instantânea e extrativa"}	{"Resíduos de biomassa bruta",solventes,"catalisador (HPA)"}	{"Engenheiro químico","engenheiro de processo","desenvolvimento de processos de segurança"}	1000	tons	5000	tons	yes	importação de solventes, custo do catalisador	yes	custos de importação, instabilidade social	\N	2113
33	162	1	3	no	Collecting and quality control of eucalyptus leaves\n- Storage of great volumes of eucalyptus leaves\n- Size reduction of great volumes of eucalyptus leaves\n- Acquisition of larger equipment for scaling up extraction process (Larger equipment must maintain efficiency while handling increased volumes, which requires adaptation of existing technologies)\n- Monitoring and controlling the process parameters (temperature, pressure, and flow rates)	{Extractor,hydrodistillator,"filtration unit",ultrasonicator,"microwave oven","supercritcal extraction equipment"}	{"distilled water",ethanol,"green solvents","supercritical fluids"}	{"Technical (chemical/physical treatments)","practical skills (equip. handling&operation)","R&D skills (interdisciplinary)"}	200	kg/run, yielding 2-4 kg pure eucalyptus oil in 40 min	2.5	ton of fresh folliage (continuous processing system)	no	- Leaves collection, transportation and storage\n- Quality control of eucalyptus extracts\n- Storage and transportation of leaf eucalyptus extract	no	Cost Analysis: the cost-effectiveness of different extraction methods should be evaluated. High initial investments in equipment and ongoing operational costs must be justified by market demand and pricing for the final products.\n\nEconomic potential of essential oil production from New Zealand-grown Eucalyptus bosistoana:\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/	\N	4095
34	162	2	3	no	Recolección y control de calidad de hojas de eucalipto\n- Almacenamiento de grandes volúmenes de hojas de eucalipto\n- Reducción del tamaño de grandes volúmenes de hojas de eucalipto\n- Adquisición de equipos más grandes para ampliar el proceso de extracción (los equipos más grandes deben mantener la eficiencia mientras manejan mayores volúmenes, lo que requiere la adaptación de las tecnologías existentes)\n- Monitorización y control de los parámetros del proceso (temperatura, presión y caudales)	{Extractor,hidrodestilador,"unidad de filtración",ultrasonicador,"horno microondas","equipos de extracción supercrítica"}	{"agua destilada",etanol,"solventes verdes","fluidos supercríticos"}	{"Técnico (tratamientos químicos/físicos)","habilidades prácticas (manejo y operación del equipo)","Habilidades de I+D (interdisciplinarias)"}	200	kg/run, yielding 2-4 kg pure eucalyptus oil in 40 min	2.5	ton of fresh folliage (continuous processing system)	no	- Recolección, transporte y almacenamiento de hojas\n- Control de calidad de los extractos de eucalipto\n- Almacenamiento y transporte del extracto foliar de eucalipto	no	Análisis de costos: se debe evaluar la rentabilidad de los diferentes métodos de extracción. Las altas inversiones iniciales en equipos y los costos operativos continuos deben justificarse por la demanda del mercado y los precios de los productos finales.\n\nPotencial económico de la producción de aceites esenciales a partir de Eucalyptus bosistoana cultivado en Nueva Zelanda:\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/	\N	4095
35	162	3	3	no	Coleta e controle de qualidade de folhas de eucalipto\n- Armazenamento de grandes volumes de folhas de eucalipto\n- Redução do tamanho de grandes volumes de folhas de eucalipto\n- Aquisição de equipamentos maiores para ampliar o processo de extração (equipamentos maiores devem manter a eficiência ao lidar com volumes maiores, o que requer adaptação das tecnologias existentes)\n- Monitoramento e controle dos parâmetros do processo (temperatura, pressão e vazões)	{Extrator,hidrodestilador,"unidade de filtração",ultrassonicator,"forno de microondas","equipamento de extração supercrítica"}	{"água destilada",etanol,"solventes verdes","fluidos supercríticos"}	{"Técnico (tratamentos químicos/físicos)","habilidades práticas (manuseio e operação de equipamentos)","Habilidades de P&D (interdisciplinares)"}	200	kg/run, yielding 2-4 kg pure eucalyptus oil in 40 min	2.5	ton of fresh folliage (continuous processing system)	no	- Coleta, transporte e armazenamento de folhas\n- Controle de qualidade de extratos de eucalipto\n- Armazenamento e transporte do extrato foliar de eucalipto	no	Análise de custos: a relação custo-eficácia de diferentes métodos de extração deve ser avaliada. Os altos investimentos iniciais em equipamentos e os custos operacionais contínuos devem ser justificados pela demanda do mercado e pelos preços dos produtos finais.\n\nPotencial econômico da produção de óleo essencial de Eucalyptus bosistoana cultivado na Nova Zelândia:\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/	\N	4095
36	161	1	5	no	. Need of larger and more sophisticated equipment for a large process optimization\n. Funds for buying the equipment, for buildig the infrastructure\n. Global market demand for a sustainable material such as MFC from agri-industrial wastes	{Extractor,autoclave,"filtration unit",ultrasonicator,homogenizer,freszee-dryer,"characterization equipment"}	{"distilled water",ethanol,"oxalic acid","NaOH reagent","bleaching solution"}	{"Technical (chemical/physical treatments)","practical skills (equip. handling&operation)","R&D skills (interdisciplinary)"}	5.8	Kg/d	2000	ton/yr	no	- Feedstocks collection and transportation mey be costly due to constrains in geographical locations of the raw material\n- It may require a lot of labour\n- The transportation and storage of MFC may be expensive	no	- Expensive large equipment\n- Finding funds for the development of basic infrastructure\n- Finding skilled technicians in local communities	\N	2079
37	161	2	5	no	. Necesidad de equipos más grandes y sofisticados para una gran optimización de procesos\n. Fondos para comprar el equipo, para construir la infraestructura\n. Demanda del mercado mundial de un material sostenible, como el MFC, a partir de residuos agroindustriales	{Extractor,autoclave,"unidad de filtración",ultrasonicador,homogeneizador,liofilizador,"equipo de caracterización"}	{"agua destilada",etanol,"ácido oxálico","Reactivo de NaOH","solución blanqueadora"}	{"Técnico (tratamientos químicos/físicos)","habilidades prácticas (manejo y operación del equipo)","Habilidades de I+D (interdisciplinarias)"}	5.8	Kg/d	2000	ton/yr	no	- La recolección y el transporte de materias primas pueden ser costosos debido a las restricciones en las ubicaciones geográficas de la materia prima\n- Puede requerir mucha mano de obra\n- El transporte y el almacenamiento del MFC pueden resultar costosos	no	- Equipo grande y caro\n- Encontrar fondos para el desarrollo de la infraestructura básica\n- Encontrar técnicos cualificados en las comunidades locales	\N	2079
38	161	3	5	no	. Necessidade de equipamentos maiores e mais sofisticados para uma grande otimização de processos\n. Fundos para comprar o equipamento, para construir a infraestrutura\n. Demanda do mercado global por um material sustentável, como o MFC, a partir de resíduos agroindustriais	{Extrator,autoclave,"unidade de filtração",ultrassonicator,homogeneizador,liofilizador,"equipamento de caracterização"}	{"água destilada",etanol,"ácido oxálico","Reagente NaOH","solução de branqueamento"}	{"Técnico (tratamentos químicos/físicos)","habilidades práticas (manuseio e operação de equipamentos)","Habilidades de P&D (interdisciplinares)"}	5.8	Kg/d	2000	ton/yr	no	- A coleta e o transporte de matérias-primas podem ser caros devido a restrições nas localizações geográficas da matéria-prima\n- Pode exigir muito trabalho\n- O transporte e armazenamento do MFC podem ser caros	no	- Equipamentos grandes e caros\n- Encontrar fundos para o desenvolvimento de infraestrutura básica\n- Encontrar técnicos qualificados nas comunidades locais	\N	2079
39	160	1	5	yes	Collection and Supply Chain: Managing a consistent supply of banana peels from urban areas presents logistical challenges, as the raw material is scattered across multiple sources and may be mixed with other waste. The research mentions that "approximately 10 tons of garbage generated in Aksum Town daily" with banana peels being a significant portion, but collection remains problematic with "30% of garbage rots uncollected."\nProcessing Infrastructure: The drying process relies on sun/air-drying, which is weather-dependent and requires significant space for large-scale operations. The process of grinding and maintaining consistent particle size for proper feed mixture would require industrial-scale equipment and standardization.\nQuality Control: Maintaining consistent quality across batches would be challenging due to variations in peel ripeness (lignin content varies from 7% to 15%), potential contamination during collection and processing, and the need for systematic quality testing protocols which aren't detailed in the research.\nStorage and Preservation: Storage stability or shelf-life of the processed banana peel powder, which would be crucial for industrial-scale operations and year-round availability.	{"Waste sorting equipment","industrial washing system","conveyor belts","storage bins","Industrial-scale dryers (thermal/solar hybrid recommended given energy costs)","industrial grinders/mills","sieving/screening equipment","powder handling system","Industrial mixer/blender","feed formulation dosing system","batch weighing equipment","packaging machinery","Material handling equipment (forklifts)","storage silos/containers","dust collection system","conveying systems"}	{"banana peels (raw material)","wheat bran","wheat middling",limestone,fishmeal,molasses,salt,lysine,methionine,"meat and bone meal","layer premix","soya bean","choline chloride","packaging materials (bags/containers)","cleaning supplies","quality control testing materials","personal protective equipment (PPE)","maintenance supplies for equipment","storage containers/bins","labeling materials","dust control supplies","moisture control agents"}	{"Understanding of pressure systems","heat transfer principles","fluid dynamics knowledge","mass transfer operations","process control expertise","equipment operation proficiency","laboratory analytical methods","calibration techniques","high-pressure system safety","CO2 handling and monitoring","emergency response procedures","GMP understanding","HACCP principles","safety regulations compliance","environmental regulations knowledge","documentation management","batch processing","process optimization","equipment troubleshooting","preventive maintenance","quality assurance","production scheduling","record keeping","data analysis","technical writing","team coordination","clear communication","critical thinking","root cause analysis","decision making","risk management","chemical engineering degree or equivalent","process technology certification","safety certifications","GMP training","HACCP certification","equipment-specific training"}	390	\N	1000	\N	yes	Supply Chain Management:\n\nCollection coordination from scattered urban sources\nInconsistent supply of banana peels (seasonal variations)\nHigh perishability of raw material requiring quick processing\nNeed for regular and reliable collection network\nStorage limitations due to moisture content and degradation\n\nQuality Control Logistics:\n\nMaintaining consistent quality across multiple collection points\nNeed for rapid processing to prevent spoilage\nQuality testing bottlenecks during peak supply periods\nTraceability requirements across the supply chain\nStandardization of peel quality/ripeness\n\nProcessing and Storage:\n\nWeather dependency for sun-drying process\nSpace requirements for drying operations\nStorage capacity for both raw and processed materials\nInventory management of multiple feed ingredients\nProduct shelf-life considerations\n\nDistribution:\n\nTransportation of final product to poultry farms\nManaging multiple small-scale customers\nSeasonal demand variations\nStorage conditions during transport\nLast-mile delivery challenges	no	Investment and Operating Costs:\n\nInitial equipment capital requirements (drying, grinding, mixing units)\nLabor costs across collection, processing, and distribution\nQuality control system implementation costs\nStorage facility investments\nTransportation fleet/logistics costs\n\nMarket Dynamics:\n\nPrice competition with traditional corn-based feeds (research shows cost savings of 5.84% at 13% replacement)\nMarket acceptance and demand fluctuations\nPrice volatility of complementary ingredients\nSeasonal supply/demand variations affecting pricing\nScale-dependent pricing strategies\n\nFinancial Sustainability:\n\nWorking capital requirements for operations\nCash flow management (especially with multiple small customers)\nReturn on investment timeline\nCost recovery period for equipment\nRisk management costs (insurance, quality control, etc.)\n\nEfficiency Trade-offs:\n\nLabor vs automation decisions at different scales\nEnergy costs for processing\nStorage costs vs just-in-time processing\nTransportation optimization costs\nQuality control costs vs price premium potential	\N	910
40	160	2	5	yes	Recolección y cadena de suministro: La gestión de un suministro constante de cáscaras de plátano procedentes de zonas urbanas presenta desafíos logísticos, ya que la materia prima se encuentra dispersa en múltiples fuentes y puede mezclarse con otros residuos. La investigación menciona que «en la ciudad de Aksum se generan aproximadamente 10 toneladas de basura por día», y que una parte importante de ellas son las cáscaras de plátano, pero la recolección sigue siendo problemática, ya que «el 30% de la basura se pudre sin recogerla».\nInfraestructura de procesamiento: el proceso de secado se basa en el secado al sol y al aire, que depende del clima y requiere un espacio considerable para las operaciones a gran escala. El proceso de moler y mantener un tamaño de partícula uniforme para obtener una mezcla de pienso adecuada requeriría un equipo y una estandarización a escala industrial.\nControl de calidad: mantener una calidad uniforme en todos los lotes sería difícil debido a las variaciones en la madurez de la cáscara (el contenido de lignina varía entre el 7 y el 15%), a la posible contaminación durante la recolección y el procesamiento y a la necesidad de protocolos sistemáticos de pruebas de calidad que no se detallan en la investigación.\nAlmacenamiento y conservación: la estabilidad durante el almacenamiento o la vida útil de la cáscara de plátano en polvo procesada, lo que sería crucial para las operaciones a escala industrial y para su disponibilidad durante todo el año.	{"Equipos de clasificación de residuos","sistema de lavado industrial","cintas transportadoras","contenedores de almacenamiento","Secadores a escala industrial (se recomienda un híbrido térmico/solar dados los costos de energía)","trituradoras/molinos industriales","equipo de tamizado/cribado","sistema de manejo de polvo","Mezcladora/batidora industrial","sistema de dosificación de formulación de piensos","equipo de pesaje por lotes","maquinaria de envasado","Equipos de manipulación de materiales (montacargas)","silos/contenedores de almacenamiento","sistema de recolección de polvo","sistemas de transporte"}	{"cáscaras de plátano (materia prima)","salvado de trigo","trigo medio",caliza,"comida de pescado",melaza,sal,lisina,metionina,"harina de carne y huesos","premezcla de capas","haba de soja","cloruro de colina","materiales de embalaje (bolsas/contenedores)","artículos de limpieza","materiales de prueba de control de calidad","equipo de protección personal (EPP)","suministros de mantenimiento para equipos","contenedores/contenedores de almacenamiento","materiales de etiquetado","suministros de control de polvo","agentes de control de humedad"}	{"Comprensión de los sistemas de presión","principios de transferencia de calor","conocimiento de dinámica de fluidos","operaciones de transferencia masiva","experiencia en control de procesos","competencia en la operación del equipo","métodos analíticos de laboratorio","técnicas de calibración","seguridad del sistema de alta presión","Manejo y monitoreo del CO2","procedimientos de respuesta de emergencia","Comprensión de GMP","Principios HACCP","cumplimiento de las normas de seguridad","conocimiento de la normativa ambiental","gestión de documentación","procesamiento por lotes","optimización de procesos","solución de problemas del equipo","mantenimiento preventivo","garantía de calidad","programación de producción","mantenimiento de registros","análisis de datos","redacción técnica","coordinación de equipos","comunicación clara","pensamiento crítico","análisis de causa raíz","toma de decisiones","gestión de riesgos","título de ingeniería química o equivalente","certificación de tecnología de procesos","certificaciones de seguridad","Entrenamiento GMP","Certificación HACCP","formación específica sobre el equipo"}	390	\N	1000	\N	yes	Gestión de la cadena de suministro:\n\nCoordinación de la recolección de fuentes urbanas dispersas\nSuministro inconsistente de cáscaras de plátano (variaciones estacionales)\nAlta perecibilidad de la materia prima que requiere un procesamiento rápido\nNecesidad de una red de recolección regular y confiable\nLimitaciones de almacenamiento debido al contenido de humedad y la degradación\n\nLogística de control de calidad:\n\nMantener una calidad constante en varios puntos de recolección\nNecesidad de un procesamiento rápido para evitar el deterioro\nLos controles de calidad se obstruyen durante los períodos de mayor suministro\nRequisitos de trazabilidad en toda la cadena de suministro\nEstandarización de la calidad/madurez de la cáscara\n\nProcesamiento y almacenamiento:\n\nDependencia del clima para el proceso de secado al sol\nRequisitos de espacio para las operaciones de secado\nCapacidad de almacenamiento de materias primas y procesadas\nGestión del inventario de múltiples ingredientes para piensos\nConsideraciones sobre la vida útil de los productos\n\nDistribución:\n\nTransporte del producto final a las granjas avícolas\nGestión de múltiples clientes a pequeña escala\nVariaciones estacionales de la demanda\nCondiciones de almacenamiento durante el transporte\nDesafíos de entrega en la última milla	no	Costos de inversión y operación:\n\nRequisitos iniciales de capital para el equipo (unidades de secado, molienda y mezcla)\nCostos laborales en la recolección, el procesamiento y la distribución\nCostos de implementación del sistema de control de calidad\nInversiones en instalaciones de almacenamiento\nCostos logísticos y de flota de transporte\n\nDinámica del mercado:\n\nCompetencia de precios con los piensos tradicionales a base de maíz (las investigaciones muestran un ahorro de costes del 5,84% con una sustitución del 13%)\nAceptación del mercado y fluctuaciones de la demanda\nVolatilidad de los precios de los ingredientes complementarios\nLas variaciones estacionales de la oferta y la demanda afectan a los precios\nEstrategias de precios que dependen de la escala\n\nSostenibilidad financiera:\n\nRequisitos de capital circulante para las operaciones\nGestión del flujo de caja (especialmente con varios clientes pequeños)\nCronograma de retorno de la inversión\nPeríodo de recuperación de costos del equipo\nCostos de gestión de riesgos (seguros, control de calidad, etc.)\n\nCompensaciones de eficiencia:\n\nDecisiones laborales frente a decisiones de automatización a diferentes escalas\nCostos de energía para el procesamiento\nLos costos de almacenamiento frente al procesamiento justo a tiempo\nCostos de optimización del transporte\nLos costos del control de calidad frente al potencial de aumento de precio	\N	910
41	160	3	5	yes	Coleta e cadeia de suprimentos: gerenciar um suprimento consistente de cascas de banana de áreas urbanas apresenta desafios logísticos, pois a matéria-prima está espalhada por várias fontes e pode ser misturada com outros resíduos. A pesquisa menciona que “aproximadamente 10 toneladas de lixo são geradas diariamente na cidade de Aksum”, com cascas de banana sendo uma porção significativa, mas a coleta continua problemática com "30% do lixo apodrece não coletado”.\nInfraestrutura de processamento: O processo de secagem depende da secagem ao sol/ar, que depende do clima e requer espaço significativo para operações em grande escala. O processo de trituração e manutenção de um tamanho de partícula consistente para uma mistura de alimentação adequada exigiria equipamentos e padronização em escala industrial.\nControle de qualidade: Manter uma qualidade consistente em todos os lotes seria um desafio devido às variações na maturação da casca (o conteúdo de lignina varia de 7% a 15%), à contaminação potencial durante a coleta e o processamento e à necessidade de protocolos sistemáticos de teste de qualidade que não estão detalhados na pesquisa.\nArmazenamento e preservação: Estabilidade de armazenamento ou prazo de validade do pó de casca de banana processada, o que seria crucial para operações em escala industrial e disponibilidade durante todo o ano.	{"Equipamento de triagem de resíduos","sistema de lavagem industrial","correias transportadoras","caixas de armazenamento","Secadores em escala industrial (híbridos térmicos/solares recomendados considerando os custos de energia)","trituradores/moinhos industriais","equipamento de peneiramento/peneiramento","sistema de manuseio de pó","Misturador/liquidificador industrial","sistema de dosagem de formulação de ração","equipamento de pesagem por lotes","máquinas de embalagem","Equipamento de manuseio de materiais (empilhadeiras)","silos/contêineres de armazenamento","sistema de coleta de poeira","sistemas de transporte"}	{"cascas de banana (matéria-prima)","farelo de trigo","trigo médio",calcário,"farinha de peixe",melaço,sal,lisina,metionina,"farinha de carne e ossos","pré-mistura de camadas","grão de soja","cloreto de colina","materiais de embalagem (sacos/recipientes)","material de limpeza","materiais de teste de controle de qualidade","equipamento de proteção individual (EPI)","suprimentos de manutenção para equipamentos","contêineres/caixas de armazenamento","materiais de rotulagem","suprimentos de controle de poeira","agentes de controle de umidade"}	{"Compreensão dos sistemas de pressão","princípios de transferência de calor","conhecimento de dinâmica de fluidos","operações de transferência em massa","experiência em controle de processos","proficiência em operação de equipamentos","métodos analíticos laboratoriais","técnicas de calibração","segurança do sistema de alta pressão","Manipulação e monitoramento de CO2","procedimentos de resposta a emergências","Compreensão do GMP","Princípios do HACCP","conformidade com os regulamentos de segurança","conhecimento de regulamentações ambientais","gerenciamento de documentação","processamento em lote","otimização do processo","solução de problemas de equipamentos","manutenção preventiva","garantia de qualidade","programação de produção","manutenção de registros","análise de dados","redação técnica","coordenação da equipe","comunicação clara","pensamento crítico","análise de causa raiz","tomada de decisão","gestão de riscos","diploma de engenharia química ou equivalente","certificação de tecnologia de processo","certificações de segurança","Treinamento GMP","Certificação HACCP","treinamento específico do equipamento"}	390	\N	1000	\N	yes	Gerenciamento da cadeia de suprimentos:\n\nCoordenação de coleta de fontes urbanas dispersas\nFornecimento inconsistente de cascas de banana (variações sazonais)\nAlta perecibilidade da matéria-prima que requer processamento rápido\nNecessidade de uma rede de coleta regular e confiável\nLimitações de armazenamento devido ao teor de umidade e degradação\n\nLogística de controle de qualidade:\n\nManter a qualidade consistente em vários pontos de coleta\nNecessidade de processamento rápido para evitar a deterioração\nGargalos nos testes de qualidade durante períodos de pico de fornecimento\nRequisitos de rastreabilidade em toda a cadeia de suprimentos\nPadronização da qualidade/maturação da casca\n\nProcessamento e armazenamento:\n\nDependência do clima para o processo de secagem ao sol\nRequisitos de espaço para operações de secagem\nCapacidade de armazenamento de matérias-primas e materiais processados\nGerenciamento de inventário de vários ingredientes para ração\nConsiderações sobre a vida útil do produto\n\nDistribuição:\n\nTransporte do produto final para granjas avícolas\nGerenciando vários clientes de pequena escala\nVariações sazonais da demanda\nCondições de armazenamento durante o transporte\nDesafios de entrega de última milha	no	Custos operacionais e de investimento:\n\nRequisitos iniciais de capital de equipamento (unidades de secagem, moagem, mistura)\nCustos de mão de obra em coleta, processamento e distribuição\nCustos de implementação do sistema de controle de qualidade\nInvestimentos em instalações de armazenamento\nFrota de transporte/custos logísticos\n\nDinâmica do mercado:\n\nCompetição de preços com rações tradicionais à base de milho (pesquisas mostram economia de custos de 5,84% com 13% de reposição)\nAceitação do mercado e flutuações de demanda\nVolatilidade dos preços de ingredientes complementares\nVariações sazonais de oferta/demanda que afetam os preços\nEstratégias de preços dependentes da escala\n\nSustentabilidade financeira:\n\nRequisitos de capital de giro para operações\nGerenciamento de fluxo de caixa (especialmente com vários pequenos clientes)\nCronograma de retorno do investimento\nPeríodo de recuperação de custos do equipamento\nCustos de gerenciamento de risco (seguro, controle de qualidade, etc.)\n\nCompensações de eficiência:\n\nDecisões trabalhistas versus automação em diferentes escalas\nCustos de energia para processamento\nCustos de armazenamento versus processamento just-in-time\nCustos de otimização de transporte\nCustos de controle de qualidade versus potencial de prêmio de preço	\N	910
42	159	1	5	yes	Scaling up supercritical CO2 extraction of miracle fruit seed oil faces several technical challenges. Primary concerns include pressure vessel limitations and non-linear cost increases at larger scales, alongside heat transfer issues that affect extraction efficiency. Flow dynamics become more complex in larger vessels, leading to potential channeling and uneven extraction. Process control challenges emerge in maintaining uniform conditions, managing pressure drops, and ensuring consistent separation efficiency. Operational complexities increase with material handling, longer cycle times, and maintenance requirements. The economic impact is significant, with high capital costs for pressure-rated equipment and increased operating expenses for CO2 recycling and energy consumption. These challenges often necessitate choosing between multiple smaller vessels versus single large vessels, implementing advanced control systems, and optimizing energy recovery methods.	{"High-pressure extraction vessel (200-350 bar rated)","CO2 storage tank","CO2 pump (high-pressure capable)","heat exchanger","flow meters","separator vessels","pressure reduction valves","temperature control systems","oil collection vessels","CO2 recycling system","filter systems","temperature sensors","pressure gauges","flow controllers","data logging system","stainless steel mesh filters","safety relief valves","emergency shutdown system","CO2 monitoring equipment"}	{"Food-grade CO2 (99.9% purity)","dried miracle fruit seeds","stainless steel mesh filters","filter papers (0.22-0.45 μm)","glass fiber filters","amber glass collection vessels","Teflon seals and gaskets","food-grade cleaning solvents","sanitizing agents","lint-free wipes","safety goggles","heat-resistant gloves","chemical-resistant gloves","lab coats","steel-toed safety shoes","moisture meter","pH meters","temperature probes","sample vials","calibration standards",logbooks,"airtight storage containers","spare O-rings","food-grade lubricants","maintenance tools","documentation materials"}	{"Understanding of pressure systems","heat transfer principles","fluid dynamics knowledge","mass transfer operations","process control expertise","equipment operation proficiency","laboratory analytical methods","calibration techniques","high-pressure system safety","CO2 handling and monitoring","emergency response procedures","GMP understanding","HACCP principles","safety regulations compliance","environmental regulations knowledge","documentation management","batch processing","process optimization","equipment troubleshooting","preventive maintenance","quality assurance","production scheduling","record keeping","data analysis","technical writing","team coordination","clear communication","critical thinking","root cause analysis","decision making","risk management","chemical engineering degree or equivalent","process technology certification","safety certifications","GMP training","HACCP certification","equipment-specific training"}	50	mL	32	oz	yes	Scaling up Miracle Fruit Seed Oil (MFSO) production faces significant logistical hurdles, primarily centered around raw material sourcing due to limited geographical availability and seasonal harvesting constraints. The long cultivation period (3-4 years) for new plants and limited commercial plantations create supply chain bottlenecks. Fresh fruit processing requires precise timing and proper storage conditions to prevent quality degradation. Production planning must navigate equipment availability, maintenance schedules, and resource allocation, while maintaining strict temperature control throughout the process. Quality control demands extensive laboratory testing and certification procedures. Distribution challenges include specialized packaging, temperature-controlled transportation, and compliance with varying international regulations. These challenges are compounded by the need to coordinate multiple stakeholders, manage inventory effectively, and optimize costs while maintaining product quality from seed to final distribution.	yes	Scaling MFSO production requires substantial capital investment in specialized equipment and facilities, with high ongoing operational costs for CO2, energy, and maintenance. The limited market size and premium pricing affect revenue potential, while regulatory compliance and certification requirements add significant expenses. Raw material costs are volatile due to limited supply and seasonal availability. The long payback period and market uncertainties create financial risks, compounded by the need for working capital and risk management measures. Success requires careful balance of production capacity, market demand, and operational efficiency while maintaining quality standards.	\N	487
43	159	2	5	yes	La ampliación de la extracción de CO2 supercrítico del aceite de semillas de frutas milagrosas se enfrenta a varios desafíos técnicos. Las principales preocupaciones incluyen las limitaciones de los recipientes a presión y los aumentos no lineales de los costos a escalas más grandes, además de los problemas de transferencia de calor que afectan a la eficiencia de la extracción. La dinámica del flujo se vuelve más compleja en los recipientes más grandes, lo que conduce a una posible canalización y a una extracción desigual. Los desafíos del control de procesos surgen a la hora de mantener condiciones uniformes, gestionar las caídas de presión y garantizar una eficiencia de separación constante. Las complejidades operativas aumentan con la manipulación de materiales, los tiempos de ciclo más largos y los requisitos de mantenimiento. El impacto económico es significativo, con altos costos de capital para los equipos con capacidad nominal y mayores gastos operativos para el reciclaje de CO2 y el consumo de energía. Estos desafíos a menudo requieren elegir entre varios buques más pequeños o uno solo de gran tamaño, implementar sistemas de control avanzados y optimizar los métodos de recuperación de energía.	{"Recipiente de extracción de alta presión (200-350 bar nominales)","Tanque de almacenamiento de CO2","Bomba de CO2 (apta para alta presión)","intercambiador de calor","medidores de flujo","recipientes separadores","válvulas reductoras de presión","sistemas de control de temperatura","recipientes de recogida de petróleo","Sistema de reciclaje de CO2","sistemas de filtrado","sensores de temperatura",manómetros,"controladores de flujo","sistema de registro de datos","filtros de malla de acero inoxidable","válvulas de alivio de seguridad","sistema de apagado de emergencia","Equipos de monitoreo de CO2"}	{"CO2 de calidad alimentaria (99,9% de pureza)","semillas secas de frutas milagrosas","filtros de malla de acero inoxidable","papeles de filtro (0,22-0,45 μm)","filtros de fibra de vidrio","recipientes de recogida de vidrio ámbar","Sellos y juntas de teflón","disolventes de limpieza aptos para uso alimentario","agentes desinfectantes","toallitas sin pelusa","gafas de seguridad","guantes resistentes al calor","guantes resistentes a productos químicos","batas de laboratorio","zapatos de seguridad con punta de acero","medidor de humedad","medidores de pH","sondas de temperatura","frascos de muestra","estándares de calibración","libros de registro","contenedores de almacenamiento herméticos","juntas tóricas de repuesto","lubricantes aptos para uso alimentario","herramientas de mantenimiento","materiales de documentación"}	{"Comprensión de los sistemas de presión","principios de transferencia de calor","conocimiento de dinámica de fluidos","operaciones de transferencia masiva","experiencia en control de procesos","competencia en la operación del equipo","métodos analíticos de laboratorio","técnicas de calibración","seguridad del sistema de alta presión","Manejo y monitoreo del CO2","procedimientos de respuesta de emergencia","Comprensión de GMP","Principios HACCP","cumplimiento de las normas de seguridad","conocimiento de la normativa ambiental","gestión de documentación","procesamiento por lotes","optimización de procesos","solución de problemas del equipo","mantenimiento preventivo","garantía de calidad","programación de producción","mantenimiento de registros","análisis de datos","redacción técnica","coordinación de equipos","comunicación clara","pensamiento crítico","análisis de causa raíz","toma de decisiones","gestión de riesgos","título de ingeniería química o equivalente","certificación de tecnología de procesos","certificaciones de seguridad","Entrenamiento GMP","Certificación HACCP","formación específica sobre el equipo"}	50	mL	32	oz	yes	El aumento de la producción de Miracle Fruit Seed Oil (MFSO) se enfrenta a importantes obstáculos logísticos, que se centran principalmente en el abastecimiento de materias primas debido a la limitada disponibilidad geográfica y a las restricciones de cosecha estacionales. El largo período de cultivo (de 3 a 4 años) para las nuevas plantas y las limitadas plantaciones comerciales crean cuellos de botella en la cadena de suministro. El procesamiento de fruta fresca requiere tiempos precisos y condiciones de almacenamiento adecuadas para evitar la degradación de la calidad. La planificación de la producción debe tener en cuenta la disponibilidad de los equipos, los programas de mantenimiento y la asignación de recursos, al tiempo que se mantiene un estricto control de la temperatura durante todo el proceso. El control de calidad exige exhaustivos procedimientos de certificación y pruebas de laboratorio. Los desafíos de la distribución incluyen el embalaje especializado, el transporte con temperatura controlada y el cumplimiento de las diversas normativas internacionales. Estos desafíos se ven agravados por la necesidad de coordinar a las múltiples partes interesadas, administrar el inventario de manera efectiva y optimizar los costos, al tiempo que se mantiene la calidad del producto desde la semilla hasta la distribución final.	yes	Ampliar la producción de MFSO requiere una inversión de capital sustancial en equipos e instalaciones especializados, con altos costos operativos continuos de CO2, energía y mantenimiento. El tamaño limitado del mercado y los precios elevados afectan al potencial de ingresos, mientras que los requisitos de certificación y cumplimiento de las normativas suponen un gasto importante. Los costos de las materias primas son volátiles debido al suministro limitado y a la disponibilidad estacional. El largo período de amortización y las incertidumbres del mercado crean riesgos financieros, agravados por la necesidad de capital circulante y medidas de gestión de riesgos. El éxito requiere un equilibrio cuidadoso entre la capacidad de producción, la demanda del mercado y la eficiencia operativa, al tiempo que se mantienen los estándares de calidad.	\N	487
44	159	3	5	yes	Aumentar a extração supercrítica de CO2 do óleo de semente de frutas milagrosas enfrenta vários desafios técnicos. As principais preocupações incluem limitações de vasos de pressão e aumentos de custos não lineares em escalas maiores, além de problemas de transferência de calor que afetam a eficiência da extração. A dinâmica do fluxo se torna mais complexa em vasos maiores, levando a uma potencial canalização e extração irregular. Os desafios do controle de processo surgem na manutenção de condições uniformes, no gerenciamento de quedas de pressão e na garantia de uma eficiência de separação consistente. As complexidades operacionais aumentam com o manuseio de materiais, tempos de ciclo mais longos e requisitos de manutenção. O impacto econômico é significativo, com altos custos de capital para equipamentos com classificação de pressão e maiores despesas operacionais para reciclagem de CO2 e consumo de energia. Esses desafios geralmente exigem a escolha entre várias embarcações menores versus uma única embarcação grande, a implementação de sistemas de controle avançados e a otimização dos métodos de recuperação de energia.	{"Vaso de extração de alta pressão (nominal de 200-350 bar)","Tanque de armazenamento de CO2","Bomba de CO2 (compatível com alta pressão)","trocador de calor","medidores de vazão","vasos separadores","válvulas de redução de pressão","sistemas de controle de temperatura","vasos de coleta de óleo","Sistema de reciclagem de CO2","sistemas de filtro","sensores de temperatura","medidores de pressão","controladores de fluxo","sistema de registro de dados","filtros de malha de aço inoxidável","válvulas de alívio de segurança","sistema de desligamento de emergência","Equipamento de monitoramento de CO2"}	{"CO2 de qualidade alimentar (pureza de 99,9%)","sementes secas de frutas milagrosas","filtros de malha de aço inoxidável","papéis de filtro (0,22-0,45 μm)","filtros de fibra de vidro","vasos de coleta de vidro âmbar","Vedações e juntas de teflon","solventes de limpeza de qualidade alimentar","agentes higienizantes","toalhetes sem fiapos","óculos de segurança","luvas resistentes ao calor","luvas resistentes a produtos químicos","jalecos de laboratório","sapatos de segurança com biqueira de aço","medidor de umidade","Medidores de pH","sondas de temperatura","frascos de amostra","padrões de calibração","diários de bordo","recipientes de armazenamento herméticos","anéis de vedação de reposição","lubrificantes de qualidade alimentar","ferramentas de manutenção","materiais de documentação"}	{"Compreensão dos sistemas de pressão","princípios de transferência de calor","conhecimento de dinâmica de fluidos","operações de transferência em massa","experiência em controle de processos","proficiência em operação de equipamentos","métodos analíticos laboratoriais","técnicas de calibração","segurança do sistema de alta pressão","Manipulação e monitoramento de CO2","procedimentos de resposta a emergências","Compreensão do GMP","Princípios do HACCP","conformidade com os regulamentos de segurança","conhecimento de regulamentações ambientais","gerenciamento de documentação","processamento em lote","otimização do processo","solução de problemas de equipamentos","manutenção preventiva","garantia de qualidade","programação de produção","manutenção de registros","análise de dados","redação técnica","coordenação da equipe","comunicação clara","pensamento crítico","análise de causa raiz","tomada de decisão","gestão de riscos","diploma de engenharia química ou equivalente","certificação de tecnologia de processo","certificações de segurança","Treinamento GMP","Certificação HACCP","treinamento específico do equipamento"}	50	mL	32	oz	yes	A ampliação da produção de óleo de semente de fruta milagrosa (MFSO) enfrenta obstáculos logísticos significativos, principalmente centrados no fornecimento de matéria-prima devido à disponibilidade geográfica limitada e às restrições sazonais de colheita. O longo período de cultivo (3-4 anos) para novas plantas e plantações comerciais limitadas criam gargalos na cadeia de suprimentos. O processamento de frutas frescas requer tempo preciso e condições de armazenamento adequadas para evitar a degradação da qualidade. O planejamento da produção deve acompanhar a disponibilidade do equipamento, os cronogramas de manutenção e a alocação de recursos, mantendo um controle rigoroso da temperatura durante todo o processo. O controle de qualidade exige extensos testes laboratoriais e procedimentos de certificação. Os desafios de distribuição incluem embalagens especializadas, transporte com temperatura controlada e conformidade com diversas regulamentações internacionais. Esses desafios são agravados pela necessidade de coordenar várias partes interessadas, gerenciar o estoque de forma eficaz e otimizar os custos, mantendo a qualidade do produto desde a semente até a distribuição final.	yes	A escalabilidade da produção de MFSO exige um investimento substancial de capital em equipamentos e instalações especializados, com altos custos operacionais contínuos de CO2, energia e manutenção. O tamanho limitado do mercado e os preços premium afetam o potencial de receita, enquanto a conformidade regulatória e os requisitos de certificação adicionam despesas significativas. Os custos da matéria-prima são voláteis devido à oferta limitada e à disponibilidade sazonal. O longo período de retorno e as incertezas do mercado criam riscos financeiros, agravados pela necessidade de capital de giro e medidas de gerenciamento de risco. O sucesso exige um equilíbrio cuidadoso entre a capacidade de produção, a demanda do mercado e a eficiência operacional, mantendo os padrões de qualidade.	\N	487
45	168	1	5	yes	Optimization of the leaf extraction process to increase efficiency without compromising fiber quality.	{"Tools for harvesting and cutting the Chelyocarpus Ulei leaf bud","machines for the treatment and refinement of the fibers","including drying and conditioning systems","blending and carding equipment for integration with cotton","spinning machines and industrial looms for the production of the final textile material."}	{"Fresh Chelyocarpus Ulei leaf bud","water and energy for the cleaning and fiber transformation processes",etc.}	{"Expertise in fiber extraction and processing from Chelyocarpus Ulei","Knowledge in textile blending techniques (fiber-cotton integration)","Operation of machinery for fiber refinement spinning and weaving","Experience in quality control to ensure consistency in fiber properties","Logistics and supply chain management for biomass collection and distribution."}	100	kg	4000	kg	yes	Ensuring a consistent supply of high-quality Chelyocarpus Ulei biomass, Developing efficient harvesting and transportation networks while maintaining sustainability, Storage and preservation of raw material to prevent degradation before processing, Infrastructure investments required for large-scale fiber processing.	yes	Market acceptance and consumer demand for sustainable textiles, Competition with synthetic and established natural fibers in pricing and performance.	\N	4095
46	168	2	5	yes	Optimización del proceso de extracción de hojas para aumentar la eficiencia sin comprometer la calidad de la fibra.	{"Herramientas para cosechar y cortar la yema foliar de Chelyocarpus Ulei","máquinas para el tratamiento y refinamiento de las fibras","incluidos sistemas de secado y acondicionamiento","equipos de mezcla y cardado para su integración con algodón","máquinas de hilar y telares industriales para la producción del material textil final."}	{"Yema de hoja fresca de Chelyocarpus Ulei","agua y energía para los procesos de limpieza y transformación de fibras",etc.}	{"Experiencia en la extracción y procesamiento de fibra de Chelyocarpus Ulei","Conocimientos en técnicas de mezcla textil (integración de fibra y algodón)","Funcionamiento de maquinaria para el refinamiento de fibras, hilatura y tejido","Experiencia en control de calidad para garantizar la consistencia de las propiedades de la fibra","Logística y gestión de la cadena de suministro para la recolección y distribución de biomasa."}	100	kg	4000	kg	yes	Garantizar un suministro constante de biomasa de Chelyocarpus Ulei de alta calidad, desarrollar redes de recolección y transporte eficientes y, al mismo tiempo, mantener la sostenibilidad, almacenar y preservar la materia prima para evitar la degradación antes del procesamiento, son necesarias inversiones en infraestructura para el procesamiento de fibra a gran escala.	yes	Aceptación del mercado y demanda de textiles sostenibles por parte de los consumidores, competencia con fibras sintéticas y naturales establecidas en cuanto a precios y rendimiento.	\N	4095
47	168	3	5	yes	Otimização do processo de extração de folhas para aumentar a eficiência sem comprometer a qualidade da fibra.	{"Ferramentas para colher e cortar o broto foliar de Chelyocarpus Ulei","máquinas para tratamento e refinamento das fibras","incluindo sistemas de secagem e condicionamento","equipamento de mistura e cardagem para integração com algodão","máquinas de fiar e teares industriais para a produção do material têxtil final."}	{"Broto de folha fresco de Chelyocarpus Ulei","água e energia para os processos de limpeza e transformação de fibras",etc.}	{"Experiência em extração e processamento de fibras de Chelyocarpus Ulei","Conhecimento em técnicas de mistura têxtil (integração fibra-algodão)","Operação de máquinas para refinamento de fibras, fiação e tecelagem","Experiência em controle de qualidade para garantir consistência nas propriedades da fibra","Logística e gerenciamento da cadeia de suprimentos para coleta e distribuição de biomassa."}	100	kg	4000	kg	yes	Garantir um fornecimento consistente de biomassa de Chelyocarpus Ulei de alta qualidade, desenvolver redes eficientes de colheita e transporte, mantendo a sustentabilidade, armazenamento e preservação de matéria-prima para evitar a degradação antes do processamento, investimentos em infraestrutura necessários para o processamento de fibras em grande escala.	yes	Aceitação do mercado e demanda do consumidor por têxteis sustentáveis, concorrência com fibras sintéticas e naturais estabelecidas em preços e desempenho.	\N	4095
48	167	1	5	yes	Optimization of the leaf extraction process to increase efficiency without compromising fiber quality.	{"Tools for harvesting and cutting the Astrocaryum Chambira leaf bud","machines for the treatment and refinement of the fibers including drying and conditioning systems","blending and carding equipment for integration with cotton","spinning machines and industrial looms for the production of the final textile material."}	{"Fresh Astrocaryum Chambira leaf bud","water and energy for the cleaning and fiber transformation processes",etc.}	{"Expertise in fiber extraction and processing from Astrocaryum Chambira","Knowledge in textile blending techniques (fiber-cotton integration)","Operation of machinery for fiber refinement spinning and weaving","Experience in quality control to ensure consistency in fiber properties","Logistics and supply chain management for biomass collection and distribution."}	100	kg	4000	kg	yes	Ensuring a consistent supply of high-quality Astrocaryum Chambira biomass, Developing efficient harvesting and transportation networks while maintaining sustainability, Storage and preservation of raw material to prevent degradation before processing, Infrastructure investments required for large-scale fiber processing.	yes	Market acceptance and consumer demand for sustainable textiles, Competition with synthetic and established natural fibers in pricing and performance.	\N	4095
57	220	1	5	yes	A main scalability is the acquisition of a industrial Spray dryer that can handle a dense liquid. As mentioned before, the beverage is highly nutritive therefore could be rapidly contaminated, therefore a Hight-tech liquid packaging is needed, such is tetra pack	{"Spray dryer","tetra pak"}	{Quinoa,Asai,water}	{Chemist,"chemical engineer"}	100	kg	200	kg	yes	Açai supply presents a scalability challenge: Bolivian producers are still organizing, and the cold chain remains underdeveloped, although several organizations are working and improving from the fruit harvest, cold chains, etc. That is one reason to obtain the lyophilized product from the Food Bolivian company (a government company that buy in a preferential price to producers)  Quinoa, however, benefits from established export channels. This contrast requires a dual sourcing strategy to ensure consistent, scalable production, also several companies are exporting and is easier to get the raw material.	yes	The need of partners, Swebol have an agreement with a National company (Andean Forest food) that are interested to invest in this product.	\N	1920
49	167	2	5	yes	Optimización del proceso de extracción de hojas para aumentar la eficiencia sin comprometer la calidad de la fibra.	{"Herramientas para cosechar y cortar la yema foliar de Astrocaryum Chambira","máquinas para el tratamiento y refinamiento de las fibras, incluidos los sistemas de secado y acondicionamiento","equipos de mezcla y cardado para su integración con algodón","máquinas de hilar y telares industriales para la producción del material textil final."}	{"Yema de hoja fresca de Astrocaryum Chambira","agua y energía para los procesos de limpieza y transformación de fibras",etc.}	{"Experiencia en la extracción y procesamiento de fibras de Astrocaryum Chambira","Conocimientos en técnicas de mezcla textil (integración de fibra y algodón)","Funcionamiento de maquinaria para el refinamiento de fibras, hilatura y tejido","Experiencia en control de calidad para garantizar la consistencia de las propiedades de la fibra","Logística y gestión de la cadena de suministro para la recolección y distribución de biomasa."}	100	kg	4000	kg	yes	Garantizar un suministro constante de biomasa de Astrocaryum Chambira de alta calidad, desarrollar redes de recolección y transporte eficientes y, al mismo tiempo, mantener la sostenibilidad, almacenar y preservar la materia prima para evitar la degradación antes del procesamiento, son necesarias inversiones en infraestructura para el procesamiento de fibra a gran escala.	yes	Aceptación del mercado y demanda de textiles sostenibles por parte de los consumidores, competencia con fibras sintéticas y naturales establecidas en cuanto a precios y rendimiento.	\N	4095
50	167	3	5	yes	Otimização do processo de extração de folhas para aumentar a eficiência sem comprometer a qualidade da fibra.	{"Ferramentas para colher e cortar o broto foliar de Astrocaryum Chambira","máquinas para tratamento e refinamento das fibras, incluindo sistemas de secagem e condicionamento","equipamento de mistura e cardagem para integração com algodão","máquinas de fiar e teares industriais para a produção do material têxtil final."}	{"Broto de folha fresco de Astrocaryum Chambira","água e energia para os processos de limpeza e transformação de fibras",etc.}	{"Experiência em extração e processamento de fibras de Astrocaryum Chambira","Conhecimento em técnicas de mistura têxtil (integração fibra-algodão)","Operação de máquinas para refinamento de fibras, fiação e tecelagem","Experiência em controle de qualidade para garantir consistência nas propriedades da fibra","Logística e gerenciamento da cadeia de suprimentos para coleta e distribuição de biomassa."}	100	kg	4000	kg	yes	Garantir um fornecimento consistente de biomassa de Astrocaryum Chambira de alta qualidade, desenvolver redes eficientes de colheita e transporte, mantendo a sustentabilidade, armazenamento e preservação de matéria-prima para evitar a degradação antes do processamento, investimentos em infraestrutura necessários para o processamento de fibras em grande escala.	yes	Aceitação do mercado e demanda do consumidor por têxteis sustentáveis, concorrência com fibras sintéticas e naturais estabelecidas em preços e desempenho.	\N	4095
51	166	1	5	yes	Optimization of the leaf bud extraction process to increase efficiency without compromising fiber quality.	{"Tools for harvesting and cutting the Mauritia flexuosa leaf bud","machines for the treatment and refinement of the fibers","including drying and conditioning systems","blending and carding equipment for integration with cotton","spinning machines and industrial looms for the production of the final textile material."}	{"Fresh Mauritia flexuosa leaf bud","water and energy for the cleaning and fiber transformation processes",etc.}	{"Expertise in fiber extraction and processing from Mauritia flexuosa","Knowledge in textile blending techniques (fiber-cotton integration)","Operation of machinery for fiber refinement spinning and weaving","Experience in quality control to ensure consistency in fiber properties","Logistics and supply chain management for biomass collection and distribution."}	100	kg	4000	kg	yes	Ensuring a consistent supply of high-quality Mauritia flexuosa biomass, Developing efficient harvesting and transportation networks while maintaining sustainability, Storage and preservation of raw material to prevent degradation before processing, Infrastructure investments required for large-scale fiber processing.	yes	Market acceptance and consumer demand for sustainable textiles, Competition with synthetic and established natural fibers in pricing and performance.	\N	4095
52	166	2	5	yes	Optimización del proceso de extracción de yemas foliares para aumentar la eficiencia sin comprometer la calidad de la fibra.	{"Herramientas para cosechar y cortar la yema foliar de Mauritia flexuosa","máquinas para el tratamiento y refinamiento de las fibras","incluidos sistemas de secado y acondicionamiento","equipos de mezcla y cardado para su integración con algodón","máquinas de hilar y telares industriales para la producción del material textil final."}	{"Yema de hoja fresca de Mauritia flexuosa","agua y energía para los procesos de limpieza y transformación de fibras",etc.}	{"Experiencia en la extracción y procesamiento de fibra de Mauritia flexuosa","Conocimientos en técnicas de mezcla textil (integración de fibra y algodón)","Funcionamiento de maquinaria para el refinamiento de fibras, hilatura y tejido","Experiencia en control de calidad para garantizar la consistencia de las propiedades de la fibra","Logística y gestión de la cadena de suministro para la recolección y distribución de biomasa."}	100	kg	4000	kg	yes	Garantizar un suministro constante de biomasa de Mauritia flexuosa de alta calidad, desarrollar redes de recolección y transporte eficientes y, al mismo tiempo, mantener la sostenibilidad, almacenar y preservar la materia prima para evitar la degradación antes del procesamiento, son necesarias inversiones en infraestructura para el procesamiento de fibra a gran escala.	yes	Aceptación del mercado y demanda de textiles sostenibles por parte de los consumidores, competencia con fibras sintéticas y naturales establecidas en cuanto a precios y rendimiento.	\N	4095
63	211	1	5	yes	The main challenges focus on maintaining seed quality (G0 - G1) under Amazonian conditions and controlling pathogens, such as Trichoderma spp, that affect fungal crops. In addition, centrifugal extraction and separation processes require additional validations to optimize operating flows and ensure the scalability of cosmetic extracts.	{"High Efficiency Pasteurization System — SIPAE","Reactor for maintaining optimal operating conditions for mycelium maintenance - Re (COM) 2","System for Optimal Mycelium Growth — SiCom","Low-Frequency Electromagnetic Field-Assisted Growth Induction System - ICAELF-EMFS","Automation/monitoring and control system — SymCore."}	{"Skills in fungiculture","chemist or chemical engineer (extraction processes)","microbiologists (G0 and G1 seed management)."}	{"Skills in fungiculture (cultivation)","Chemical or Chemical Engineer (extraction processes)","Microbiologist (management of G0 and G1 seeds)."}	0.7	g	1	kg	no	N.A	no	N.A	\N	504
53	166	3	5	yes	Otimização do processo de extração do broto foliar para aumentar a eficiência sem comprometer a qualidade da fibra.	{"Ferramentas para colher e cortar o broto foliar de Mauritia flexuosa","máquinas para tratamento e refinamento das fibras","incluindo sistemas de secagem e condicionamento","equipamento de mistura e cardagem para integração com algodão","máquinas de fiar e teares industriais para a produção do material têxtil final."}	{"Broto de folha fresco de Mauritia flexuosa","água e energia para os processos de limpeza e transformação de fibras",etc.}	{"Experiência em extração e processamento de fibras da Mauritia flexuosa","Conhecimento em técnicas de mistura têxtil (integração fibra-algodão)","Operação de máquinas para refinamento de fibras, fiação e tecelagem","Experiência em controle de qualidade para garantir consistência nas propriedades da fibra","Logística e gerenciamento da cadeia de suprimentos para coleta e distribuição de biomassa."}	100	kg	4000	kg	yes	Garantir um fornecimento consistente de biomassa Mauritia flexuosa de alta qualidade, desenvolver redes eficientes de colheita e transporte, mantendo a sustentabilidade, armazenamento e preservação de matéria-prima para evitar a degradação antes do processamento, investimentos em infraestrutura necessários para o processamento de fibras em grande escala.	yes	Aceitação do mercado e demanda do consumidor por têxteis sustentáveis, concorrência com fibras sintéticas e naturais estabelecidas em preços e desempenho.	\N	4095
54	170	1	5	no	Like optimizing ultrasound parameters for large batches to ensure uniform antinutrient removal without protein loss, and acquiring specialized equipment such as decorticators and industrial-scale ultrasonic reactors. Solutions involve incremental pilot testing, collaboration with equipment suppliers, and process control automation to maintain quality during scale-up.	{"Centrifuge for mechanical dehydration","Convection forced-air drying oven","High-speed turbine pulverizer mill (mesh 80)","Mechanical oil press (Florapower system)","Ultrasonic extraction system","Stainless steel storage tanks","Industrial water installations"}	{"Solvents (ethanol water)","pH adjustment chemicals (acids and bases)","Filtration membranes","Packaging materials (trilaminate aluminized bags)","Calibration standards for analytical equipment","Cleaning agents","Inert gas for packaging atmosphere (eg.nitrogen)"}	{"Food technologists","Chemical engineers with expertise in protein extraction and purification","Process engineers skilled in scale up and industrial drying","Quality control specialists","Sensory analysis experts","Bioprocess technicians familiar with ultrasound assisted extraction","Project managers experienced in food ingredient development"}	2000	kg	20000	kg	no	Main barriers include limited continuous supply of high-quality raw materials due to seasonal harvests and small-scale local farming, plus infrastructure constraints in remote areas affecting transport reliability. A key challenge with sacha inchi seeds is their high unsaturated fat content, which quickly turns rancid upon oxygen exposure, affecting taste and shelf life. Solutions include establishing supplier cooperatives, and working closely with local farmers to improve yield and quality consistency.	no	Lupin and sacha inchi face high raw material costs often 10 times more than common crops like soy, pea, or rice due to limited and fragmented supply chains. Specialized processing, such as alkaloid removal or oil/protein extraction, requires costly infrastructure. Quality control to manage rancidity or residual antinutrients adds further expense. Without economies of scale or broad market awareness, achieving price competitiveness remains a major hurdle.	\N	3075
55	170	2	5	no	Como la optimización de los parámetros de ultrasonido para lotes grandes para garantizar una eliminación uniforme de los antinutrientes sin pérdida de proteínas y la adquisición de equipos especializados, como decorticadores y reactores ultrasónicos a escala industrial. Las soluciones incluyen pruebas piloto graduales, la colaboración con los proveedores de equipos y la automatización del control de procesos para mantener la calidad durante la ampliación.	{"Centrífuga para deshidratación mecánica","Horno de secado con aire forzado por convección","Molino pulverizador de turbina de alta velocidad (malla 80)","Prensa de aceite mecánica (sistema Florapower)","Sistema de extracción ultrasónica","Tanques de almacenamiento de acero inoxidable","Instalaciones de agua industriales"}	{"Disolventes (etanol y agua)","Productos químicos para ajustar el pH (ácidos y bases)","Membranas de filtración","Materiales de embalaje (bolsas aluminizadas trilaminadas)","Estándares de calibración para equipos analíticos","Agentes de limpieza","Gas inerte para la atmósfera de envasado (por ejemplo, nitrógeno)"}	{"Tecnólogos de alimentos","Ingenieros químicos con experiencia en la extracción y purificación de proteínas","Ingenieros de procesos especializados en escalado y secado industrial","Especialistas en control de calidad","Expertos en análisis sensorial","Técnicos de bioprocesos familiarizados con la extracción asistida por ultrasonido","Gerentes de proyectos con experiencia en el desarrollo de ingredientes alimentarios"}	2000	kg	20000	kg	no	Las principales barreras incluyen el suministro continuo limitado de materias primas de alta calidad debido a las cosechas estacionales y la agricultura local en pequeña escala, además de las restricciones de infraestructura en áreas remotas que afectan la confiabilidad del transporte. Un desafío clave de las semillas de sacha inchi es su alto contenido de grasas insaturadas, que se vuelven rancias rápidamente al exponerse al oxígeno, lo que afecta su sabor y su vida útil. Las soluciones incluyen establecer cooperativas de proveedores y trabajar en estrecha colaboración con los agricultores locales para mejorar la consistencia del rendimiento y la calidad.	no	El altramuz y el sacha inchi se enfrentan a altos costos de materias primas, a menudo 10 veces más que los cultivos comunes como la soja, los guisantes o el arroz, debido a las cadenas de suministro limitadas y fragmentadas. El procesamiento especializado, como la eliminación de alcaloides o la extracción de aceites y proteínas, requiere una infraestructura costosa. El control de calidad para controlar la rancidez o los antinutrientes residuales aumenta los gastos. Sin economías de escala ni un amplio conocimiento del mercado, lograr la competitividad en materia de precios sigue siendo un gran obstáculo.	\N	3075
56	170	3	5	no	Como otimizar os parâmetros de ultrassom para grandes lotes para garantir a remoção uniforme de antinutrientes sem perda de proteína e adquirir equipamentos especializados, como decorticadores e reatores ultrassônicos em escala industrial. As soluções envolvem testes piloto incrementais, colaboração com fornecedores de equipamentos e automação do controle de processos para manter a qualidade durante o aumento de escala.	{"Centrífuga para desidratação mecânica","Forno de secagem por convecção com ar forçado","Moinho pulverizador de turbina de alta velocidade (malha 80)","Prensa mecânica de óleo (sistema Florapower)","Sistema de extração ultrassônica","Tanques de armazenamento de aço inoxidável","Instalações industriais de água"}	{"Solventes (água com etanol)","Produtos químicos de ajuste de pH (ácidos e bases)","Membranas de filtração","Materiais de embalagem (sacos aluminizados trilaminados)","Padrões de calibração para equipamentos analíticos","Agentes de limpeza","Gás inerte para atmosfera de embalagem (por exemplo, nitrogênio)"}	{"Tecnólogos de alimentos","Engenheiros químicos com experiência em extração e purificação de proteínas","Engenheiros de processo especializados em aumento de escala e secagem industrial","Especialistas em controle de qualidade","Especialistas em análise sensorial","Técnicos de bioprocessos familiarizados com a extração assistida por ultrassom","Gerentes de projeto com experiência no desenvolvimento de ingredientes alimentícios"}	2000	kg	20000	kg	no	As principais barreiras incluem o fornecimento contínuo limitado de matérias-primas de alta qualidade devido às colheitas sazonais e à agricultura local em pequena escala, além de restrições de infraestrutura em áreas remotas que afetam a confiabilidade do transporte. Um dos principais desafios das sementes de sacha inchi é seu alto teor de gordura insaturada, que rapidamente se torna rançosa com a exposição ao oxigênio, afetando o sabor e a vida útil. As soluções incluem estabelecer cooperativas de fornecedores e trabalhar em estreita colaboração com os agricultores locais para melhorar a produtividade e a consistência da qualidade.	no	O tremoço e a sacha inchi enfrentam altos custos de matéria-prima, muitas vezes 10 vezes mais do que culturas comuns, como soja, ervilha ou arroz, devido às cadeias de suprimentos limitadas e fragmentadas. O processamento especializado, como remoção de alcalóides ou extração de óleo/proteína, requer uma infraestrutura cara. O controle de qualidade para gerenciar a rancidez ou os antinutrientes residuais aumenta as despesas. Sem economias de escala ou ampla consciência do mercado, alcançar a competitividade de preços continua sendo um grande obstáculo.	\N	3075
58	220	2	5	yes	Una escalabilidad principal es la adquisición de un secador por pulverización industrial que pueda manejar un líquido denso. Como se mencionó anteriormente, la bebida es altamente nutritiva, por lo que podría contaminarse rápidamente, por lo que se necesita un envasado de líquidos de alta tecnología, como el tetra pack	{"Secador por atomización","Tetra Pak"}	{Quinoa,Asai,agua}	{Químico,"ingeniero químico"}	100	kg	200	kg	yes	El suministro de açai presenta un desafío de escalabilidad: los productores bolivianos siguen organizándose y la cadena de frío sigue subdesarrollada, aunque varias organizaciones están trabajando y mejorando a partir de la cosecha de fruta, las cadenas de frío, etc. Esa es una de las razones para obtener el producto liofilizado de la empresa Food Bolivian (una empresa gubernamental que compra a un precio preferencial a los productores). Sin embargo, la quinua se beneficia de los canales de exportación establecidos. Este contraste requiere una estrategia de abastecimiento dual para garantizar una producción consistente y escalable. Además, varias empresas están exportando y es más fácil obtener la materia prima.	yes	Debido a la necesidad de socios, Swebol tiene un acuerdo con una empresa nacional (Andean Forest Food) que esté interesada en invertir en este producto.	\N	1920
59	220	3	5	yes	A principal escalabilidade é a aquisição de um secador por pulverização industrial que pode lidar com um líquido denso. Como mencionado anteriormente, a bebida é altamente nutritiva, portanto, pode ser rapidamente contaminada, portanto, é necessária uma embalagem líquida de alta tecnologia, como a tetra pack	{"Secador por pulverização","tetra pack"}	{Quinoa,Asai,água}	{Químico,"engenheiro químico"}	100	kg	200	kg	yes	O fornecimento de açaí apresenta um desafio de escalabilidade: os produtores bolivianos ainda estão se organizando e a cadeia de frio permanece subdesenvolvida, embora várias organizações estejam trabalhando e melhorando a partir da colheita de frutas, cadeias de frio, etc. Essa é uma das razões para obter o produto liofilizado da empresa Food Bolivian (uma empresa governamental que compra a um preço preferencial aos produtores). A quinoa, no entanto, se beneficia de canais de exportação estabelecidos. Esse contraste requer uma estratégia de fornecimento duplo para garantir uma produção consistente e escalável. Além disso, várias empresas estão exportando e é mais fácil obter a matéria-prima.	yes	Devido à necessidade de parceiros, a Swebol tem um acordo com uma empresa nacional (Andean Forest Food) que está interessada em investir neste produto.	\N	1920
60	219	1	5	yes	Maximize the reproduction of flies and collection of Hermetia illucens larvae, to increase the production of their biomass and accelerate the bioconversion process, which will improve wastewater treatment results. To do this, we will do an internship in Southeast Asia, where they have the Know How for intensive and extensive management of Hermetia illucens larvae. In addition, the availability of controllable chemical inputs for the production of improved flour from Hermetia illucens larvae is limited and restricted. In this regard, we will choose to be certified as an R+D+i center in Peru, in order to be able to safely purchase the reagents necessary for production.	{"Hermetia illucens larval biomass collection system","Rotary and vibrating screen",Bioreactor,Thermopressed,Dehydrator,Centrifuge.}	{Wastewater,"palm fiber and/or broom or lignocellulosic waste","Electrical fluid","Hermetia illucnes larvae","Earthworms (Eisenia foetida)","water and soil monitoring equipment."}	{"Experience in comprehensive solid waste management and recovery","Experience in start-up and operation of wastewater treatment","Experience in wastewater and soil monitoring","Experience in life cycle management of Hermetia illucens flies and Eisenia foetida earthworms","Experience in obtaining proteins for the preparation of balanced food."}	5	m3/h	90	m3/h	yes	Constant supply of biosorbent for percolator filters. Provide comprehensive management of solid waste and ensure the availability of escobasso and/or palm fiber for processing and obtaining bioadsorbent. Collection and transport of larval and worm biomass to obtain quality protein. Comprehensive management of controllable chemical inputs for obtaining protein and its application in balanced food.	yes	Insertion of new wastewater treatment technology for the crude palm oil extraction industry. Show potential financial indicators on the implementation of the technology. The introduction of a new balanced food for the species Arapaima gigas.	\N	496
61	219	2	5	yes	Maximizar la reproducción de moscas y recolección de larvas de Hermetia illucens, para incrementar la producción de su biomasa y acelerar el proceso de bioconversión, lo cual mejorará los resultados de tratamiento de agua residual. Para ello, realizaremos una pasantía en el Sudeste Asiático, donde cuentan con el Know How para manejo intensivo y extensivo de larvas de Hermetia illucens. Asimismo, la disponibilidad de insumos químicos fiscalizables para la producción de harina mejorada de larvas de Hermetia illucens es limitado y restringido. En tal sentido, optaremos por certificarnos como un centro de I+D+i en el Perú, para poder adquirir de manera segura los reactivos necesarios para la producción.	{"Sistema de recoleción de biomasa de larvas de Hermetia illucens","Zaranda rotativa y vibratoria",Bioreactor,Termoprensado,Deshidratador,Centriguradora.}	{"Agua residual","fibra y/o escobajo de palma o residuos lignocelulósicos","Fluido eléctrico","Larvas de Hermetia illucnes","Lombrices de tierra (Eisenia foetida)","equipos de monitoreo de agua y suelo."}	{"Experiencia en gestión integral de residuos sólidos y  valorización","Experiencia en puesta en marcha y operación de tratamiento de aguas residuales","Experiencia en monitore de aguas residuales y suelo","Experiencia en manejo de ciclo de vida de moscas de Hermetia illucens y Lombrices Eisenia foetida","Experiencia en obtención de proteínas para la elaboración de alimenbo balanceado."}	5	m3/h	90	m3/h	yes	Abastecimiento constante de bioadsorbente para filtro percolador. Brindar una gestión integral de residuos sólidos y garantizar la disponibilidad de escobajo y/o fibra de palma para procesamiento y obtención de bioadsorbente. Recolección y transporte de biomasa de larvas y lombrices para obtener proteína de calidad. Gestión integral de insumos químicos fiscalizables para obtención de proteína y su aplicación en alimento balanceado.	yes	Inserción de nueva tecnología de tratamiento de aguas residuales para la industria extractora de aceite crudo de palma. Mostrar indicadores financieros potenciales sobre implementación de la tecnología. La inserción de un nuevo alimento balanceado para la especie Arapaima gigas.	\N	496
62	219	3	5	yes	Maximize a reprodução de moscas e a coleta de larvas de Hermetia illucens, para aumentar a produção de sua biomassa e acelerar o processo de bioconversão, o que melhorará os resultados do tratamento de águas residuais. Para isso, faremos um estágio no Sudeste Asiático, onde eles têm o know-how para o manejo intensivo e extensivo das larvas de Hermetia illucens. Além disso, a disponibilidade de insumos químicos controláveis para a produção de farinha melhorada a partir de larvas de Hermetia illucens é limitada e restrita. Nesse sentido, optaremos por ser certificados como um centro de P+D+i no Perú, a fim de poder comprar com segurança os reagentes necessários para a produção.	{"Sistema de coleta de biomassa larval Hermetia illucens","Peneira rotativa e vibratória",Biorreator,Termoprensado,Desidratador,Centrífuga.}	{"Águas residuais","fibra de palma e/ou resíduos de vassoura ou lignocelulósicos","Fluido elétrico","Larvas de Hermetia illucnes","Minhocas (Eisenia foetida)","equipamentos de monitoramento de água e solo."}	{"Experiência em gestão e recuperação abrangentes de resíduos sólidos","Experiência no início e operação de tratamento de águas residuais","Experiência em monitoramento de águas residuais e solos","Experiência no gerenciamento do ciclo de vida de moscas Hermetia illucens e minhocas Eisenia foetida","Experiência na obtenção de proteínas para o preparo de alimentos balanceados."}	5	m3/h	90	m3/h	yes	Fornecimento constante de biosorbente para filtros percoladores. Fornecer gerenciamento abrangente de resíduos sólidos e garantir a disponibilidade de escobasso e/ou fibra de palma para processamento e obtenção de bioadsorvente. Coleta e transporte de biomassa de larvas e vermes para obtenção de proteína de qualidade. Gerenciamento abrangente de insumos químicos controláveis para obtenção de proteína e sua aplicação em alimentos balanceados.	yes	Inserção de nova tecnologia de tratamento de efluentes para a indústria de extração de óleo de palma bruto. Mostre possíveis indicadores financeiros sobre a implementação da tecnologia. A introdução de um novo alimento balanceado para a espécie Arapaima gigas.	\N	496
64	211	2	5	yes	Los principales retos se centran en mantener la calidad de las semillas (G0 – G1) en condiciones amazónicas y controlar patógenos, como Trichoderma spp, que afectan los cultivos fúngicos. Asimismo, los procesos de extracción y separación por centrifugación requieren validaciones adicionales para optimizar los flujos operativos y garantizar la escalabilidad de los extractos cosméticos	{"Sistema de Pasteurización de Alta Eficiencia – SIPAE","Reactor de conservación de condiciones operativas óptimas para mantenimiento del micelio - Re (COM)2","Sistema para el Crecimiento Optimo de Micelio – SiCOM","Sistema de Inducción de crecimiento asistido por Campos Electromagnéticos de baja frecuencia - ICAELF-EMFs","Sistema de automatización/monitoreo y control – SymCore."}	{"Habilidades en fungicultura","ingeniero quimos o químicos (procesos de extracción)","microbiólogos ( manejo de semillas G0 y G1)."}	{"Habilidades en fungicultura (cultivo)","Ingeniero químico o Químico (procesos de extracción)","Microbiólogo (manejo de semillas G0 y G1)."}	0.7	g	1	kg	no	N.A	no	N.A	\N	504
65	211	3	5	yes	Os principais desafios se concentram na manutenção da qualidade das sementes (G0 - G1) nas condições amazônicas e no controle de patógenos, como Trichoderma spp, que afetam as plantações de fungos. Além disso, os processos centrífugos de extração e separação exigem validações adicionais para otimizar os fluxos operacionais e garantir a escalabilidade dos extratos cosméticos.	{"Sistema de Pasteurização de Alta Eficiência — SIPAE","Reator para manter condições operacionais ideais para manutenção de micélio - Re (COM) 2","Sistema para o crescimento ideal de micélio — SiCom","Sistema de indução de crescimento assistido por campo eletromagnético de baixa frequência - ICAELF-EMFS","Sistema de automação/monitoramento e controle — SymCore."}	{"Habilidades em fungicultura","químico ou engenheiro químico (processos de extração)","microbiologistas (manejo de sementes G0 e G1)."}	{"Habilidades em fungicultura (cultivo)","Engenheiro químico ou químico (processos de extração)","Microbiologista (manejo de sementes G0 e G1)."}	0.7	g	1	kg	no	N.A	no	N.A	\N	504
\.


--
-- Data for Name: SourceClass; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."SourceClass" (id, id_language, class) FROM stdin;
1	1	Animal or vegetable fats and oils and their cleavage products; prepared animal fats; animal or vegetable waxes
1	2	Grasas y aceites animales o vegetales y sus productos de desdoblamiento; grasas animales preparadas; ceras animales o vegetales
1	3	Gorduras e óleos animais ou vegetais e seus produtos de clivagem; gorduras e óleos animais preparados e seus produtos de clivagem; ceras animais ou vegetais
2	1	Animal originated products; not elsewhere specified or included
2	2	Productos de origen animal; no especificados ni incluidos en otra parte
2	3	Produtos de origem animal; não especificados nem incluídos noutros locais; vivos
3	1	Animals; live
3	2	Animales; En Vivo
3	3	Animais; Viva
4	1	Articles of leather; saddlery and harness; travel goods, handbags and similar containers; articles of animal gut (other than silk-worm gut)
4	2	Artículos de cuero; talabartería y arneses; artículos de viaje, bolsos de mano y recipientes similares; artículos de tripa animal (excepto tripa de gusano de seda)
4	3	Artigos de couro; selaria e arreios; artigos de viagem, bolsas e contentores semelhantes; artigos de tripa de animais (excepto tripa de bicho-da-seda)
5	1	Beverages, spirits and vinegar
5	2	Bebidas, licores y vinagre
5	3	Bebidas, bebidas espirituosas e vinagre
6	1	Cereals
6	2	Cereales
6	3	Cereais
7	1	Cocoa and cocoa preparations
7	2	Cacao y preparados de cacao
7	3	Cacau e preparações de cacau
8	1	Coffee, tea, mate and spices
8	2	Café, té, mate y especias
8	3	Café, chá, mate e especiarias
9	1	Cork and articles of cork
9	2	Corcho y manufacturas de corcho
9	3	Cortiça e artigos de cortiça
10	1	Cotton
10	2	Algodón
10	3	Algodão
11	1	Dairy produce; birds' eggs; natural honey; edible products of animal origin, not elsewhere specified or included
11	2	Producción diaria; huevos de aves; miel natural; productos comestibles de origen animal, no expresados ni comprendidos en otra parte
11	3	Produção diária; ovos de aves; mel natural; produtos comestíveis de origem animal, não especificados nem incluídos noutros locais
12	1	Fish and crustaceans, molluscs and other aquatic invertebrates
12	2	Pescados y crustáceos, moluscos y otros invertebrados acuáticos
12	3	Peixes e crustáceos, moluscos e outros invertebrados aquáticos
13	1	Food industries, residues and wastes thereof; prepared animal fodder
13	2	Industrias alimentarias, residuos y desperdicios de las mismas; forraje preparado para animales
13	3	Peixes, crustáceos, moluscos e outros invertebrados aquáticos comestíveis; peixes, crustáceos, moluscos e outros invertebrados aquáticos comestíveis
14	1	Fruit and nuts, edible; peel of citrus fruit or melons
14	2	Frutas y nueces comestibles; cáscara de cítricos o melones
14	3	Fruta comestível e frutos secos; casca de citrinos ou melões
15	1	Furskins and artificial fur; manufactures thereof
15	2	Peletería y pieles artificiales; fabrica de los mismos
15	3	Peles com pêlo e peles artificiais; fabrico das mesmas
16	1	Lac; gums, resins and other vegetable saps and extracts
16	2	Laca; gomas, resinas y demás jugos y extractos vegetales
16	3	Lac; gomas, resinas e outros sucos e extractos vegetais
17	1	Manufactures of straw, esparto or other plaiting materials; basketware and wickerwork
17	2	Manufacturas de paja, esparto u otras materias trenzables; cestería y cestería
17	3	Fabricantes de palha, de esparto ou de outros materiais para entrançar; cestaria e cestaria
18	1	Meat and edible meat offal
18	2	Carne y despojos comestibles
18	3	Carne e miudezas comestíveis
19	1	Meat, fish or crustaceans, molluscs or other aquatic invertebrates; preparations thereof
19	2	Carne, pescado o crustáceos, moluscos u otros invertebrados acuáticos; preparaciones de los mismos
19	3	Carnes, peixes ou crustáceos, moluscos ou outros invertebrados aquáticos; suas preparações
20	1	Miscellaneous edible preparations
20	2	Preparaciones comestibles misceláneas
20	3	Preparações comestíveis diversas
21	1	Natural, cultured pearls; precious, semi-precious stones; precious metals, metals clad with precious metal, and articles thereof; imitation jewellery; coin
21	2	Perlas cultivadas naturales; piedras preciosas, semipreciosas; metales preciosos, metales chapados de metales preciosos y sus manufacturas; Joyería de imitación; moneda
21	3	Pérolas naturais de cultura; pedras preciosas ou semipreciosas; metais preciosos, metais revestidos de metais preciosos, e suas obras; bijutaria; moeda
22	1	Oil seeds and oleaginous fruits; miscellaneous grains, seeds and fruit, industrial or medicinal plants; straw and fodder
22	2	Semillas y frutos oleaginosos; cereales, semillas y frutos varios, plantas industriales o medicinales; paja y forraje
22	3	Sementes e frutos oleaginosos; cereais, grãos, sementes e frutos diversos; plantas industriais ou medicinais; palhas e forragens
23	1	Paper and paperboard; articles of paper pulp, of paper or paperboard
23	2	Papel y cartón; manufacturas de pasta de celulosa, de papel o cartón
23	3	Papel e cartão; artigos de pasta de papel, de papel ou de cartão
24	1	Preparations of cereals, flour, starch or milk; pastrycooks' products
24	2	Preparaciones de cereales, harina, almidón o leche; productos de pasteleros
24	3	Preparações de cereais, farinha, farinha, amido ou leite; produtos de padaria
25	1	Preparations of vegetables, fruit, nuts or other parts of plants
25	2	Preparaciones de hortalizas, frutas, nueces u otras partes de plantas
25	3	Preparações de legumes, fruta, frutos secos ou outras partes de plantas
26	1	Printed books, newspapers, pictures and other products of the printing industry; manuscripts, typescripts and plans
26	2	Libros impresos, periódicos, fotografías y otros productos de la industria gráfica; manuscritos, mecanografiados y planos
26	3	Livros impressos, jornais, imagens, fotografias e outros produtos da indústria gráfica; manuscritos, dactilografias e plantas
27	1	Products of the milling industry; malt, starches, inulin, wheat gluten
27	2	Productos de la industria molinera; malta, almidones, inulina, gluten de trigo
27	3	Produtos da indústria de moagem; malte, amidos, inulina, glúten de trigo, polpa de madeira ou outras matérias fibrosas
28	1	Pulp of wood or other fibrous cellulosic material; waste and scrap of paper or paperboard
28	2	Pasta de madera o de otra materia fibrosa celulósica; desperdicios y desechos de papel o cartón
28	3	Pasta de madeira ou de outro material fibroso celulósico; desperdícios e aparas de papel ou cartão
29	1	Raw hides and skins (other than furskins) and leather
29	2	Cueros y pieles en bruto (excepto peletería) y cuero
29	3	Peles e couros brutos (excepto peles com pêlo) e couro
30	1	Silk
30	2	Seda
30	3	Seda
31	1	Sugars and sugar confectionery
31	2	Azúcares y confitería
31	3	Açúcares e confeitaria
32	1	Tobacco and manufactured tobacco substitutes
32	2	Tabaco y sucedáneos del tabaco elaborados
32	3	Tabaco e sucedâneos de tabaco manufacturado
33	1	Trees and other plants, live; bulbs, roots and the like; cut flowers and ornamental foliage
33	2	Árboles y otras plantas, vivos; bulbos, raíces y similares; flores cortadas y follaje ornamental
33	3	Árvores vivas e outras plantas; bolbos, raízes e afins; flores cortadas e folhagem ornamental
34	1	Vegetable plaiting materials; vegetable products not elsewhere specified or included
34	2	Materias trenzables vegetales; productos vegetales no expresados ni comprendidos en otra parte
34	3	Materiais para entrançar vegetais; produtos vegetais não especificados ou incluídos noutra parte
35	1	Vegetable textile fibres; paper yarn and woven fabrics of paper yarn
35	2	Fibras textiles vegetales; hilados de papel y tejidos de hilados de papel
35	3	Fibras têxteis vegetais; fios de papel e tecidos de fio de papel
36	1	Vegetables and certain roots and tubers; edible
36	2	Hortalizas y ciertas raíces y tubérculos; comestible
36	3	Legumes e certas raízes e tubérculos; legumes comestíveis
37	1	Wood and articles of wood; wood charcoal
37	2	Madera y manufacturas de madera; carbón de leña
37	3	Madeira e artigos de madeira; carvão de madeira
38	1	Wool, fine or coarse animal hair; horsehair yarn and woven fabric
38	2	Lana, pelo fino u ordinario; hilados y tejidos de crin de caballo
38	3	Lã, pêlos de animais finos ou grosseiros; fios de crina e tecidos de crina de cavalo
\.


--
-- Data for Name: SourceSubClass; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."SourceSubClass" (id, id_language, sub_class) FROM stdin;
1	1	Algae
1	2	Algas
1	3	Algas
2	1	Archae
2	2	Archae
2	3	Arquebactéria
3	1	Bacteria
3	2	Bacterias
3	3	Bactérias
4	1	Beef cattle
4	2	Ganado vacuno
4	3	Gado
5	1	Bees
5	2	Abejas
5	3	Abelhas
6	1	Bryophyta
6	2	Briófita
6	3	Bryophyte
7	1	Camelids
7	2	Camélidos
7	3	Camelídeos
8	1	Corals reefs
8	2	Arrecifes de coral
8	3	Recifes de coral
9	1	Cotton seed
9	2	Semilla de algodón
9	3	Semente de algodão
10	1	Cotton straw
10	2	Paja de algodón
10	3	Palha de algodão
11	1	Crop weeds
11	2	Malas hierbas
11	3	Ervas daninhas
12	1	Crustose lichens
12	2	Líquenes incrustantes
12	3	Líquen incrustado
13	1	Dairy cattle
13	2	Vacas lecheras
13	3	Vacas leiteiras
14	1	Eukayriotica algae
14	2	Algas eukayrioticas
14	3	Algas eucariotas
15	1	Ferns
15	2	Helechos
15	3	Samambaias
16	1	Fishes
16	2	Peces
16	3	Peixes
17	1	Foliose lichens
17	2	Líquenes foliáceos
17	3	Líquenes de foliose
18	1	Forage crops
18	2	Cultivos forrajeros
18	3	Culturas forrageiras
19	1	Fruit
19	2	Fruta
19	3	Fruta
20	1	Fruticose lichens
20	2	Líquenes fruticosos
20	3	Líquenes fruticose
21	1	Fungi
21	2	Hongos
21	3	Cogumelos
22	1	Goats
22	2	Cabras
22	3	Cabras
23	1	Grains
23	2	Granos
23	3	Grãos
24	1	Grapes and wine
24	2	Uvas y vino
24	3	Uvas e vinho
25	1	Grasses
25	2	Pastos
25	3	Gramíneas
26	1	Harvest residues-hardwood
26	2	Residuos de cosecha-madera dura
26	3	Colheita de resíduos - madeira dura
27	1	Harvest residues-softwood plantation
27	2	Residuos de la cosecha-plantación de madera blanda
27	3	Resíduos da colheita - plantação de madeira macia
28	1	Hazardous waste
28	2	Residuos peligrosos
28	3	Resíduos perigosos
29	1	Herbaceous woody crops
29	2	Cultivos leñosos herbáceos
29	3	Culturas lenhosas herbáceas
30	1	Horses
30	2	Caballos
30	3	Cavalos
31	1	Horticulture crops
31	2	Cultivos hortícolas
31	3	Culturas hortícolas
32	1	Humans
32	2	Humanos
32	3	Humanos
33	1	Husks
33	2	Cáscaras
33	3	Cascas
34	1	Industrial organic wastes
34	2	Residuos organicos industriales
34	3	Resíduos industriais orgânicos
35	1	Inert waste
35	2	Residuos inertes
35	3	Resíduos inertes
36	1	Kelps
36	2	Algas
36	3	Algas
37	1	Leaf
37	2	Hoja
37	3	Folha
38	1	Lichens
38	2	Líquenes
38	3	Lichen
39	1	Liquid waste
39	2	Residuos líquidos
39	3	Resíduos líquidos
40	1	Logging residues
40	2	Residuos de tala
40	3	Resíduos de abate de árvores
41	1	Manure poultry
41	2	Estiércol de aves de corral
41	3	Estrume de aves
42	1	Manure-feedlot cattle
42	2	Ganado de engorda de estiércol
42	3	Gado de engorda de estrume
43	1	Manure-pigs
43	2	Estiércol-cerdos
43	3	Estrume - estrume de porco
44	1	Marine algae
44	2	Alga marina
44	3	Algas marinhas
45	1	Marine arthropods
45	2	Artrópodos marinos
45	3	Artrópodes marinhos
46	1	Marine ascidian
46	2	Ascidia marina
46	3	Ascidiano marinho
47	1	Marine bacteria
47	2	Bacterias marinas
47	3	Bactérias marinhas
48	1	Marine diatoms
48	2	Diatomeas marinas
48	3	Diatomáceas marinhas
49	1	Marine fungi
49	2	Hongos marinos
49	3	Fungos marinhos
50	1	Marine herbs
50	2	Hierbas marinas
50	3	Ervas marinhas
51	1	Marine mammals
51	2	Mamíferos marinos
51	3	Mamíferos marinhos
52	1	Marine spoges
52	2	Esponjas marinas
52	3	Esponjas marinhas
53	1	Meat processing
53	2	Procesamiento de carne
53	3	Processamento de carne
54	1	Mill wood wastes
54	2	Residuos de madera de molino
54	3	Resíduos de madeira de moinho
55	1	Miscnathus
55	2	Miscanato
55	3	Miscanate
56	1	Mites and spiders
56	2	Ácaros y arañas
56	3	Ácaros e aranhas
57	1	Molasses
57	2	Melaza
57	3	Melaço
58	1	Mollusks
58	2	Moluscos
58	3	Moluscos
59	1	Mosses
59	2	Musgos
59	3	Musgos
60	1	Municipal sewage and sludge
60	2	Aguas residuales municipales y lodos
60	3	Águas residuais municipais e lamas
61	1	Municipal solid waste
61	2	Residuos sólidos urbanos
61	3	Resíduos sólidos urbanos
62	1	Nematodes
62	2	Nematodos
62	3	Nematódeos
63	1	Nonhazardous waste
63	2	Residuos no peligrosos
63	3	Resíduos não perigosos
64	1	Nursery and cutflowers
64	2	Vivero y flores cortadas
64	3	Viveiro e flores cortadas
65	1	Oil crops
65	2	Cultivos oleaginosos
65	3	Culturas oleaginosas
66	1	Other
66	2	Otros
66	3	Outros
67	1	Pest animals
67	2	Plagas de animales
67	3	Pragas animais
68	1	Pest insects
68	2	Insectos plaga
68	3	Pragas de insectos
69	1	Pest plants
69	2	Plagas de plantas
69	3	Pragas de plantas
70	1	Pests
70	2	Plagas
70	3	Pragas
71	1	Phytoplankton
71	2	Fitoplancton
71	3	Fitoplâncton
72	1	Pigs
72	2	Cerdos
72	3	Porcos
73	1	Plankton
73	2	Plancton
73	3	Plâncton
74	1	Polytrichales
74	2	Politricales
74	3	Polytrichales
75	1	Poultry and birds
75	2	Aves de corral y pájaros
75	3	Aves de capoeira e pássaros
76	1	Prokaryotic algae
76	2	Algas procarióticas
76	3	Algas procarióticas
77	1	Protists
77	2	Protistas
77	3	Protistas
78	1	Pulplog- softwood plantation
78	2	Pulplog- plantación de madera blanda
78	3	Pulplog - plantação de madeira macia
79	1	Rays ands sharks
79	2	Rayas y tiburones
79	3	Raios e tubarões
80	1	Reed and rushes
80	2	Caña y juncos
80	3	Canas e juncos
81	1	Reed seaweeds
81	2	Algas de caña
81	3	Algas de cana
82	1	Rhizoid
82	2	Rizoide
82	3	Rhizoid
83	1	Roots
83	2	Raíces
83	3	Raízes
84	1	Sawdust
84	2	Serrín
84	3	Serradura
85	1	Sea turtles
85	2	Tortugas marinas
85	3	Tartarugas marinhas
86	1	Seabirds
86	2	Aves marinas
86	3	Aves marinhas
87	1	Seaweeds
87	2	Algas marinas
87	3	Algas marinhas
88	1	Sheep
88	2	Oveja
88	3	Ovelha
89	1	Shells
89	2	Conchas
89	3	Conchas
90	1	Short-rotation woody crops
90	2	Cultivos leñosos de rotación corta
90	3	Culturas lenhosas de curta rotação
91	1	Shrubs
91	2	Arbustos
91	3	Arbustos
92	1	Solid waste-food
92	2	Residuos sólidos-alimentos
92	3	Resíduos sólidos-alimentares
93	1	Solid waste-grease trap
93	2	Trampa de residuos sólidos-grasa
93	3	Armadilha de resíduos sólidos e gorduras
94	1	Solid waste-green
94	2	Residuos sólidos-verde
94	3	Resíduos sólidos-verdes
95	1	Solid waste-other
95	2	Residuos sólidos-otros
95	3	Resíduos sólidos - outros
96	1	Solid waste-paper
96	2	Papel de desecho sólido
96	3	Papel para resíduos sólidos
97	1	Solid waste-timber
97	2	Residuos sólidos de madera
97	3	Resíduos sólidos - madeira
98	1	Sorghum
98	2	Sorgo
98	3	Sorgo
99	1	Sorghum straw
99	2	Paja de sorgo
99	3	Palha de sorgo
100	1	Sponges
100	2	Esponjas
100	3	Esponjas
101	1	Spores
101	2	Esporas
101	3	Esporos
102	1	Stalks
102	2	Tallos
102	3	Caules
103	1	Starch crops
103	2	Cultivos de almidón
103	3	Culturas de amido
104	1	Sugar beets
104	2	Remolacha azucarera
104	3	Beterraba sacarina
105	1	Sugar cane
105	2	Caña de azúcar
105	3	Cana-de-açúcar
106	1	Sugar crops
106	2	Cultivos de azúcar
106	3	Culturas açucareiras
107	1	Sugarcane bagasse
107	2	Bagazo de caña de azúcar
107	3	Bagaço de cana de açúcar
108	1	Sugarcane trash
108	2	Basura de caña de azúcar
108	3	Lixo da cana de açúcar
109	1	Switchgrass
109	2	Hierba de cambio
109	3	Mudar a relva
110	1	Terrestrial arthropods
110	2	Artrópodos terrestres
110	3	Artrópodes terrestres
111	1	Tree
111	2	Árbol
111	3	Árvore
112	1	Urban organic wastes
112	2	Residuos organicos urbanos
112	3	Resíduos orgânicos urbanos
113	1	Urban wood wastes
113	2	Residuos urbanos de madera
113	3	Resíduos urbanos de madeira
114	1	Viruses and virus-like
114	2	Virus y similares a virus
114	3	Vírus e semelhantes a vírus
115	1	Water weed
115	2	Hierba de agua
115	3	Capim-d'água
116	1	Wheat straw
116	2	Paja de trigo
116	3	Palha de trigo
117	1	Wild birds
117	2	Pájaros salvajes
117	3	Aves selvagens
118	1	wild mammals
118	2	Mamíferos salvajes
118	3	Mamíferos selvagens
119	1	Wood
119	2	Madera
119	3	Madeira
120	1	Wood processing residues-hardwood
120	2	Residuos de procesamiento de madera-madera dura
120	3	Resíduos de processamento de madeira - madeira dura
121	1	Wood processing residues-other
121	2	Residuos de procesamiento de madera-otros
121	3	Resíduos de processamento de madeira - outros
122	1	Wood processing residues-softwood plantation
122	2	Residuos de procesamiento de madera-plantación de madera blanda
122	3	Resíduos de processamento de madeira - plantação de madeira macia
123	1	Wood residues
123	2	Residuos de madera
123	3	Resíduos de madeira
124	1	Zooplankton
124	2	Zooplancton
124	3	Zooplâncton
\.


--
-- Data for Name: SourceType; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."SourceType" (id, id_language, type) FROM stdin;
1	1	Agricultural crops
1	2	Cultivos agrÍcolas
1	3	Culturas agrícolas
2	1	Agricultural residues
2	2	Residuos agrícolas
2	3	Resíduos agrícolas
3	1	Animal residues
3	2	Residuos animales
3	3	Resíduos animais
4	1	Animals
4	2	Animales
4	3	Animais
5	1	Forestry crops
5	2	Cultivos forestales
5	3	Culturas silvícolas
6	1	Forestry residues
6	2	Residuos forestales
6	3	Resíduos florestais
7	1	Industrial residues
7	2	Residuos industriales
7	3	Resíduos industriais
8	1	Marine
8	2	Marina
8	3	Marinha
9	1	Microorganism
9	2	Microorganismo
9	3	Micro-organismo
10	1	Municipal solid waste
10	2	Residuos sólidos urbanos
10	3	Resíduos sólidos urbanos
11	1	Plants
11	2	Plantas
11	3	Plantas
12	1	Sewage
12	2	Aguas residuales
12	3	Esgotos
\.


--
-- Data for Name: Sustainability; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Sustainability" (id, id_transformation, id_language, contributes_species_preservation, contributes_circular_economy, closes_productive_cycle_gap, replaces_materials_fossil_origin, reduces_greenhouse_effect_gasses) FROM stdin;
2	17	1	Banana is a perennial crop and is not exploited from any natural ecosystem. However, banana waste represents costs, so with this process it could become an income and be transformed into biofuel. Therefore, fossil fuels could be substituted and the residue could be sold as a by-product.	Through this technology, banana waste is used to transform it into a product. Thus, the waste is converted into raw material and transformed into biofuel. This biofuel could replace fossil fuels and be used in the same facilities for different processes. Thus, transformation adds value to waste and closes energy gaps.	t	t	t
3	17	2	El banano es un cultivo perenne y no se explota en ningún ecosistema natural. Sin embargo, los residuos de banano representan costos, por lo que con este proceso podrían convertirse en un ingreso y transformarse en biocombustible. Por lo tanto, los combustibles fósiles podrían sustituirse y el residuo podría venderse como subproducto.	Mediante esta tecnología, los residuos de banano se utilizan para transformarlos en un producto. Así, los residuos se convierten en materia prima y se transforman en biocombustible. Este biocombustible podría reemplazar a los combustibles fósiles y utilizarse en las mismas instalaciones para diferentes procesos. Por lo tanto, la transformación añade valor a los residuos y cierra las brechas energéticas.	t	t	t
4	17	3	A banana é uma cultura perene e não é explorada em nenhum ecossistema natural. No entanto, o desperdício de banana representa custos, portanto, com esse processo, ele pode se tornar uma renda e ser transformado em biocombustível. Portanto, os combustíveis fósseis poderiam ser substituídos e o resíduo poderia ser vendido como subproduto.	Por meio dessa tecnologia, resíduos de banana são usados para transformá-los em um produto. Assim, os resíduos são convertidos em matéria-prima e transformados em biocombustível. Esse biocombustível pode substituir os combustíveis fósseis e ser usado nas mesmas instalações para diferentes processos. Assim, a transformação agrega valor ao desperdício e fecha as lacunas de energia.	t	t	t
8	86	1	When mixing with other residual biomass (e.g. agroindustrial waste), it can be reduced the uncontrollable exploitation of forest biomass.	Valorization of the residual biomass from timber industry.	t	t	t
9	86	2	Cuando se mezcla con otra biomasa residual (por ejemplo, residuos agroindustriales), se puede reducir la explotación incontrolable de la biomasa forestal.	Valorización de la biomasa residual de la industria maderera.	t	t	t
10	86	3	Ao se misturar com outra biomassa residual (por exemplo, resíduos agroindustriais), pode-se reduzir a exploração incontrolável da biomassa florestal.	Valorização da biomassa residual da indústria madeireira.	t	t	t
11	92	1	Avocado is a perennial tree crop. Its seeds are of no use and do not affect any species, therefore its transformation contributes to the revalorization of this residue biomass.	Avocado seeds could become raw material to create a new product instead of being a waste product. The use of natural dyes instead of synthetic chemicals could avoid the production of GHGs.	t	t	t
12	92	2	El aguacate es un cultivo arbóreo perenne. Sus semillas no sirven para nada y no afectan a ninguna especie, por lo que su transformación contribuye a la revalorización de esta biomasa residual.	Las semillas de aguacate podrían convertirse en materia prima para crear un nuevo producto en lugar de ser un producto de desecho. El uso de colorantes naturales en lugar de productos químicos sintéticos podría evitar la producción de GEI.	t	t	t
13	92	3	O abacate é uma cultura arbórea perene. Suas sementes são inúteis e não afetam nenhuma espécie, portanto, sua transformação contribui para a revalorização dessa biomassa residual.	As sementes de abacate podem se tornar matéria-prima para criar um novo produto em vez de serem um resíduo. O uso de corantes naturais em vez de produtos químicos sintéticos poderia evitar a produção de GEE.	t	t	t
14	36	1	Yes, the husk can be used to partially  substitute commonly used adsorbent and also for soil remediation purposed and sequester carbon, which helps mitigate green house gas effects.	Husks, which usually are left out in the fields, may help moring productors to sell this product for environmental remediation purposes increasing revenues.	t	f	t
15	36	2	Sí, la cáscara se puede utilizar para sustituir parcialmente el adsorbente de uso común y también para remediar el suelo y secuestrar carbono, lo que ayuda a mitigar los efectos de los gases de efecto invernadero.	Las cáscaras, que normalmente se dejan en los campos, pueden ayudar a los productores de moringa a vender este producto con fines de remediación ambiental, lo que aumenta los ingresos.	t	f	t
16	36	3	Sim, a casca pode ser usada para substituir parcialmente o adsorvente comumente usado e também para fins de remediação do solo e sequestrar carbono, o que ajuda a mitigar os efeitos dos gases de efeito estufa.	As cascas, que geralmente são deixadas nos campos, podem ajudar os produtores matinais a vender esse produto para fins de remediação ambiental, aumentando as receitas.	t	f	t
18	117	1	By utilizing a waste product such as pear peel, which would otherwise be discarded, the extraction process can help reduce waste and promote sustainability. Additionally, the cellulose extracted from the pear peel can be used for various applications, such as the production of biodegradable materials, which can help reduce the use of non-renewable resources and promote eco-friendliness. Overall, while the cellulose extraction process itself may not directly impact the conservation or preservation of the species, it can contribute to sustainable practices and promote the revalorization of waste products.	The cellulose extraction of pear peel biomass can contribute to the circular economy in several ways. Firstly, it can help reduce waste by utilizing a waste product that would otherwise be discarded. Secondly, the extracted cellulose can be used to produce various products, such as biodegradable materials or textiles, which can then be recycled or reused at the end of their useful life. This helps to promote the reuse of materials and reduce the reliance on non-renewable resources. Additionally, the cellulose extraction process itself can be optimized to reduce waste and promote energy efficiency, further contributing to the circular economy.	t	t	t
37	161	2	Sí, la producción de MFC contribuiría a la conservación y revalorización del recurso. La generación de una nueva cadena de valor en la industria del cacao y el chocolate también podría generar nuevos ingresos para la industria y para la población local.	Sí, añadir valor a un biorresiduo de la industria del cacao y el chocolate contribuirá a la CE, ya que aumentará la rentabilidad de la industria. Además, este proceso contribuirá a la reducción de los residuos del medio ambiente y minimizará su impacto negativo.	t	t	t
19	117	2	Al utilizar un producto de desecho como la cáscara de pera, que de otro modo se desecharía, el proceso de extracción puede ayudar a reducir los residuos y promover la sostenibilidad. Además, la celulosa extraída de la cáscara de pera se puede utilizar para diversas aplicaciones, como la producción de materiales biodegradables, que pueden ayudar a reducir el uso de recursos no renovables y promover el respeto al medio ambiente. En general, si bien el proceso de extracción de celulosa en sí mismo puede no afectar directamente a la conservación o preservación de la especie, puede contribuir a las prácticas sostenibles y promover la revalorización de los productos de desecho.	La extracción con celulosa de la biomasa de cáscara de pera puede contribuir a la economía circular de varias maneras. En primer lugar, puede ayudar a reducir los residuos al utilizar un producto de desecho que de otro modo se desecharía. En segundo lugar, la celulosa extraída se puede utilizar para producir diversos productos, como materiales biodegradables o textiles, que luego se pueden reciclar o reutilizar al final de su vida útil. Esto ayuda a promover la reutilización de materiales y a reducir la dependencia de recursos no renovables. Además, el propio proceso de extracción de celulosa se puede optimizar para reducir los residuos y promover la eficiencia energética, contribuyendo aún más a la economía circular.	t	t	t
20	117	3	Ao utilizar um produto residual, como a casca de pera, que de outra forma seria descartada, o processo de extração pode ajudar a reduzir o desperdício e promover a sustentabilidade. Além disso, a celulose extraída da casca de pera pode ser usada para várias aplicações, como a produção de materiais biodegradáveis, que podem ajudar a reduzir o uso de recursos não renováveis e promover a ecologia. No geral, embora o processo de extração de celulose em si possa não impactar diretamente a conservação ou preservação da espécie, ele pode contribuir para práticas sustentáveis e promover a revalorização de resíduos.	A extração de celulose da biomassa da casca de pera pode contribuir para a economia circular de várias maneiras. Em primeiro lugar, pode ajudar a reduzir o desperdício, utilizando um produto residual que, de outra forma, seria descartado. Em segundo lugar, a celulose extraída pode ser usada para produzir vários produtos, como materiais biodegradáveis ou têxteis, que podem ser reciclados ou reutilizados no final de sua vida útil. Isso ajuda a promover a reutilização de materiais e reduzir a dependência de recursos não renováveis. Além disso, o próprio processo de extração de celulose pode ser otimizado para reduzir o desperdício e promover a eficiência energética, contribuindo ainda mais para a economia circular.	t	t	t
21	72	1	Yes, coffee husks residues can be used as raw materials for the production of important intermediates in chemical industry	This process, reduce the high ammount of residues produce each year in the Ecuadorian agro	t	t	t
22	72	2	Sí, los residuos de cáscaras de café se pueden utilizar como materias primas para la producción de productos intermedios importantes en la industria química	Este proceso reduce la alta cantidad de residuos que se producen cada año en el agro ecuatoriano	t	t	t
23	72	3	Sim, resíduos de cascas de café podem ser usados como matéria-prima para a produção de intermediários importantes na indústria química	Esse processo reduz a alta quantidade de resíduos produzidos a cada ano no agronegócio equatoriano	t	t	t
24	78	1	Yes, revalorization into important intermediates on chemical industry	re-use of residues	t	t	t
25	78	2	Sí, revalorización en importantes intermediarios de la industria química	reutilización de residuos	t	t	t
26	78	3	Sim, revalorização em intermediários importantes na indústria química	reutilização de resíduos	t	t	t
27	141	1	Yes	There is a need for more non-wood cellulose to supplement wood pulp. This prevents logging, deforestation, loss of habitats and loss of biodiversity. The cellulose can also be used to make nanocrystalline cellulose which has a number of applications in food, pharmaceutical, medical industries and for wastewater treatment and nanocomposite materials.	t	t	t
28	141	2	Sí	Se necesita más celulosa no maderera para complementar la pulpa de madera. Esto evita la tala, la deforestación, la pérdida de hábitats y la pérdida de biodiversidad. La celulosa también se puede utilizar para fabricar celulosa nanocristalina, que tiene varias aplicaciones en las industrias alimentaria, farmacéutica y médica y para el tratamiento de aguas residuales y en materiales nanocompuestos.	t	t	t
29	141	3	sim	Há necessidade de mais celulose não madeireira para complementar a polpa de madeira. Isso evita a extração de madeira, o desmatamento, a perda de habitats e a perda de biodiversidade. A celulose também pode ser usada para fazer celulose nanocristalina, que tem várias aplicações nas indústrias alimentícia, farmacêutica, médica e para tratamento de águas residuais e materiais nanocompósitos.	t	t	t
33	162	1	Yes, conventional antibiotics in the environment can generate bacterial resistance genes, decrease microbial diversity, and can be toxic to some animals such as fish and invertebrates. Meanwhile, natural antibacterials are more eco-friendly alternatives.	Yes, using residues from eucalyptus forest/crop management contributes to the CE, promoting a sustiaable use of an acgricultural/crop waste and minimizing the use of antibiotics produced by microorganisms tha can be harmful or can produce resistence to bacterial pathogens.	t	f	t
34	162	2	Sí, los antibióticos convencionales en el medio ambiente pueden generar genes de resistencia bacteriana, disminuir la diversidad microbiana y pueden ser tóxicos para algunos animales, como los peces y los invertebrados. Mientras tanto, los antibacterianos naturales son alternativas más ecológicas.	Sí, el uso de residuos del manejo de bosques y cultivos de eucaliptos contribuye a la CE, ya que promueve el uso sostenible de los residuos agrícolas o agrícolas y minimiza el uso de antibióticos producidos por microorganismos que pueden ser dañinos o pueden producir resistencia a los patógenos bacterianos.	t	f	t
35	162	3	Sim, antibióticos convencionais no ambiente podem gerar genes de resistência bacteriana, diminuir a diversidade microbiana e podem ser tóxicos para alguns animais, como peixes e invertebrados. Enquanto isso, os antibacterianos naturais são alternativas mais ecológicas.	Sim, o uso de resíduos do manejo florestal/agrícola de eucalipto contribui para a CE, promovendo o uso sustentável de resíduos agrícolas e minimizando o uso de antibióticos produzidos por microrganismos que podem ser prejudiciais ou produzir resistência a patógenos bacterianos.	t	f	t
36	161	1	Yes, MFC production would contribute to the conservation and revalorization of the resource. The generation of a new value chain in cocoa/chocolate industry could also generate new income  to the industry as well as to the local people.	Yes, adding value to a bioresidue from cocoa/chocolate industry will contribute to the CE as it will increases the rentability of the industry. Additionally, this process will contribute to the reduction of wastes from the environment and will minimize their nagative impact.	t	t	t
38	161	3	Sim, a produção de MFC contribuiria para a conservação e revalorização do recurso. A geração de uma nova cadeia de valor na indústria de cacau/chocolate também pode gerar novas receitas para a indústria e para a população local.	Sim, agregar valor a um biorresíduo da indústria de cacau/chocolate contribuirá para a CE, pois aumentará a rentabilidade da indústria. Além disso, esse processo contribuirá para a redução dos resíduos do meio ambiente e minimizará seu impacto negativo.	t	t	t
39	160	1	This transformation primarily contributes to waste revalorization rather than species conservation, as it creates value from banana peels that would otherwise be urban waste. However, by creating an economic incentive for banana production through waste utilization, it indirectly supports banana cultivation sustainability and could encourage preservation of commercially valuable banana varieties in Ethiopian agricultural systems.	The transformation of banana peels into poultry feed strongly contributes to circular economy principles for several key reasons:\n\nWaste Reduction & Resource Recovery:\n\nConverts urban organic waste (banana peels) into valuable animal feed\nReduces municipal waste management burden (document mentions 30% uncollected waste in Aksum)\nCreates value from what was previously considered waste\n\nEconomic Benefits:\n\nReduces feed costs (5.84% savings with 13% peel incorporation)\nCreates new economic opportunities in waste collection/processing\nReduces corn dependency in feed production\n\nEnvironmental Impact:\n\nDecreases landfill use\nReduces waste-related pollution in urban areas\nLowers pressure on corn production for feed\n\nCircular Loop Creation:\n\nWaste → Feed → Animal Production → Food → Waste\nUrban-Rural resource cycle\nLinks food consumption to agricultural production	t	f	t
40	160	2	Esta transformación contribuye principalmente a la revalorización de los residuos más que a la conservación de las especies, ya que crea valor a partir de las cáscaras de plátano que, de otro modo, serían residuos urbanos. Sin embargo, al crear un incentivo económico para la producción de banano mediante la utilización de residuos, apoya indirectamente la sostenibilidad del cultivo del banano y podría fomentar la conservación de variedades de banano de valor comercial en los sistemas agrícolas etíopes.	La transformación de las cáscaras de plátano en pienso para aves contribuye en gran medida a los principios de la economía circular por varias razones clave:\n\nReducción de residuos y recuperación de recursos:\n\nConvierte los residuos orgánicos urbanos (cáscaras de plátano) en valiosos piensos para animales\nReduce la carga que supone la gestión de residuos municipales (el documento menciona un 30% de residuos no recolectados en Aksum)\nGenera valor a partir de lo que antes se consideraba residuo\n\nBeneficios económicos:\n\nReduce los costos de alimentación (un 5,84% de ahorro con la incorporación del 13% de la cáscara)\nCrea nuevas oportunidades económicas en la recogida y el procesamiento de residuos\nReduce la dependencia del maíz en la producción de piensos\n\nImpacto ambiental:\n\nDisminuye el uso de vertederos\nReduce la contaminación relacionada con los residuos en las zonas urbanas\nReduce la presión sobre la producción de maíz para piensos\n\nCreación de bucles circulares:\n\nResiduos → Piensos → Producción animal → Alimentos → Residuos\nCiclo de recursos urbano-rurales\nVincula el consumo de alimentos con la producción agrícola	t	f	t
41	160	3	Essa transformação contribui principalmente para a revalorização dos resíduos e não para a conservação das espécies, pois cria valor a partir das cascas de banana que, de outra forma, seriam resíduos urbanos. No entanto, ao criar um incentivo econômico para a produção de banana por meio da utilização de resíduos, ele indiretamente apóia a sustentabilidade do cultivo de banana e pode incentivar a preservação de variedades de banana comercialmente valiosas nos sistemas agrícolas etíopes.	A transformação das cascas de banana em ração para aves contribui fortemente para os princípios da economia circular por vários motivos principais:\n\nRedução de resíduos e recuperação de recursos:\n\nConverte resíduos orgânicos urbanos (cascas de banana) em ração animal valiosa\nReduz a carga de gerenciamento de resíduos municipais (o documento menciona 30% de resíduos não coletados em Aksum)\nCria valor a partir do que antes era considerado resíduo\n\nBenefícios econômicos:\n\nReduz os custos de alimentação (5,84% de economia com 13% de incorporação de casca)\nCria novas oportunidades econômicas na coleta/processamento de resíduos\nReduz a dependência do milho na produção de ração\n\nImpacto ambiental:\n\nDiminui o uso de aterros\nReduz a poluição relacionada a resíduos em áreas urbanas\nDiminui a pressão sobre a produção de milho para alimentação\n\nCriação de loop circular:\n\nResíduos → Alimentos → Produção Animal → Alimentos → Resíduos\nCiclo de recursos urbano-rurais\nVincula o consumo de alimentos à produção agrícola	t	f	t
42	159	1	Supercritical CO2 extraction of miracle fruit seed oil can positively contribute to species conservation and revalorization in several ways. The process creates high-value products from seeds, providing economic incentives for cultivation and preservation. This commercial viability encourages planned cultivation, reducing pressure on wild populations. The sustainable nature of CO2 extraction (solvent-free, environmentally friendly) aligns with conservation goals. However, success depends on implementing proper management strategies to prevent over-exploitation, maintain genetic diversity, and ensure benefits reach local communities involved in cultivation. The technology can support species preservation by making miracle fruit cultivation more economically viable while promoting sustainable practices.	The supercritical CO2 extraction of miracle fruit seed oil strongly contributes to circular economy principles through multiple pathways. The process itself is inherently circular, with CO2 being recycled and reused. The technology enables complete utilization of the miracle fruit: the pulp for food products, seeds for oil extraction, and spent materials for agricultural inputs or bioenergy. The clean extraction technology minimizes waste and environmental impact, while enabling recovery of multiple valuable compounds. The process creates opportunities for cross-industry integration, from food to cosmetics to pharmaceuticals, maximizing resource value. Additionally, the technology promotes sustainable practices through energy efficiency and waste reduction, contributing to a more circular agricultural and processing system.	t	t	t
51	166	1	Yes, the transformation process helps conserve Mauritia flexuosa by utilizing its leaf bud instead of cutting down the entire tree, ensuring plant regeneration. It also promotes sustainable harvesting practices that maintain ecosystem balance and generate economic value, revalorizing the species.	Yes, this transformation aligns with circular economy principles by repurposing biomass that would otherwise be discarded, extending material lifecycles, and reducing dependence on synthetic fibers. Additionally, it integrates sustainable harvesting and recycling practices within the textile industry.	t	t	t
43	159	2	La extracción supercrítica con CO2 del aceite de semillas de frutos milagrosos puede contribuir positivamente a la conservación y revalorización de las especies de varias maneras. El proceso crea productos de alto valor a partir de semillas, lo que proporciona incentivos económicos para el cultivo y la conservación. Esta viabilidad comercial fomenta el cultivo planificado, lo que reduce la presión sobre las poblaciones silvestres. La naturaleza sostenible de la extracción de CO2 (sin disolventes, respetuosa con el medio ambiente) se alinea con los objetivos de conservación. Sin embargo, el éxito depende de la implementación de estrategias de manejo adecuadas para evitar la sobreexplotación, mantener la diversidad genética y garantizar que los beneficios lleguen a las comunidades locales involucradas en el cultivo. La tecnología puede contribuir a la conservación de las especies al hacer que el cultivo de frutas milagrosas sea más viable desde el punto de vista económico y, al mismo tiempo, promover prácticas sostenibles.	La extracción supercrítica de CO2 del aceite de semillas de frutos milagrosos contribuye en gran medida a los principios de la economía circular a través de múltiples vías. El proceso en sí es intrínsecamente circular, ya que el CO2 se recicla y reutiliza. La tecnología permite la utilización completa de la fruta milagrosa: la pulpa para productos alimenticios, las semillas para la extracción de aceite y los materiales usados para insumos agrícolas o bioenergía. La tecnología de extracción limpia minimiza los residuos y el impacto ambiental, al tiempo que permite la recuperación de múltiples compuestos valiosos. El proceso crea oportunidades para la integración intersectorial, desde la alimentación hasta los cosméticos y los productos farmacéuticos, maximizando el valor de los recursos. Además, la tecnología promueve prácticas sostenibles a través de la eficiencia energética y la reducción de residuos, lo que contribuye a un sistema agrícola y de procesamiento más circular.	t	t	t
44	159	3	A extração supercrítica de CO2 do óleo de semente de frutas milagrosas pode contribuir positivamente para a conservação e revalorização das espécies de várias maneiras. O processo cria produtos de alto valor a partir de sementes, fornecendo incentivos econômicos para o cultivo e a preservação. Essa viabilidade comercial incentiva o cultivo planejado, reduzindo a pressão sobre as populações selvagens. A natureza sustentável da extração de CO2 (sem solventes, ecologicamente correta) se alinha às metas de conservação. No entanto, o sucesso depende da implementação de estratégias de manejo adequadas para evitar a exploração excessiva, manter a diversidade genética e garantir que os benefícios cheguem às comunidades locais envolvidas no cultivo. A tecnologia pode apoiar a preservação de espécies, tornando o cultivo de frutas milagrosas mais economicamente viável e, ao mesmo tempo, promovendo práticas sustentáveis.	A extração supercrítica de CO2 do óleo de semente de fruta milagrosa contribui fortemente para os princípios da economia circular por meio de vários caminhos. O processo em si é inerentemente circular, com CO2 sendo reciclado e reutilizado. A tecnologia permite a utilização completa da fruta milagrosa: a polpa para produtos alimentícios, sementes para extração de óleo e materiais usados para insumos agrícolas ou bioenergia. A tecnologia de extração limpa minimiza o desperdício e o impacto ambiental, ao mesmo tempo que permite a recuperação de vários compostos valiosos. O processo cria oportunidades de integração intersetorial, de alimentos a cosméticos e produtos farmacêuticos, maximizando o valor dos recursos. Além disso, a tecnologia promove práticas sustentáveis por meio da eficiência energética e redução de resíduos, contribuindo para um sistema agrícola e de processamento mais circular.	t	t	t
45	168	1	Yes, the transformation process helps conserve Chelyocarpus Ulei by utilizing its leaf bud instead of cutting down the entire tree, ensuring plant regeneration. It also promotes sustainable harvesting practices that maintain ecosystem balance and generate economic value, revalorizing the species.	Yes, this transformation aligns with circular economy principles by repurposing biomass that would otherwise be discarded, extending material lifecycles, and reducing dependence on synthetic fibers. Additionally, it integrates sustainable harvesting and recycling practices within the textile industry.	t	t	t
46	168	2	Sí, el proceso de transformación ayuda a conservar el Chelyocarpus Ulei al utilizar la yema de la hoja en lugar de talar todo el árbol, lo que garantiza la regeneración de la planta. También promueve prácticas de cosecha sostenibles que mantienen el equilibrio del ecosistema y generan valor económico, revalorizando la especie.	Sí, esta transformación se alinea con los principios de la economía circular al reutilizar la biomasa que de otro modo se desecharía, extender los ciclos de vida de los materiales y reducir la dependencia de las fibras sintéticas. Además, integra prácticas sostenibles de recolección y reciclaje en la industria textil.	t	t	t
47	168	3	Sim, o processo de transformação ajuda a conservar o Chelyocarpus Ulei ao utilizar seu broto foliar em vez de cortar a árvore inteira, garantindo a regeneração da planta. Também promove práticas sustentáveis de colheita que mantêm o equilíbrio do ecossistema e geram valor econômico, revalorizando a espécie.	Sim, essa transformação se alinha aos princípios da economia circular, reaproveitando a biomassa que, de outra forma, seria descartada, estendendo os ciclos de vida dos materiais e reduzindo a dependência de fibras sintéticas. Além disso, integra práticas sustentáveis de colheita e reciclagem na indústria têxtil.	t	t	t
48	167	1	Yes, the transformation process helps conserve Astrocaryum Chambira by utilizing its leaf bud instead of cutting down the entire tree, ensuring plant regeneration. It also promotes sustainable harvesting practices that maintain ecosystem balance and generate economic value, revalorizing the species.	Yes, this transformation aligns with circular economy principles by repurposing biomass that would otherwise be discarded, extending material lifecycles, and reducing dependence on synthetic fibers. Additionally, it integrates sustainable harvesting and recycling practices within the textile industry.	t	t	t
49	167	2	Sí, el proceso de transformación ayuda a conservar Astrocaryum Chambira al utilizar la yema de la hoja en lugar de talar todo el árbol, lo que garantiza la regeneración de la planta. También promueve prácticas de cosecha sostenibles que mantienen el equilibrio del ecosistema y generan valor económico, revalorizando la especie.	Sí, esta transformación se alinea con los principios de la economía circular al reutilizar la biomasa que de otro modo se desecharía, extender los ciclos de vida de los materiales y reducir la dependencia de las fibras sintéticas. Además, integra prácticas sostenibles de recolección y reciclaje en la industria textil.	t	t	t
50	167	3	Sim, o processo de transformação ajuda a conservar o Astrocaryum Chambira ao utilizar seu broto foliar em vez de cortar a árvore inteira, garantindo a regeneração da planta. Também promove práticas sustentáveis de colheita que mantêm o equilíbrio do ecossistema e geram valor econômico, revalorizando a espécie.	Sim, essa transformação se alinha aos princípios da economia circular, reaproveitando a biomassa que, de outra forma, seria descartada, estendendo os ciclos de vida dos materiais e reduzindo a dependência de fibras sintéticas. Além disso, integra práticas sustentáveis de colheita e reciclagem na indústria têxtil.	t	t	t
52	166	2	Sí, el proceso de transformación ayuda a conservar Mauritia flexuosa al utilizar la yema de la hoja en lugar de talar todo el árbol, lo que garantiza la regeneración de la planta. También promueve prácticas de cosecha sostenibles que mantienen el equilibrio del ecosistema y generan valor económico, revalorizando la especie.	Sí, esta transformación se alinea con los principios de la economía circular al reutilizar la biomasa que de otro modo se desecharía, extender los ciclos de vida de los materiales y reducir la dependencia de las fibras sintéticas. Además, integra prácticas sostenibles de recolección y reciclaje en la industria textil.	t	t	t
53	166	3	Sim, o processo de transformação ajuda a conservar a Mauritia flexuosa ao utilizar seu broto foliar em vez de cortar a árvore inteira, garantindo a regeneração da planta. Também promove práticas sustentáveis de colheita que mantêm o equilíbrio do ecossistema e geram valor econômico, revalorizando a espécie.	Sim, essa transformação se alinha aos princípios da economia circular, reaproveitando a biomassa que, de outra forma, seria descartada, estendendo os ciclos de vida dos materiais e reduzindo a dependência de fibras sintéticas. Além disso, integra práticas sustentáveis de colheita e reciclagem na indústria têxtil.	t	t	t
54	170	1	Yes, this transformation contributes to the preservation and revalorization of the species. By promoting the cultivation of sacha inchi within mixed agricultural systems in the Ecuadorian Amazon, we support sustainable land use that respects the rainforest’s ecological balance. Sacha inchi can be intercropped with other native species, enhancing biodiversity, improving soil health, and providing income to local communities without deforestation or ecosystem disruption. This approach not only protects the Amazon but also revalues ancestral crops through modern innovation.	Yes. This transformation process contributes to the circular economy by upcycling underutilized native crops like lupino and sacha inchi often discarded or undervalued into high-value protein ingredients. The process reduces waste (husks, oilcake), reintegrates by products into food or agriculture, promotes zero-waste extraction, and supports local value chains, thus preserving biomass value while boosting local economies.	t	t	t
55	170	2	Sí, esta transformación contribuye a la preservación y revalorización de la especie. Al promover el cultivo del sacha inchi en sistemas agrícolas mixtos en la Amazonía ecuatoriana, apoyamos el uso sostenible de la tierra que respete el equilibrio ecológico de la selva tropical. El sacha inchi se puede intercalar con otras especies nativas, lo que mejora la biodiversidad, mejora la salud del suelo y proporciona ingresos a las comunidades locales sin deforestación ni alteración del ecosistema. Este enfoque no solo protege la Amazonía, sino que también revaloriza los cultivos ancestrales a través de la innovación moderna.	Sí. Este proceso de transformación contribuye a la economía circular al reciclar cultivos nativos subutilizados, como el lupino y el sacha inchi, a menudo desechados o infravalorados, para convertirlos en ingredientes proteicos de alto valor. El proceso reduce los residuos (cáscaras, torta oleaginosa), reintegra los subproductos en la alimentación o la agricultura, promueve la extracción sin residuos y apoya las cadenas de valor locales, preservando así el valor de la biomasa y, al mismo tiempo, impulsando las economías locales.	t	t	t
56	170	3	Sim, essa transformação contribui para a preservação e revalorização da espécie. Ao promover o cultivo de sacha inchi em sistemas agrícolas mistos na Amazônia equatoriana, apoiamos o uso sustentável da terra que respeite o equilíbrio ecológico da floresta tropical. O Sacha inchi pode ser consorciado com outras espécies nativas, aumentando a biodiversidade, melhorando a saúde do solo e fornecendo renda às comunidades locais sem desmatamento ou interrupção do ecossistema. Essa abordagem não apenas protege a Amazônia, mas também revaloriza as culturas ancestrais por meio da inovação moderna.	Sim Esse processo de transformação contribui para a economia circular ao reciclar culturas nativas subutilizadas, como tremoço e sacha inchi, muitas vezes descartadas ou subvalorizadas em ingredientes proteicos de alto valor. O processo reduz o desperdício (cascas, bagaço de óleo), reintegra subprodutos na alimentação ou na agricultura, promove a extração sem desperdício e apoia as cadeias de valor locais, preservando o valor da biomassa e impulsionando as economias locais.	t	t	t
57	220	1	Swebol's philosophy is rooted in conservation. With quinoa: we empowered communities to maintain traditional, organic production, for example, rotating crops and protecting native prairies and high Andean wetlands from expansion (a current environmental problem in Peru an Bolivia). For Bolivian açaí (Euterpre precatoria), we are pursuing the same ethos through agroforestry systems, partnering with local communities to harvest from the forest without degrading it, maintaining biodiverse forests.\n\nAs we scale our beverage, this commitment shapes our supply chain. Expansion must be environmentally responsible, ensuring every ingredient- from Andean quinoa to Amazonian açaí- is traceable, community-sourced, and forest-friendly. We are not just building a product; we are building a model that values ecosystems and the people who steward them.  to get the açaí, and buying a product from the government that already is beneficiating these local associations of producers	Our quinoa-açaí beverage transformation embeds circular economy principles directly into Andean and Amazonian ecosystems. By working with communities on organic, traditional production, as example rotating crops and protecting native prairies and high-Andean wetlands (bofedales), we preserve critical carbon sinks and water regulators. This approach avoids expansion into fragile ecosystems, maintaining biodiversity while supporting local livelihoods. Communities also use quinoa for their own nutrition, reinforcing food sovereignty.\n\nSourcing through agroforestry systems ensures that açaí is harvested from standing forests, not cleared land. This maintains canopy cover, sequesters carbon, and protects watersheds. Local communities uses as well other native species, such as Brazil nuts, cacao, and copoazu, provide additional food and income, further supporting biodiversity. The açaí seeds, often discarded, represent a valorization opportunity for bioenergy, composting, or biodegradable materials.	f	f	t
58	220	2	La filosofía de Swebol se basa en la conservación. Con la quinua: empoderamos a las comunidades para que mantuvieran la producción orgánica tradicional, por ejemplo, rotando los cultivos y protegiendo las praderas nativas y los humedales altoandinos de la expansión (un problema ambiental actual en Perú y Bolivia). En el caso del açaí boliviano (Euterpre precatoria), perseguimos el mismo espíritu a través de los sistemas agroforestales, asociándonos con las comunidades locales para cosechar del bosque sin degradarlo, manteniendo la biodiversidad de los bosques.\n\nA medida que ampliamos nuestras bebidas, este compromiso da forma a nuestra cadena de suministro. La expansión debe ser responsable con el medio ambiente, garantizando que todos los ingredientes, desde la quinua andina hasta el açaí amazónico, sean rastreables, de origen comunitario y respetuosos con los bosques. No solo estamos creando un producto; estamos creando un modelo que valore los ecosistemas y a las personas que los administran, para obtener el açaí y para comprar un producto del gobierno que ya está beneficiando a estas asociaciones locales de productores	Nuestra transformación de bebidas de quinoa y açaí incorpora los principios de la economía circular directamente en los ecosistemas andinos y amazónicos. Al trabajar con las comunidades en la producción orgánica y tradicional, como la rotación de cultivos y la protección de las praderas nativas y los humedales altoandinos (bofedales), preservamos los sumideros de carbono y los reguladores del agua que son fundamentales. Este enfoque evita la expansión hacia ecosistemas frágiles, manteniendo la biodiversidad y, al mismo tiempo, apoyando los medios de vida locales. Las comunidades también utilizan la quinua para su propia nutrición, lo que refuerza la soberanía alimentaria.\n\nEl abastecimiento a través de sistemas agroforestales garantiza que el açaí se coseche de bosques en pie, no de tierras taladas. Esto mantiene la cubierta vegetal, secuestra carbono y protege las cuencas hidrográficas. Las comunidades locales también utilizan otras especies nativas, como las nueces de Brasil, el cacao y el copoazú, que proporcionan alimentos e ingresos adicionales y respaldan aún más la biodiversidad. Las semillas de açaí, a menudo desechadas, representan una oportunidad de valorización para la bioenergía, el compostaje o los materiales biodegradables.	f	f	t
59	220	3	A filosofia da Swebol está enraizada na conservação. Com a quinoa: capacitamos as comunidades a manter a produção orgânica tradicional, por exemplo, rotando as plantações e protegendo as pradarias nativas e os altos pântanos andinos da expansão (um problema ambiental atual no Perú e na Bolívia). Para o açaí boliviano (Euterpre precatoria), estamos buscando o mesmo ethos por meio de sistemas agroflorestais, fazendo parcerias com comunidades locais para colher da floresta sem degradá-la, mantendo as florestas biodiversas.\n\nÀ medida que expandimos nossas bebidas, esse compromisso molda nossa cadeia de suprimentos. A expansão deve ser ambientalmente responsável, garantindo que todos os ingredientes — da quinoa andina ao açaí amazônico — sejam rastreáveis, de origem comunitária e amigáveis à floresta. Não estamos apenas construindo um produto; estamos construindo um modelo que valoriza os ecossistemas e as pessoas que os administram... para obter o açaí e comprando um produto do governo que já está beneficiando essas associações locais de produtores.	Nossa transformação de bebida de quinoa-açaí incorpora princípios de economia circular diretamente nos ecossistemas andinos e amazônicos. Ao trabalhar com comunidades na produção orgânica e tradicional, por exemplo, rotando culturas e protegendo pradarias nativas e zonas úmidas do alto dos Andes (bofedales), preservamos sumidouros críticos de carbono e reguladores de água. Essa abordagem evita a expansão em ecossistemas frágeis, mantendo a biodiversidade e apoiando os meios de subsistência locais. As comunidades também usam quinoa para sua própria nutrição, reforçando a soberania alimentar.\n\nO fornecimento por meio de sistemas agroflorestais garante que o açaí seja colhido em florestas em pé, não em terras desmatadas. Isso mantém a cobertura do dossel, sequestra carbono e protege as bacias hidrográficas. As comunidades locais também usam outras espécies nativas, como castanha do Brasil, cacau e copoaçu, que fornecem alimentos e renda adicionais, apoiando ainda mais a biodiversidade. As sementes de açaí, muitas vezes descartadas, representam uma oportunidade de valorização de bioenergia, compostagem ou materiais biodegradáveis.	f	f	t
60	219	1	The implementation of STARI YAQUA technology contributes to the conservation of water resources by avoiding contamination by wastewater from palm industries. It also values the solid waste generated by this sector.	Yes, STARI YAQUA technology is based on a circular business model, because we use solid waste (scobasso and/or fiber) as a biosorbent for the first filter, where waste water is discharged and larger solids, oils and fats, are retained, which are digested by bacteria, fungi, larvae of Hermetia illucens and Eisenia foetida worms, obtaining clean water, organic fertilizer and alternative protein source.	t	f	t
61	219	2	La implementación de la tecnología STARI YAQUA contribuye a la conservación del recurso hídrico al evitar su contaminación por aguas residuales de industrias de palma. Asimismo, valoriza los residuos sólidos generados por este sector.	Sí, la tecnología STARI YAQUA está basado en un modelo de negocio circular, debido a que utilizamos los residuos sólidos (escobajo y/o fibra) como bioadsorbente del primer filtro, donde se vierte el agua residual y queda retenido los sólidos de mayor tamaño, aceites y grasas, que son digeridos por bacterias, hongos larvas de Hermetia illucens y lombrices Eisenia foetida, obteniendo agua limpia, abono orgánico y fuente de proteína alternativa.	t	f	t
62	219	3	A implementação da tecnologia STARI YAQUA contribui para a conservação dos recursos hídricos, evitando a contaminação por águas residuais das indústrias de palma. Também valoriza os resíduos sólidos gerados por esse setor.	Sim, a tecnologia STARI YAQUA é baseada em um modelo de negócios circular, porque usamos resíduos sólidos (scobasso e/ou fibra) como biossorvente para o primeiro filtro, onde a água residual é descarregada e são retidos sólidos, óleos e gorduras maiores, que são digeridos por bactérias, fungos, larvas de vermes Hermetia illucens e Eisenia foetida, obtendo água limpa, fertilizante orgânico e fonte alternativa de proteína.	t	f	t
63	211	1	The use of Amazonian fungal species constitutes a strategic opportunity for local communities, by diversifying the production of biomass with properties of industrial interest. This approach promotes sustainable income generation and offers economic alternatives to illegal economies, strengthening young people's life plans. The SipracSEF system guides this transition from extractive collection to a controlled and technified production of fungal species.	Crop waste, once the mycelium loses its capacity to produce basidiocarps and after the primary extraction process, is used as waste biomass in digester systems implemented by the community. The resulting compost is then used in their family productive units (conucos or chagras).	t	t	f
64	211	2	El aprovechamiento de especies fúngicas amazónicas constituye una oportunidad estratégica para las comunidades locales, al diversificar la producción de biomasa con propiedades de interés industrial. Este enfoque impulsa la generación de ingresos sostenibles y ofrece alternativas económicas frente a las economías ilícitas, fortaleciendo los planes de vida de los jóvenes. El sistema SipracSef orienta esta transición desde la recolección extractiva hacia una producción controlada y tecnificada de especies fúngicas.	Los residuos del cultivo, una vez que el micelio pierde su capacidad de producir basidiocarpos y tras el proceso de extracción primaria, se aprovechan como biomasa residual en sistemas de pacas digestoras implementados por la comunidad. El compost resultante se utiliza posteriormente en sus unidades productivas familiares (conucos o chagras).	t	t	f
65	211	3	O uso de espécies de fungos amazônicos constitui uma oportunidade estratégica para as comunidades locais, ao diversificar a produção de biomassa com propriedades de interesse industrial. Essa abordagem promove a geração sustentável de renda e oferece alternativas econômicas às economias ilegais, fortalecendo os planos de vida dos jovens. O sistema SIPRacSef orienta essa transição da coleta extrativa para uma produção controlada e tecnificada de espécies fúngicas.	Resíduos agrícolas, uma vez que o micélio perde sua capacidade de produzir basidiocarpos e após o processo primário de extração, são usados como biomassa residual em sistemas digestores implementados pela comunidade. O composto resultante é então usado em suas unidades produtivas familiares (conucos ou chagras).	t	t	f
\.


--
-- Data for Name: SustainabilityDevelopmentGoal; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."SustainabilityDevelopmentGoal" (id, id_sustainability, id_sustainable_development_goal, id_language) FROM stdin;
4	2	12	1
5	2	7	1
6	2	9	1
7	3	12	2
8	3	7	2
9	3	9	2
10	4	12	3
11	4	7	3
12	4	9	3
21	8	7	1
22	8	9	1
23	8	13	1
24	9	7	2
25	9	9	2
26	9	13	2
27	10	7	3
28	10	9	3
29	10	13	3
30	11	12	1
31	12	12	2
32	13	12	3
33	14	6	1
34	14	13	1
35	14	8	1
36	14	11	1
37	15	6	2
38	15	13	2
39	15	8	2
40	15	11	2
41	16	6	3
42	16	13	3
43	16	8	3
44	16	11	3
45	18	12	1
46	18	9	1
47	18	3	1
48	19	12	2
49	19	9	2
50	19	3	2
51	20	12	3
52	20	9	3
53	20	3	3
54	21	9	1
55	22	9	2
56	23	9	3
57	24	9	1
58	25	9	2
59	26	9	3
60	27	9	1
61	27	11	1
62	27	12	1
63	28	9	2
64	28	11	2
65	28	12	2
66	29	9	3
67	29	11	3
68	29	12	3
72	33	8	1
73	33	3	1
74	33	9	1
75	33	15	1
76	33	12	1
77	33	11	1
78	34	8	2
79	34	3	2
80	34	9	2
81	34	15	2
82	34	12	2
83	34	11	2
84	35	8	3
85	35	3	3
86	35	9	3
87	35	15	3
88	35	12	3
89	35	11	3
90	36	8	1
91	36	9	1
92	36	15	1
93	36	12	1
94	36	11	1
95	37	8	2
96	37	9	2
97	37	15	2
98	37	12	2
99	37	11	2
100	38	8	3
101	38	9	3
102	38	15	3
103	38	12	3
104	38	11	3
105	39	13	1
106	39	9	1
107	39	12	1
108	40	13	2
109	40	9	2
110	40	12	2
111	41	13	3
112	41	9	3
113	41	12	3
114	42	12	1
115	42	3	1
116	43	12	2
117	43	3	2
118	44	12	3
119	44	3	3
120	45	12	1
121	45	13	1
122	45	15	1
123	46	12	2
124	46	13	2
125	46	15	2
126	47	12	3
127	47	13	3
128	47	15	3
129	48	15	1
130	48	12	1
131	48	13	1
132	49	15	2
133	49	12	2
134	49	13	2
135	50	15	3
136	50	12	3
137	50	13	3
138	51	15	1
139	51	12	1
140	51	13	1
141	52	15	2
142	52	12	2
143	52	13	2
144	53	15	3
145	53	12	3
146	53	13	3
147	54	12	1
148	54	2	1
149	54	13	1
150	54	15	1
151	54	8	1
152	54	9	1
153	55	12	2
154	55	2	2
155	55	13	2
156	55	15	2
157	55	8	2
158	55	9	2
159	56	12	3
160	56	2	3
161	56	13	3
162	56	15	3
163	56	8	3
164	56	9	3
165	57	3	1
166	57	8	1
167	57	5	1
168	57	9	1
169	57	1	1
170	57	12	1
171	57	2	1
172	58	3	2
173	58	8	2
174	58	5	2
175	58	9	2
176	58	1	2
177	58	12	2
178	58	2	2
179	59	3	3
180	59	8	3
181	59	5	3
182	59	9	3
183	59	1	3
184	59	12	3
185	59	2	3
186	60	6	1
187	60	9	1
188	60	12	1
189	60	13	1
190	61	6	2
191	61	9	2
192	61	12	2
193	61	13	2
194	62	6	3
195	62	9	3
196	62	12	3
197	62	13	3
198	63	8	1
199	63	12	1
200	63	9	1
201	64	8	2
202	64	12	2
203	64	9	2
204	65	8	3
205	65	12	3
206	65	9	3
\.


--
-- Data for Name: SustainableDevelopmentGoal; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."SustainableDevelopmentGoal" (id, id_language, goal) FROM stdin;
1	1	No poverty
1	2	Fin de la Pobreza.
1	3	Erradicar a pobreza
2	1	Zero hunger
2	2	Hambre Cero.
2	3	Erradicar a fome
3	1	Good health and well-being
3	2	Salud y Bienestar.
3	3	Saúde de qualidade
4	1	Quality education
4	2	Educación de Calidad.
4	3	Educação de qualidade
5	1	Gender equality
5	2	Igualdad de Género.
5	3	Igualdade de género
6	1	Clean water and sanitation
6	2	Agua Limpia y Saneamiento.
6	3	Água potável e saneamento
7	1	Affordable and clean energy
7	2	Energía Asequible y No Contaminante.
7	3	Energias renováveis e acessíveis
8	1	Decent work and economic growth
8	2	Trabajo Decente y Crecimiento Económico.
8	3	Trabalho digno e crescimento económico
9	1	Industry, innovation and infrastructure
9	2	Industria, Innovación e Infraestructuras
9	3	Indústria, Inovação e Infraestruturas
10	1	Reduced Inequalities
10	2	Reducción de las desigualdades
10	3	Reduzir as desigualdades
11	1	Sustainable Cities and Communities
11	2	Ciudades y Comunidades sostenibles
11	3	Cidades e comunidades sustentáveis
12	1	Responsible Consumption and Production
12	2	Producción y consumo responsables
12	3	Produção e consumo sustentáveis
13	1	Climate Action
13	2	Acción por el clima
13	3	Ação climática
14	1	Life Below Water
14	2	Vida submarina
14	3	Proteger a vida marinha
15	1	Life On Land
15	2	Vida de ecosistemas terrestres
15	3	Proteger a vida terrestre
16	1	Peace, justice and strong institutions
16	2	Paz, justicia e instituciones sólidas
16	3	Paz, justiça e instituições eficazes
17	1	Partnerships for the goals
17	2	Alianzas para lograr los objetivos
17	3	Parcerias para a implementação dos objetivos
\.


--
-- Data for Name: TechnologyReadinessLevel; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."TechnologyReadinessLevel" (id, id_language, name) FROM stdin;
2	1	TLR6: Technology demonstrated in relevant environment
2	2	TLR6: Tecnología demostrada en el entorno relevante
2	3	TLR6: Tecnologia demonstrada em ambiente relevante
3	1	TLR7: System model or prototype demonstration in operational environment
3	2	TLR7: Modelo de sistema o demostración de prototipo en el entorno operativo
3	3	TLR7: Modelo de sistema ou demonstração de protótipo em ambiente operacional
4	1	TLR8: System/model produced and qualified
4	2	TLR8: Sistema/modelo producido y calificado
4	3	TLR8: Sistema/modelo produzido e qualificado
5	1	TLR9: Actual system proven in operational environment
5	2	TLR9: Sistema real probado en entorno operativo
5	3	TLR9: Sistema real comprovado em ambiente operacional
1	1	TLR5: Technology validated in relevant environment
1	2	TLR5: Tecnología validada en el entorno relevante
1	3	TLR5: Tecnologia validada em ambiente relevante
\.


--
-- Data for Name: Transformation; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Transformation" (id_transformation, id_metadata, status, created_at) FROM stdin;
17	2	PUBLISHED	2022-10-21 11:31:30.129-05
36	6	PUBLISHED	2022-11-08 10:04:34.135-05
86	24	PUBLISHED	2022-12-01 15:40:43.298-05
92	30	PUBLISHED	2022-12-03 19:22:55.516-05
117	52	PUBLISHED	2023-03-16 07:06:56.283-05
72	13	PUBLISHED	2022-11-23 15:36:58.44-05
78	16	PUBLISHED	2022-11-29 16:34:33.995-05
141	76	PUBLISHED	2023-03-28 18:53:07.941-05
162	97	PUBLISHED	2024-11-05 12:37:00.522-05
161	96	PUBLISHED	2024-11-05 09:09:39.923-05
160	95	PUBLISHED	2024-11-01 09:00:38.284-05
159	94	PUBLISHED	2024-10-29 09:35:18.198-05
168	103	PUBLISHED	2025-03-10 11:23:08.132-05
167	102	PUBLISHED	2025-03-10 10:58:17.556-05
166	101	PUBLISHED	2025-03-10 09:54:28.208-05
170	105	PUBLISHED	2025-06-22 14:28:42.846-05
220	155	PUBLISHED	2026-01-18 13:45:59.627-05
219	154	PUBLISHED	2025-12-27 14:01:33.624-05
211	146	PUBLISHED	2025-09-15 10:47:50.256-05
\.


--
-- Data for Name: TransformationLanguage; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."TransformationLanguage" (id_transformation, id_language, original) FROM stdin;
17	1	t
17	2	f
17	3	f
36	1	t
36	2	f
36	3	f
86	1	t
86	2	f
86	3	f
92	1	t
92	2	f
92	3	f
117	1	t
117	2	f
117	3	f
72	1	t
72	2	f
72	3	f
78	1	t
78	2	f
78	3	f
141	1	t
141	2	f
141	3	f
162	1	t
162	2	f
162	3	f
161	1	t
161	2	f
161	3	f
160	1	t
160	2	f
160	3	f
159	1	t
159	2	f
159	3	f
168	1	t
168	2	f
168	3	f
167	1	t
167	2	f
167	3	f
166	1	t
166	2	f
166	3	f
170	1	t
170	2	f
170	3	f
220	1	t
220	2	f
220	3	f
219	1	f
219	2	t
219	3	f
211	1	f
211	2	t
211	3	f
\.


--
-- Data for Name: TransformationMetadata; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."TransformationMetadata" (id, picture) FROM stdin;
2	https://transformar.bio/static/img/transformations/1.jpg
6	https://transformar.bio/static/img/transformations/1.jpg
13	https://transformar.bio/static/img/transformations/1.jpg
16	https://transformar.bio/static/img/transformations/1.jpg
24	https://transformar.bio/static/img/transformations/1.jpg
30	https://transformar.bio/static/img/transformations/1.jpg
155	https://transformar.bio/static/img/transformations/2.jpg
52	https://transformar.bio/static/img/transformations/3.jpg
76	https://transformar.bio/static/img/transformations/9.jpg
94	https://transformar.bio/static/img/transformations/6.jpg
95	https://transformar.bio/static/img/transformations/9.jpg
96	https://transformar.bio/static/img/transformations/6.jpg
97	https://transformar.bio/static/img/transformations/14.jpg
101	https://transformar.bio/static/img/transformations/1.jpg
102	https://transformar.bio/static/img/transformations/1.jpg
103	https://transformar.bio/static/img/transformations/1.jpg
105	https://transformar.bio/static/img/transformations/11.jpg
154	https://transformar.bio/static/img/transformations/17.jpg
146	https://transformar.bio/static/img/transformations/5.jpg
\.


--
-- Data for Name: TransformationOBJCuration; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."TransformationOBJCuration" (id, id_transformation, id_curator, created_at, comment_basic_information, comment_transformation_process, comment_scalability, comment_sustainability, comment_market, comment_regulations, publish, committed) FROM stdin;
79	159	user-003@example.invalid	2024-11-20 20:03:22.344124-05	\N	\N	\N	\N	\N	\N	t	t
20	72	user-001@example.invalid	2022-11-29 01:59:45.986-05	\N	\N	\N	\N	\N	\N	f	t
99	211	user-192@example.invalid	2026-04-06 05:17:10.77826-05	\N	\N	\N	\N	\N	\N	t	t
19	36	user-001@example.invalid	2022-11-29 01:59:29.302-05	\N	\N	\N	\N	\N	\N	f	t
45	78	user-006@example.invalid	2023-03-15 11:23:33.597-05	\N	\N	\N	\N	\N	\N	f	t
43	72	user-006@example.invalid	2023-03-15 11:17:28.206-05	\N	\N	\N	\N	\N	\N	f	t
29	78	user-007@example.invalid	2023-01-11 09:32:36.93-05	\N	\N	\N	\N	\N	\N	f	t
76	162	user-003@example.invalid	2024-11-20 19:59:53.202633-05	\N	\N	\N	\N	\N	\N	t	t
82	166	user-009@example.invalid	2025-03-25 11:35:58.786646-05	\N	\N	\N	\N	\N	\N	t	t
78	160	user-003@example.invalid	2024-11-20 20:02:54.029359-05	\N	\N	\N	\N	\N	\N	t	t
77	161	user-003@example.invalid	2024-11-20 20:01:54.223959-05	\N	\N	\N	\N	\N	\N	t	t
26	17	user-006@example.invalid	2023-01-05 23:00:46.556-05	\N	\N	\N	\N	\N	\N	t	t
25	36	user-006@example.invalid	2023-01-05 22:53:45.329-05	\N	\N	\N	\N	\N	\N	t	t
27	72	user-007@example.invalid	2023-01-11 08:48:36.838-05	\N	\N	\N	\N	\N	\N	f	t
75	161	user-007@example.invalid	2024-11-12 10:12:20.831451-05	\N	\N	\N	\N	\N	\N	f	t
74	162	user-007@example.invalid	2024-11-12 09:51:00.215543-05	\N	\N	\N	\N	\N	\N	f	t
96	220	user-008@example.invalid	2026-02-27 16:24:20.480022-05	\N	\N	\N	\N	\N	\N	t	t
64	141	user-009@example.invalid	2023-04-06 10:23:51.075-05	\N	\N	\N	\N	\N	\N	t	t
63	141	user-009@example.invalid	2023-04-05 15:35:02.274-05	\N	\N	\N	\N	\N	\N	f	t
61	78	user-009@example.invalid	2023-03-27 09:17:28.464-05	\N	\N	\N	\N	\N	\N	t	t
60	72	user-009@example.invalid	2023-03-27 09:17:12.669-05	\N	\N	\N	\N	\N	\N	t	t
59	117	user-009@example.invalid	2023-03-27 09:16:11.885-05	\N	\N	\N	\N	\N	\N	t	t
23	86	user-009@example.invalid	2022-12-21 09:00:46.748-05	\N	\N	\N	\N	\N	\N	t	t
81	167	user-009@example.invalid	2025-03-25 11:35:11.443781-05	\N	\N	\N	\N	\N	\N	t	t
80	168	user-009@example.invalid	2025-03-25 11:33:00.262071-05	\N	\N	\N	\N	\N	\N	t	t
24	92	user-009@example.invalid	2022-12-21 09:05:19.532-05	\N	\N	\N	\N	\N	\N	t	t
83	170	user-019@example.invalid	2025-07-20 04:49:23.299306-05	\N	\N	\N	\N	\N	\N	t	t
98	219	user-192@example.invalid	2026-04-06 04:52:40.798489-05	\N	\N	\N	\N	\N	\N	t	t
91	219	user-192@example.invalid	2026-01-29 05:19:48.680926-05	\N	\N	\N	\N	\N	\N	f	t
73	159	user-192@example.invalid	2024-11-06 06:58:01.544638-05	\N	\N	\N	\N	\N	\N	f	t
72	160	user-192@example.invalid	2024-11-06 06:26:23.896834-05	\N	\N	\N	\N	\N	\N	f	t
95	211	user-192@example.invalid	2026-02-11 12:09:01.978535-05	\N	\N	\N	\N	\N	\N	f	t
\.


--
-- Data for Name: TransformationProcess; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."TransformationProcess" (id, id_transformation, id_language, brief_description, developed_technologies, products_or_services, industrial_applications, associated_pollutants, patents_associated, licenses_emitted, free_access) FROM stdin;
2	17	1	In this research, banana peels were dried, ground into fine powder to pass through a 1 mm screen, and then hydrolyzed using 60% concentrated H2SO4 at 50°C. Bioethanol was produced by anaerobic fermentation of the hydrolysate using Saccharomyces cerevisiae.	{"Banana waste hydrolysis"}	{etanol,bioetanol}	{fuel}	{"waste water","black liquour"}	no	idk	yes
3	17	2	En esta investigación, las cáscaras de plátano se secaron, se molieron hasta convertirlas en polvo fino para pasarlas por un tamiz de 1 mm y, a continuación, se hidrolizaron con H2SO4 concentrado al 60% a 50 °C. El bioetanol se produjo mediante fermentación anaeróbica del hidrolizado con Saccharomyces cerevisiae.	{"Hidrólisis de residuos de banano"}	{etanol,bioetanol}	{combustible}	{"aguas residuales","licor negro"}	no	idk	yes
4	17	3	Nesta pesquisa, as cascas de banana foram secas, moídas em pó fino para passar por uma tela de 1 mm e depois hidrolisadas usando 60% de H2SO4 concentrado a 50° C. O bioetanol foi produzido pela fermentação anaeróbica do hidrolisado usando Saccharomyces cerevisiae.	{"Hidrólise de resíduos de banana"}	{etanol,bioetanol}	{combustível}	{"águas residuais","licor preto"}	no	idk	yes
8	86	1	Thermochemical conversion via hydrothermal carbonization, which means biomass is reacted in aqueous media. The aim is to upgrade the energy density of biomass (sawdust in this case).	{"Hydrothermal carbonization",Pyrolysis,"Anaerobic digestion"}	{"Hydrochar pellets"}	{"Boiler operation",Gasification,Pyrolysis}	{"Ash content","nitrogen content"}	idk	idk	yes
9	86	2	Conversión termoquímica mediante carbonización hidrotérmica, lo que significa que la biomasa reacciona en medios acuosos. El objetivo es mejorar la densidad energética de la biomasa (serrín en este caso).	{"Carbonización hidrotermal",Pirólisis,"Digestión anaerobia"}	{"Pellets de hidrocarburos"}	{"Funcionamiento de la caldera",Gasificación,Pirólisis}	{"Contenido de cenizas","contenido de nitrógeno"}	idk	idk	yes
10	86	3	Conversão termoquímica via carbonização hidrotérmica, o que significa que a biomassa reage em meio aquoso. O objetivo é melhorar a densidade energética da biomassa (neste caso, serragem).	{"Carbonização hidrotermal",Pirólise,"Digestão anaeróbica"}	{"Pellets de hidrocarboneto"}	{"Operação da caldeira",Gaseificação,Pirólise}	{"Teor de cinzas","teor de nitrogênio"}	idk	idk	yes
11	92	1	Natural colorant was extracted with 2 different solvents: 70% ethanol (EtOH) and glycerol: sodium acetate (3:1) (Gly: NaOAc) (The last one is a Natural Deep Eutectic solvents considered as "green" - NADES). The approximate average yields obtained were between 13- 19% with EtOH and between 84.2-88.6% with Gly: NaOAc.	{"Dye extraction with ethanol and  natural deep eutectic solvents (NADESs)"}	{"Production of a natural dye"}	{"Food industry",Pharmaceutics,Nutraceutical,Cosmetic,Textile,Bioplastics,"Paper and cardboard",Packaging,Inks}	{N/A}	no	no	yes
12	92	2	El colorante natural se extrajo con 2 disolventes diferentes: etanol al 70% (EtOH) y glicerol: acetato de sodio (3:1) (Gly: NaOAc) (el último es un disolvente natural de eutéctica profunda considerado «verde», NADES). Los rendimientos promedio aproximados obtenidos estuvieron entre el 13 y el 19% con EtOH y entre el 84,2 y el 88,6% con Gly: NaOAc.	{"Extracción de colorantes con etanol y disolventes eutécticos profundos naturales (NADess)"}	{"Producción de un tinte natural"}	{"Industria alimentaria",Farmacéutica,Nutracéutico,Cosmético,Textil,Bioplásticos,"Papel y cartón",Empaque,Tintas}	{N/A}	no	no	yes
13	92	3	O corante natural foi extraído com 2 solventes diferentes: 70% de etanol (EtOH) e glicerol: acetato de sódio (3:1) (Gly: NaOAc) (O último é um solvente natural de eutética profunda considerado “verde” - NADES). Os rendimentos médios aproximados obtidos foram entre 13 e 19% com EtOH e entre 84,2-88,6% com Gly: NaOAc.	{"Extração de corante com etanol e solventes eutéticos profundos naturais (NADess)"}	{"Produção de um corante natural"}	{"Indústria alimentícia",Farmacêutica,Nutracêutico,Cosmético,Têxtil,Bioplásticos,"Papel e papelão",Embalagem,Tintas}	{N/A}	no	no	yes
14	36	1	Moringa husk has been used as an adsorbent for batch processes and in filtration processes. It constitutes a green alternative for sustainable water purification in pristine and activated forms.	{"water filtration","lead adsorption"}	{"moringa husk filters","moringa husk adsorbent"}	{"Drinking water treatment","industrial water treatment","wastewater treatment"}	{No}	yes	idk	idk
15	36	2	La cáscara de moringa se ha utilizado como adsorbente para procesos por lotes y en procesos de filtración. Constituye una alternativa ecológica para la purificación sostenible del agua en formas prístinas y activadas.	{"filtración de agua","adsorción de plomo"}	{"filtros de cáscara de moringa","adsorbente de cáscara de moringa"}	{"Tratamiento de agua potable","tratamiento de aguas industriales","tratamiento de aguas residuales"}	{No}	yes	idk	idk
16	36	3	A casca de moringa tem sido usada como adsorvente para processos em lote e em processos de filtração. Ela constitui uma alternativa verde para a purificação sustentável da água em formas puras e ativadas.	{"filtração de água","adsorção de chumbo"}	{"filtros de casca de moringa","adsorvente de casca de moringa"}	{"Tratamento de água potável","tratamento de água industrial","tratamento de águas residuais"}	{Não}	yes	idk	idk
18	117	1	The cellulose extraction process involves preparing the sample, grinding, and separating components using organic solvents. An acid and base bath removes contaminants and chlorine bleaching increases purity. Lyophilization removes moisture, producing pure cellulose powder.	{grinding,"organic solvent","acid and base hydrolysis",lyophilization,bleaching}	{"Cellulose fibers"}	{biocomposites,"food additives",paper,packaging,"wound dressing",immunostimulants}	{"chlorinated organic compounds","residual solvents"}	yes	idk	no
19	117	2	El proceso de extracción de celulosa implica preparar la muestra, moler y separar los componentes con disolventes orgánicos. Un baño de ácido y base elimina los contaminantes y el blanqueo con cloro aumenta la pureza. La liofilización elimina la humedad y produce polvo de celulosa pura.	{molienda,"disolvente orgánico","hidrólisis de ácidos y bases",liofilización,blanqueamiento}	{"Fibras de celulosa"}	{biocompuestos,"aditivos alimentarios",papel,empaquetado,"apósito para heridas",inmunoestimulantes}	{"compuestos orgánicos clorados","disolventes residuales"}	yes	idk	no
20	117	3	O processo de extração de celulose envolve a preparação da amostra, a moagem e a separação dos componentes usando solventes orgânicos. Um banho de ácido e base remove contaminantes e o branqueamento com cloro aumenta a pureza. A liofilização remove a umidade, produzindo pó puro de celulose.	{moagem,"solvente orgânico","hidrólise ácida e base",liofilização,branqueamento}	{"Fibras de celulose"}	{biocompósitos,"aditivos alimentares",papel,"fazendo às malas","curativo para feridas",imunoestimulantes}	{"compostos orgânicos clorados","solventes residuais"}	yes	idk	no
21	72	1	Biomass (coffee husks) chemical oxidation process for producing formic acid and acetic acid	{"catalytic oxidation using heteropolyacid catalyst and oxygen"}	{"formic acid","acetic acid"}	{silage,"animal feed",LOHC,"textile industry","rubber industry"}	{"p-toluene sulfonic acid",hexanol,trichloroethylene,heteropolyacid}	yes	idk	idk
22	72	2	Proceso de oxidación química de biomasa (cáscaras de café) para producir ácido fórmico y ácido acético	{"oxidación catalítica utilizando catalizador de heteropoliácidos y oxígeno"}	{"ácido fórmico","ácido acético"}	{ensilaje,"pienso para animales",LOHC,"industria textil","industria del caucho"}	{"ácido p-toluenosulfónico",hexanol,tricloroetileno,heteropoliácido}	yes	idk	idk
23	72	3	Processo de oxidação química de biomassa (cascas de café) para produção de ácido fórmico e ácido acético	{"oxidação catalítica usando catalisador heteropoliácido e oxigênio"}	{"ácido fórmico","ácido acético"}	{ensilagem,"ração animal",LAGO,"indústria têxtil","indústria da borracha"}	{"ácido p-tolueno sulfônico",hexanol,tricloroetileno,heteropoliácido}	yes	idk	idk
24	78	1	Biomass oxidation into formic and acetic acids via homogeneous catalysis	{"Selective catalytic oxidation","\\"OxFA\\" process"}	{"Formic acid","acetic acid"}	{"intermediate in chemical industry","hydrogen carrier"}	{"p-toluene sulfonic acid",hexanol}	yes	idk	idk
25	78	2	Oxidación de biomasa en ácidos fórmico y acético mediante catálisis homogénea	{"Oxidación catalítica selectiva","Proceso «OxFa»"}	{"Ácido fórmico","ácido acético"}	{"intermedio en la industria química","transportador de hidrógeno"}	{"ácido p-toluenosulfónico",hexanol}	yes	idk	idk
26	78	3	Oxidação de biomassa em ácidos fórmico e acético via catálise homogênea	{"Oxidação catalítica seletiva","Processo “OxFa”"}	{"Ácido fórmico","ácido acético"}	{"intermediário na indústria química","transportador de hidrogênio"}	{"ácido p-tolueno sulfônico",hexanol}	yes	idk	idk
27	141	1	Shred leaves and weigh\nAdd 4% NaOH in a 1:10 ratio and heat around 80°C for 2h.\nStrain, rinse with water and repeat.\nNeutralize liquor with HCl. Steam can operate boilers. Residue can be used for fertilizer.\nAdd 1.7% bleach (dilute bleach 1:1) for 1h. Strain and repeat.\nAdd 5% hydrogen peroxide. \nSieve, rinse with water, blend, dry at 80°C.	{"Valorization using alkali"}	{Paper}	{Packaging}	{Waxes,lignin}	no	no	idk
28	141	2	Triture las hojas y pese\nAñadir NaOH al 4% en una proporción de 1:10 y calentar alrededor de 80 °C durante 2 h.\nColar, enjuagar con agua y repetir.\nNeutralice el licor con HCl. El vapor puede hacer funcionar las calderas. El residuo se puede utilizar como fertilizante.\nAñadir lejía al 1,7% (lejía diluida 1:1) durante 1 h. Cuela y repite.\nAñadir peróxido de hidrógeno al 5%. \nTamizar, enjuagar con agua, mezclar y secar a 80 °C.	{"Valorización mediante álcali"}	{Papel}	{Empaque}	{Ceras,lignina}	no	no	idk
29	141	3	Rasgue as folhas e pese\nAdicione 4% de NaOH em uma proporção de 1:10 e aqueça em torno de 80°C por 2h.\nCoe, enxágue com água e repita.\nNeutralize o licor com HCl. O vapor pode operar caldeiras. O resíduo pode ser usado como fertilizante.\nAdicione 1,7% de alvejante (lixívia diluída 1:1) por 1h. Coe e repita.\nAdicione 5% de peróxido de hidrogênio. \nPeneire, enxágue com água, misture e seque a 80°C.	{"Valorização usando álcali"}	{Papel}	{Embalagem}	{Ceras,lignina}	no	no	idk
33	162	1	Eucalyptus leaf extracts are evaluated as antimicrobial agents against Vibrio spp., a common bacteria that is affecting the shrimp aquaculture industry.	{"Eco-alternative treatments for shrimp industry through Eucalyptus and Guava extracts for a sustainable economyhttps://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126"}	{"Antibacterial extracts against Vibrio parahaemolyticus and V. cholerae biofilms from shrimp industry"}	{Aromatherapy,"natural extracts to reduce the use of conventional antibiotics with negative impact on the environment."}	{"Some toxicological test of shrimp are necessary to evaluate before the use of eucalyptus extracts"}	no	no	idk
34	162	2	Los extractos de hojas de eucalipto se evalúan como agentes antimicrobianos contra Vibrio spp., una bacteria común que afecta a la industria de la acuicultura del camarón.	{"Tratamientos eco-alternativos para la industria del camarón a través de extractos de eucalipto y guayaba para una economía sostenible https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126"}	{"Extractos antibacterianos contra las biopelículas de Vibrio parahaemolyticus y V. cholerae de la industria camaronera"}	{Aromaterapia,"extractos naturales para reducir el uso de antibióticos convencionales con un impacto negativo en el medio ambiente."}	{"Es necesario evaluar algunas pruebas toxicológicas del camarón antes del uso de extractos de eucalipto."}	no	no	idk
35	162	3	Extratos de folhas de eucalipto são avaliados como agentes antimicrobianos contra Vibrio spp., uma bactéria comum que está afetando a indústria de aquicultura de camarão.	{"Tratamentos ecológicos alternativos para a indústria de camarão por meio de extratos de eucalipto e goiaba para uma economia sustentável https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126"}	{"Extratos antibacterianos contra biofilmes de Vibrio parahaemolyticus e V. cholerae da indústria de camarão"}	{Aromaterapia,"extratos naturais para reduzir o uso de antibióticos convencionais com impacto negativo no meio ambiente."}	{"Alguns testes toxicológicos de camarão são necessários para avaliar antes do uso de extratos de eucalipto."}	no	no	idk
36	161	1	Ground CPH was Soxhlet extracted (extractive-free), followed by oxalic acid hydrolysis, diluted alkaline hydrolysis, and bleaching pre-treatments to producing microfibrillated cellulose (MFC). A Response Surface Methodology was used to optimize the hydrolysis reaction (between 110 and 125 ◦C, 30–90 min at 5–10% (w/v) oxalic acid concentration).	{"Mild acid hydrolysis usig an organic acid","and steam explosion treatment"}	{"Microfibrillated cellulose"}	{Biomedical,bioplastics,"packing and packaging","3D printing","flexible electronics","automotive parts and pieces","construction applications"}	{"Traces of hemicelluloses and lignins"}	yes	no	idk
37	161	2	El CPH molido se extrajo con Soxhlet (sin extractivos), seguido de hidrólisis con ácido oxálico, hidrólisis alcalina diluida y pretratamientos de blanqueo para producir celulosa microfibrilada (MFC). Se utilizó una metodología de superficie de respuesta para optimizar la reacción de hidrólisis (entre 110 y 125 °C, 30 a 90 minutos a una concentración de ácido oxálico del 5 al 10% (p/v)).	{"Hidrólisis ácida suave usando un ácido orgánico","y tratamiento de explosión de vapor"}	{"Celulosa microfibrilada"}	{Biomédico,bioplásticos,"embalaje y embalaje","Impresión 3D","electrónica flexible","piezas y piezas automotrices","aplicaciones de construcción"}	{"Trazas de hemicelulosas y ligninas"}	yes	no	idk
38	161	3	O CPH moído foi extraído com Soxhlet (sem extrativos), seguido por hidrólise de ácido oxálico, hidrólise alcalina diluída e pré-tratamentos de branqueamento para produzir celulose microfibrilada (MFC). Uma metodologia de superfície de resposta foi usada para otimizar a reação de hidrólise (entre 110 e 125 ◦ C, 30—90 min na concentração de ácido oxálico de 5— 10% (p/v)).	{"Hidrólise ácida leve usando um ácido orgânico","e tratamento de explosão a vapor"}	{"Celulose microfibrilada"}	{Biomédico,bioplásticos,"embalagem e empacotamento","Impressão 3D","eletrônica flexível","peças e peças automotivas","aplicações de construção"}	{"Traços de hemiceluloses e ligninas"}	yes	no	idk
39	160	1	Additive for poultry feed. These are sun-dried, ground into powder, and mixed with standard feed ingredients (wheat bran, middling, meat/bone meal, molasses, proteins, minerals). Optimal results achieved with 13% banana peel powder in total feed mix, replacing 25% of corn content while maintaining chicken weight gain and egg production.	{"Banana Peel Feed Substitution","Banana Peel Feed Replacement","Feed Substitution","Feed Replacement","Banana Peel Pulverization"}	{"Feed Substitute","Feed Replacement","Banana Peel Feed Substitute","Banana Peel Feed Replacement","Banana Peel Powder"}	{veterinary,"Banana Peel Feed Conversion","poultry feed"}	{"cross contamination",pesticides,fungicides,"non proper drying","microbial growth"}	idk	idk	yes
40	160	2	Aditivo para piensos avícolas. Se secan al sol, se muelen hasta convertirlos en polvo y se mezclan con ingredientes alimentarios estándar (salvado de trigo, harina de carne o huesos, melaza, proteínas y minerales). Se obtienen resultados óptimos con un 13% de cáscara de plátano en polvo en la mezcla total del pienso, lo que reemplaza el 25% del contenido de maíz y, al mismo tiempo, mantiene el aumento de peso de las gallinas y la producción de huevos.	{"Sustitución de piensos con cáscara","Reemplazo de pienso con cáscara de plátano","Sustitución alimentaria","Reemplazo de piensos","Pulverización de cáscara de plátano"}	{"sustituto de pienso","Reemplazo de piensos","Sustituto alimenticio de cáscara de plátano","Reemplazo de pienso con cáscara de plátano","Polvo de cáscara de plátano"}	{veterinario,"Conversión de piensos con cáscara de plátano","piensos para aves"}	{"contaminación cruzada",pesticidas,fungicidas,"secado inadecuado","crecimiento microbiano"}	idk	idk	yes
41	160	3	Aditivo para ração de aves. Estes são secos ao sol, moídos em pó e misturados com ingredientes alimentares padrão (farelo de trigo, farinha de carne e ossos, melaço, proteínas, minerais). Resultados ideais alcançados com 13% de pó de casca de banana na mistura total de ração, substituindo 25% do conteúdo de milho e mantendo o ganho de peso da galinha e a produção de ovos.	{"Substituição de ração com casca de banana","Substituição de ração para cascas","Substituição de ração","Substituição de alimentação","Pulverização de casca de banana"}	{"Substituto de alimentação","Substituição de alimentação","Substituto alimentar de casca de banana","Substituição de ração para cascas","Pó de casca de banana"}	{veterinária,"Conversão alimentar de casca de banana","ração para aves"}	{"contaminação cruzada",pesticidas,fungicidas,"secagem não adequada","crescimento microbiano"}	idk	idk	yes
42	159	1	Synsepalum dulcificum has gained interest in the cosmeceutical industry for its potential applications in skincare and cosmeceutical products. Miracle Fruit Seed Oil, rich in palmitic acid, exhibits excellent hair conditioning properties preventing breakage and damage. A non-toxic, environmenal supercritical extraction process is used.	{"Supercritical CO2 Extraction Process of Seed Oil"}	{"Miracle Fruit Seed Oil"}	{Cosmeceuticals,"skincare products"}	{No}	yes	idk	yes
43	159	2	Synsepalum dulcificum ha despertado interés en la industria cosmecéutica por sus posibles aplicaciones en productos cosmecéuticos y para el cuidado de la piel. El aceite de semillas Miracle Fruit, rico en ácido palmítico, presenta excelentes propiedades acondicionadoras para el cabello, evitando que se rompa y dañe. Se utiliza un proceso de extracción supercrítico no tóxico y ecológico.	{"Proceso de extracción de aceite de semillas con CO2 supercrítico"}	{"Aceite de semillas de Miracle Fruit"}	{Cosmecéuticos,"productos para el cuidado de la piel"}	{No}	yes	idk	yes
44	159	3	Synsepalum dulcificum ganhou interesse na indústria cosmecêutica por suas aplicações potenciais em produtos para a pele e cosmecêuticos. O óleo de semente de frutas milagrosas, rico em ácido palmítico, apresenta excelentes propriedades de condicionamento capilar, evitando quebras e danos. Um processo de extração supercrítica ambiental não tóxico é usado.	{"Processo de extração de CO2 supercrítico do óleo de semente"}	{"Óleo de semente de frutas milagrosas"}	{Cosmecêuticos,"produtos para a pele"}	{Não}	yes	idk	yes
45	168	1	The process developed by Neofibers is based on the extraction of the Chelyocarpus Ulei leaf bud to transform it into fibers. These fibers are then treated and blended with cotton for the production of sustainable yarns and fabrics. The process uses both conventional and novel production textile processes to make it possible.	{"The process begins with the harvesting and selection of the Chelyocarpus Ulei leaf bud followed by the manual extraction of its fibers","These fibers are treated to improve their quality and strength","They are blended with cotton for the production of yarns which are subsequently transformed into sustainable and biodegradable fabrics."}	{"Ecological yarns and fabrics from natural Bomnonaje fibers."}	{"Textile industry (sustainable fashion and ecological textiles)","Development of biodegradable fabrics to replace synthetic materials."}	{"The presence of contaminants in the biomass such as pesticides or heavy metals can affect the quality of the fibers obtained","In addition exposure to excessive moisture or microorganisms can degrade the raw material prior to processing."}	no	idk	yes
46	168	2	El proceso desarrollado por Neofibers se basa en la extracción de la yema foliar del Chelyocarpus Ulei para transformarla en fibras. Luego, estas fibras se tratan y mezclan con algodón para la producción de hilos y tejidos sostenibles. El proceso utiliza procesos textiles de producción tanto convencionales como novedosos para hacerlo posible.	{"El proceso comienza con la recolección y selección de la yema foliar del Chelyocarpus Ulei, seguida de la extracción manual de sus fibras.","Estas fibras se tratan para mejorar su calidad y resistencia","Se mezclan con algodón para la producción de hilos que posteriormente se transforman en tejidos sostenibles y biodegradables."}	{"Hilos y tejidos ecológicos a partir de fibras naturales de bomnonaje."}	{"Industria textil (moda sostenible y textiles ecológicos)","Desarrollo de tejidos biodegradables para reemplazar materiales sintéticos."}	{"La presencia de contaminantes en la biomasa, como pesticidas o metales pesados, puede afectar a la calidad de las fibras obtenidas.","Además, la exposición a una humedad excesiva o a microorganismos puede degradar la materia prima antes del procesamiento."}	no	idk	yes
47	168	3	O processo desenvolvido pela Neofibers é baseado na extração do broto foliar de Chelyocarpus Ulei para transformá-lo em fibras. Essas fibras são então tratadas e misturadas com algodão para a produção de fios e tecidos sustentáveis. O processo usa processos têxteis de produção convencionais e inovadores para tornar isso possível.	{"O processo começa com a colheita e seleção do broto foliar de Chelyocarpus Ulei, seguido pela extração manual de suas fibras.","Essas fibras são tratadas para melhorar sua qualidade e resistência","Eles são misturados com algodão para a produção de fios que são posteriormente transformados em tecidos sustentáveis e biodegradáveis."}	{"Fios e tecidos ecológicos feitos de fibras naturais de Bomnonaje."}	{"Indústria têxtil (moda sustentável e têxteis ecológicos)","Desenvolvimento de tecidos biodegradáveis para substituir materiais sintéticos."}	{"A presença de contaminantes na biomassa, como pesticidas ou metais pesados, pode afetar a qualidade das fibras obtidas.","Além disso, a exposição a umidade excessiva ou microorganismos pode degradar a matéria-prima antes do processamento."}	no	idk	yes
54	170	1	Integrated processes for sacha inchi and Andean lupin to obtain protein concentrates: cleaning, dehulling, oil extraction, removal of antinutrients (saponins/alkaloids), concentration, drying, milling, and analysis. Optimized for efficiency, scalability, and use in functional foods.	{Yes}	{"High protein lupin flour","Sacha inchi protein concentrate","Plant based protein powders","Nutritional supplements","Functional food ingredients","Protein enriched beverages","Gluten free baking mixes","Vegan protein formulations"}	{"Dietary supplements","Functional foods","Protein-enriched beverages","Nutrition bars",Snacks,"Pharmaceutical products",Nutraceuticals,"Sustainable food formulations","Health and wellness products"}	{Yes}	no	no	no
48	167	1	The process developed by Neofibers is based on the extraction of the Astrocaryum Chambira leaf bud to transform it into fibers. These fibers are then treated and blended with cotton for the production of sustainable yarns and fabrics. The process uses both conventional and novel production textile processes to make it possible.	{"The process begins with the harvesting and selection of the Astrocaryum Chambira leaf bud","followed by the manual extraction of its fibers. These fibers are treated to improve their quality and strength. They are blended with cotton for the production of yarns","which are subsequently transformed into sustainable and biodegradable fabrics."}	{"Ecological yarns and fabrics from natural Chambira fibers."}	{"Textile industry (sustainable fashion and ecological textiles)","Development of biodegradable fabrics to replace synthetic materials."}	{"Yes the presence of contaminants in the biomass such as pesticides or heavy metals can affect the quality of the fibers obtained","In addition exposure to excessive moisture or microorganisms can degrade the raw material prior to processing."}	no	idk	yes
56	170	3	Processos integrados de sacha inchi e tremoço andino para obter concentrados de proteína: limpeza, descasque, extração de óleo, remoção de antinutrientes (saponinas/alcalóides), concentração, secagem, moagem e análise. Otimizado para eficiência, escalabilidade e uso em alimentos funcionais.	{sim}	{"Farinha de tremoço com alto teor de proteína","Concentrado de proteína Sacha inchi","Proteína em pó à base de plantas","Suplementos nutricionais","Ingredientes alimentares funcionais","Bebidas enriquecidas com proteínas","Misturas para assar sem glúten","Formulações de proteína vegana"}	{"Suplementos alimentares","Alimentos funcionais","Bebidas enriquecidas com proteínas","Barras de nutrição",Lanches,"Produtos farmacêuticos",Nutracêuticos,"Formulações alimentares sustentáveis","Produtos de saúde e bem-estar"}	{sim}	no	no	no
49	167	2	El proceso desarrollado por Neofibers se basa en la extracción de la yema foliar de Astrocaryum Chambira para transformarla en fibras. Luego, estas fibras se tratan y mezclan con algodón para la producción de hilos y tejidos sostenibles. El proceso utiliza procesos textiles de producción tanto convencionales como novedosos para hacerlo posible.	{"El proceso comienza con la recolección y selección de la yema foliar de Astrocaryum Chambira.","seguida de la extracción manual de sus fibras. Estas fibras se tratan para mejorar su calidad y resistencia. Se mezclan con algodón para la producción de hilos","que posteriormente se transforman en tejidos sostenibles y biodegradables."}	{"Hilos y tejidos ecológicos a partir de fibras naturales de Chambira."}	{"Industria textil (moda sostenible y textiles ecológicos)","Desarrollo de tejidos biodegradables para reemplazar materiales sintéticos."}	{"Sí, la presencia de contaminantes en la biomasa, como pesticidas o metales pesados, puede afectar a la calidad de las fibras obtenidas.","Además, la exposición a una humedad excesiva o a microorganismos puede degradar la materia prima antes del procesamiento."}	no	idk	yes
50	167	3	O processo desenvolvido pela Neofibers é baseado na extração do broto foliar de Astrocaryum Chambira para transformá-lo em fibras. Essas fibras são então tratadas e misturadas com algodão para a produção de fios e tecidos sustentáveis. O processo usa processos têxteis de produção convencionais e inovadores para tornar isso possível.	{"O processo começa com a colheita e seleção do broto foliar de Astrocaryum Chambira","seguido pela extração manual de suas fibras. Essas fibras são tratadas para melhorar sua qualidade e resistência. Eles são misturados com algodão para a produção de fios","que são posteriormente transformados em tecidos sustentáveis e biodegradáveis."}	{"Fios e tecidos ecológicos feitos de fibras naturais de Chambira."}	{"Indústria têxtil (moda sustentável e têxteis ecológicos)","Desenvolvimento de tecidos biodegradáveis para substituir materiais sintéticos."}	{"Sim, a presença de contaminantes na biomassa, como pesticidas ou metais pesados, pode afetar a qualidade das fibras obtidas.","Além disso, a exposição a umidade excessiva ou microorganismos pode degradar a matéria-prima antes do processamento."}	no	idk	yes
51	166	1	The process developed by Neofibers is based on the extraction of the Mauritia flexuosa (Aguaje) leaf bud to transform it into fibers. These fibers are blended with cotton to produce sustainable yarns and fabrics. The process uses both conventional and novel production textile processes to make it possible.	{"The process begins with the harvesting and selection of the Mauritia flexuosa leaf bud","followed by the manual extraction of its fibers. These fibers are treated to improve their quality and strength. They are then blended with cotton for the production of yarns","which are subsequently transformed into sustainable and biodegradable fabrics."}	{"Ecological yarns and fabrics from natural aguaje fibers."}	{"Textile industry (sustainable fashion and ecological textiles)","Development of biodegradable fabrics to replace synthetic materials."}	{Yes,"the presence of contaminants in the biomass","such as pesticides or heavy metals","can affect the quality of the fibers obtained. In addition","exposure to excessive moisture or microorganisms can degrade the raw material prior to processing."}	no	idk	yes
52	166	2	El proceso desarrollado por Neofibers se basa en la extracción de la yema foliar de Mauritia flexuosa (Aguaje) para transformarla en fibras. Estas fibras se mezclan con algodón para producir hilos y tejidos sostenibles. El proceso utiliza procesos textiles de producción convencionales y novedosos para hacerlo posible.	{"El proceso comienza con la recolección y selección de la yema foliar de Mauritia flexuosa.","seguida de la extracción manual de sus fibras. Estas fibras se tratan para mejorar su calidad y resistencia. Luego se mezclan con algodón para la producción de hilos","que posteriormente se transforman en tejidos sostenibles y biodegradables."}	{"Hilos y tejidos ecológicos a partir de fibras naturales de aguaje."}	{"Industria textil (moda sostenible y textiles ecológicos)","Desarrollo de tejidos biodegradables para reemplazar materiales sintéticos."}	{Sí,"la presencia de contaminantes en la biomasa","como pesticidas o metales pesados","puede afectar a la calidad de las fibras obtenidas. Además","la exposición a una humedad excesiva o a microorganismos puede degradar la materia prima antes del procesamiento."}	no	idk	yes
53	166	3	O processo desenvolvido pela Neofibers é baseado na extração do broto foliar de Mauritia flexuosa (Aguaje) para transformá-lo em fibras. Essas fibras são misturadas com algodão para produzir fios e tecidos sustentáveis. O processo usa processos têxteis de produção convencionais e inovadores para tornar isso possível.	{"O processo começa com a colheita e seleção do broto foliar de Mauritia flexuosa","seguido pela extração manual de suas fibras. Essas fibras são tratadas para melhorar sua qualidade e resistência. Eles são então misturados com algodão para a produção de fios","que são posteriormente transformados em tecidos sustentáveis e biodegradáveis."}	{"Fios e tecidos ecológicos feitos de fibras naturais de aguaje."}	{"Indústria têxtil (moda sustentável e têxteis ecológicos)","Desenvolvimento de tecidos biodegradáveis para substituir materiais sintéticos."}	{sim,"a presença de contaminantes na biomassa","como pesticidas ou metais pesados","pode afetar a qualidade das fibras obtidas. Além disso","a exposição a umidade excessiva ou microorganismos pode degradar a matéria-prima antes do processamento."}	no	idk	yes
55	170	2	Procesos integrados para el sacha inchi y el altramuz andino para obtener concentrados de proteínas: limpieza, descascarado, extracción de aceite, eliminación de antinutrientes (saponinas/alcaloides), concentración, secado, molienda y análisis. Optimizado para la eficiencia, la escalabilidad y el uso en alimentos funcionales.	{Sí}	{"Harina de altramuz alta en proteínas","Concentrado de proteína de sacha inchi","Proteínas en polvo de origen vegetal","Suplementos nutricionales","Ingredientes alimentarios funcionales","Bebidas enriquecidas con proteínas","Mezclas para hornear sin gluten","Formulaciones proteicas veganas"}	{"Suplementos dietéticos","Alimentos funcionales","Bebidas enriquecidas con proteínas","Barritas nutritivas",Aperitivos,"Productos farmacéuticos",Nutracéuticos,"Formulaciones alimentarias sostenibles","Productos de salud y bienestar"}	{Sí}	no	no	no
57	220	1	The quinoa-açai beverage and powder innovation, is its the transformation. Through a patented-pending enzymatic process, native enzymes stabilize the liquid, preserving nutrients before it becomes an instantly soluble powder. This unique method ensures maximum bioavailability, setting it apart from all existing processes	{"Enzymatic process of transformation"}	{"quinoa-açai beverage","quinoa-açai powder"}	{"food industries","health related super food"}	{"Due to its nutritive nature the liquid product must be conservated in special containers."}	yes	no	no
58	220	2	La innovación en bebidas y polvos de quinoa y açai es su transformación. Mediante un proceso enzimático pendiente de patente, las enzimas nativas estabilizan el líquido y preservan los nutrientes antes de que se convierta en un polvo soluble al instante. Este método único garantiza la máxima biodisponibilidad y lo diferencia de todos los procesos existentes	{"Proceso enzimático de transformación"}	{"bebida de quinoa y açai","quinoa-açai en polvo"}	{"industrias alimentarias","superalimento relacionado con la salud"}	{"Debido a su naturaleza nutritiva, el producto líquido debe conservarse en recipientes especiales."}	yes	no	no
59	220	3	A inovação em bebidas e pó de quinoa e açaí é sua transformação. Por meio de um processo enzimático patenteado e pendente, as enzimas nativas estabilizam o líquido, preservando os nutrientes antes que ele se torne um pó instantaneamente solúvel. Esse método exclusivo garante a máxima biodisponibilidade, diferenciando-o de todos os processos existentes	{"Processo enzimático de transformação"}	{"bebida de quinoa-açaí","pó de quinoa-açaí"}	{"indústrias alimentícias","superalimento relacionado à saúde"}	{"Devido à sua natureza nutritiva, o produto líquido deve ser conservado em recipientes especiais."}	yes	no	no
60	219	1	STARI YAQUA transforms wastewater using a filter based on palm waste, bacteria, fungi, Hermetia illucens larvae and earthworms, which retains larger solids and oils and fats. The second herbal filter retains smaller solids, obtaining clean water, fertilizer and an alternative source of protein.	{"Wastewater enters the patented STARI YAQUA filter system","larger solids and concentrations of oils and fats are retained in the first biosorbent filter for palm waste. The second herbal filter","retains smaller solids through roots","micro and nanopores of the filter. In this way","obtaining clean water suitable for irrigation from agricultural plantations","fertilizer to fertilize plantations and biomass for larvae and worms for the production of balanced food."}	{"Clean water","organic fertilizer and alternative protein source"}	{"Irrigation of agricultural plantations (oil palm)",cocoa,coffee,"among others)","Organic fertilizer for agricultural plantations","preparation of balanced food for fish",fowls,Pigs,Cattle,"among others)."}	{"Contaminants that can affect the biological treatment process are heavy metals such as lead and chromium. Likewise","the presence of zinc","copper and iron would affect wastewater pumping equipment (electric pumps). After going through the filters","heavy metals are retained and discharge levels do not exceed permitted limits."}	yes	no	no
61	219	2	STARI YAQUA transforma las aguas residuales mediante un filtro a base de residuos de palma, bacterias, hongos, larvas Hermetia illucens y lombrices de tierra, que retiene los sólidos de mayor tamaño y aceites y grasas. El segundo filtro de herbáceas retiene los sólidos de menor tamaño, obteniendo agua limpia, abono y fuente de proteína alternativa.	{"Las aguas residuales ingresan al sistema de filtros patentado STARI YAQUA","en el primer filtro de biosorbente de residuos de palma retienen los sólidos de mayor tamaño y las concentraciones de aceites y grasas. El segundo filtro de  herbáceas","retiene los sólidos de menor tamaño a través de raíces","micro y nanoporos del filtro. De esta manera","obteniendo agua limpia apta para regadío de plantaciones agrícolas","abono para fertilizar las plantaciones y biomasa de larvas y lombrices para la elaboración de  alimento balanceado."}	{"Agua limpia","abono orgánico y fuente de proteína alternativa"}	{"Regadío de plantaciones agrícolas (palma aceitera",cacao,café,"entre otros)","Fertilizante orgánico para plantaciones agrícolas","elaboración de alimento balanceado para peces",aves,porcinos,vacunos,"entre otros)."}	{"Los contaminantes que pueden afectar el proceso biológico del tratamiento son metales pesados como plomo y cromo. Asimismo","la presencia de zinc","cobre y hierro afectarían a los equipos de impulsión del agua residual (electrobombas). Posterior al pasar por los filtros","quedan retenidos los metales pesados y los niveles de descarga no superan los límites permitidos."}	yes	no	no
62	219	3	O STARI YAQUA transforma águas residuais usando um filtro baseado em resíduos de palma, bactérias, fungos, larvas de Hermetia illucens e minhocas, que retém sólidos, óleos e gorduras maiores. O segundo filtro de ervas retém sólidos menores, obtendo água limpa, fertilizante e uma fonte alternativa de proteína.	{"As águas residuais entram no sistema de filtro patenteado STARI YAQUA","sólidos maiores e concentrações de óleos e gorduras são retidos no primeiro filtro biossorvente para resíduos de palma. O segundo filtro de ervas","retém sólidos menores através das raízes","micro e nanoporos do filtro. Desta forma","obtenção de água limpa adequada para irrigação de plantações agrícolas","fertilizante para fertilizar plantações e biomassa para larvas e vermes para a produção de alimentos balanceados."}	{"Água limpa","fertilizante orgânico e fonte alternativa de proteína"}	{"Irrigação de plantações agrícolas (dendê)",cacau,café,"entre outros)","Fertilizante orgânico para plantações agrícolas","preparação de alimentos balanceados para peixes",galinhas,Porcos,Gado,"entre outros)."}	{"Os contaminantes que podem afetar o processo de tratamento biológico são metais pesados, como chumbo e cromo. Da mesma forma","a presença de zinco","cobre e ferro afetariam os equipamentos de bombeamento de águas residuais (bombas elétricas). Depois de passar pelos filtros","metais pesados são retidos e os níveis de descarga não excedem os limites permitidos."}	yes	no	no
63	211	1	The cultivation of Pycnoporus sanguineus is carried out in SipracSEF precision fungiculture systems, modularly adapted to the Amazon territory. Mycelium and basidiocarp are used to extract dermatological compounds such as azelaic acid, phytosphingosine, oleanolic acid and ergothioneine	{"Alkaline Extraction","Agitation and Lysis","Primary Separation (via centrifugation)","Collection of the Extract (decanting or pipetting)","Selective Acid Precipitation","Maturation (rest protected from light - 4 °C)","Isolation (centrifugation)","Washing and Drying"}	{"Technology Transfer Package (PTT) derived from P. sanguineus. This PTT integrates a) Scientific Claims Dossier b) the SOPs for standardized production and c) Intellectual Property Dossier and the draft social license."}	{"Technology Transfer Package for the cosmetics industry —PTT 1 Anti-acne/anti-blemish line (azelaic acid - phytosphingosine). PTT 2 - Premium photoprotection line with antioxidants (oleanolic acid - ergothioneine)."}	{"No - The process aligns with COSMOS standards"}	no	no	no
64	211	2	El cultivo de Pycnoporus sanguineus se realiza en sistemas de fungicultura de precisión SipracSef, adaptados modularmente al territorio amazónico. Se aprovechan micelio y basidiocarpo para extraer compuestos dermatológicos como ácido azelaico, fitosfingosina, ácido oleanólico y ergotioneína	{"Extracción Alcalina","Agitación y Lisis","Separación Primaria ( vía centrifugación)","Recolección del Extracto (decantación o pipeteo)","Precipitación Ácida Selectiva","Maduración  ( reposo protegido de la luz - 4 °C)","Aislamiento  ( centrifugación)","Lavado y Secado"}	{"Paquete de Transferencia Tecnológica (PTT) derivado de P. sanguineus. Este PTT integra el a) Dossier científico de claims b) los SOPs de producción estandarizada y c Dossier de Propiedad Intelectual y el borrador de licencia social."}	{"Paquete de Transferencia Tecnológica  para la industria cosmética –PTT 1  Línea antiacné/antimanchas (ácido azelaico - fitosfingosina). PTT 2 - Línea de fotoprotección premium con antioxidantes (ácido oleanólico - ergotioneína)."}	{"No - El proceso se alinea con los estándares COSMOS"}	no	no	no
65	211	3	O cultivo de Pycnoporus sanguineus é realizado em sistemas de fungicultura de precisão SipAcsef, adaptados modularmente ao território amazônico. O micélio e o basidiocarpo são usados para extrair compostos dermatológicos como ácido azelaico, fitoesfingosina, ácido oleanólico e ergotioneína	{"Extração alcalina","Agitação e lise","Separação primária (via centrifugação)","Coleta do extrato (decantação ou pipetagem)","Precipitação ácida seletiva","Maturação (descanso protegido da luz - 4 °C)","Isolamento (centrifugação)","Lavagem e secagem"}	{"Pacote de transferência de tecnologia (PTT) derivado de P. sanguineus. Este PTT integra a) o Dossiê de Reivindicações Científicas b) os SOPs para produção padronizada e c) o Dossiê de Propriedade Intelectual e o projeto de licença social."}	{"Pacote de transferência de tecnologia para a indústria de cosméticos — linha PTT 1 anti-acne/anti-manchas (ácido azelaico - fitoesfingosina). PTT 2 - Linha de fotoproteção premium com antioxidantes (ácido oleanólico - ergotioneína)."}	{"Não - O processo está alinhado com os padrões COSMOS"}	no	no	no
\.


--
-- Data for Name: User; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."User" (email, sub, username, given_name, family_name, locale, role, picture, created_at, email_verified, institution_name, institution_position, professional_affiliation, location_country, location_province, location_city, phone, socials_website, socials_facebook, socials_instagram, socials_twitter, socials_linkedin, bio, email_notifications_enabled) FROM stdin;
user-005@example.invalid	anon-user-005	user005	User	005	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-006@example.invalid	anon-user-006	user006	User	006	en	EXPERT		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-002@example.invalid	anon-user-002	user002	User	002	en	EXPERT		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-004@example.invalid	anon-user-004	user004	User	004	pt	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-021@example.invalid	anon-user-021	user021	User	021	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-014@example.invalid	anon-user-014	user014	User	014	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-015@example.invalid	anon-user-015	user015	User	015	en	EXPERT		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-016@example.invalid	anon-user-016	user016	User	016	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-017@example.invalid	anon-user-017	user017	User	017	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-018@example.invalid	anon-user-018	user018	User	018	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-019@example.invalid	anon-user-019	user019	User	019	en	EXPERT		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-020@example.invalid	anon-user-020	user020	User	020	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-001@example.invalid	anon-user-001	user001	User	001	en	ADMINISTRATOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-003@example.invalid	anon-user-003	user003	User	003	en	ADMINISTRATOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-007@example.invalid	anon-user-007	user007	User	007	en	EXPERT		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-008@example.invalid	anon-user-008	user008	User	008	en	ADMINISTRATOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-009@example.invalid	anon-user-009	user009	User	009	en	EXPERT		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-010@example.invalid	anon-user-010	user010	User	010	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-011@example.invalid	anon-user-011	user011	User	011	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-012@example.invalid	anon-user-012	user012	User	012	en	CONTRIBUTOR		2022-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-013@example.invalid	anon-user-013	user013	User	013	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-022@example.invalid	anon-user-022	user022	User	022	en	CONTRIBUTOR		2022-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-023@example.invalid	anon-user-023	user023	User	023	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-024@example.invalid	anon-user-024	user024	User	024	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-025@example.invalid	anon-user-025	user025	User	025	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-026@example.invalid	anon-user-026	user026	User	026	en	CONTRIBUTOR		2022-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-027@example.invalid	anon-user-027	user027	User	027	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-028@example.invalid	anon-user-028	user028	User	028	en	CONTRIBUTOR		2022-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-029@example.invalid	anon-user-029	user029	User	029	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-030@example.invalid	anon-user-030	user030	User	030	en	CONTRIBUTOR		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-031@example.invalid	anon-user-031	user031	User	031	en	EXPERT		2022-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-032@example.invalid	anon-user-032	user032	User	032	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-033@example.invalid	anon-user-033	user033	User	033	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-034@example.invalid	anon-user-034	user034	User	034	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-035@example.invalid	anon-user-035	user035	User	035	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-036@example.invalid	anon-user-036	user036	User	036	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-037@example.invalid	anon-user-037	user037	User	037	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-038@example.invalid	anon-user-038	user038	User	038	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-039@example.invalid	anon-user-039	user039	User	039	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-040@example.invalid	anon-user-040	user040	User	040	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-041@example.invalid	anon-user-041	user041	User	041	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-042@example.invalid	anon-user-042	user042	User	042	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-043@example.invalid	anon-user-043	user043	User	043	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-044@example.invalid	anon-user-044	user044	User	044	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-045@example.invalid	anon-user-045	user045	User	045	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-046@example.invalid	anon-user-046	user046	User	046	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-047@example.invalid	anon-user-047	user047	User	047	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-048@example.invalid	anon-user-048	user048	User	048	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-049@example.invalid	anon-user-049	user049	User	049	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-050@example.invalid	anon-user-050	user050	User	050	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-051@example.invalid	anon-user-051	user051	User	051	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-052@example.invalid	anon-user-052	user052	User	052	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-053@example.invalid	anon-user-053	user053	User	053	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-054@example.invalid	anon-user-054	user054	User	054	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-055@example.invalid	anon-user-055	user055	User	055	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-056@example.invalid	anon-user-056	user056	User	056	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-057@example.invalid	anon-user-057	user057	User	057	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-058@example.invalid	anon-user-058	user058	User	058	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-059@example.invalid	anon-user-059	user059	User	059	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-060@example.invalid	anon-user-060	user060	User	060	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-061@example.invalid	anon-user-061	user061	User	061	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-062@example.invalid	anon-user-062	user062	User	062	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-063@example.invalid	anon-user-063	user063	User	063	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-064@example.invalid	anon-user-064	user064	User	064	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-065@example.invalid	anon-user-065	user065	User	065	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-066@example.invalid	anon-user-066	user066	User	066	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-067@example.invalid	anon-user-067	user067	User	067	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-068@example.invalid	anon-user-068	user068	User	068	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-069@example.invalid	anon-user-069	user069	User	069	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-070@example.invalid	anon-user-070	user070	User	070	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-071@example.invalid	anon-user-071	user071	User	071	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-072@example.invalid	anon-user-072	user072	User	072	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-073@example.invalid	anon-user-073	user073	User	073	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-074@example.invalid	anon-user-074	user074	User	074	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-075@example.invalid	anon-user-075	user075	User	075	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-076@example.invalid	anon-user-076	user076	User	076	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-077@example.invalid	anon-user-077	user077	User	077	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-078@example.invalid	anon-user-078	user078	User	078	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-079@example.invalid	anon-user-079	user079	User	079	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-080@example.invalid	anon-user-080	user080	User	080	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-081@example.invalid	anon-user-081	user081	User	081	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-082@example.invalid	anon-user-082	user082	User	082	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-083@example.invalid	anon-user-083	user083	User	083	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-084@example.invalid	anon-user-084	user084	User	084	es	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-085@example.invalid	anon-user-085	user085	User	085	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-086@example.invalid	anon-user-086	user086	User	086	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-087@example.invalid	anon-user-087	user087	User	087	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-088@example.invalid	anon-user-088	user088	User	088	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-089@example.invalid	anon-user-089	user089	User	089	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-090@example.invalid	anon-user-090	user090	User	090	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-091@example.invalid	anon-user-091	user091	User	091	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-092@example.invalid	anon-user-092	user092	User	092	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-093@example.invalid	anon-user-093	user093	User	093	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-094@example.invalid	anon-user-094	user094	User	094	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-095@example.invalid	anon-user-095	user095	User	095	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-096@example.invalid	anon-user-096	user096	User	096	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-097@example.invalid	anon-user-097	user097	User	097	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-098@example.invalid	anon-user-098	user098	User	098	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-099@example.invalid	anon-user-099	user099	User	099	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-100@example.invalid	anon-user-100	user100	User	100	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-101@example.invalid	anon-user-101	user101	User	101	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-102@example.invalid	anon-user-102	user102	User	102	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-103@example.invalid	anon-user-103	user103	User	103	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-104@example.invalid	anon-user-104	user104	User	104	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-105@example.invalid	anon-user-105	user105	User	105	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-106@example.invalid	anon-user-106	user106	User	106	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-107@example.invalid	anon-user-107	user107	User	107	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-108@example.invalid	anon-user-108	user108	User	108	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-109@example.invalid	anon-user-109	user109	User	109	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-110@example.invalid	anon-user-110	user110	User	110	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-111@example.invalid	anon-user-111	user111	User	111	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-112@example.invalid	anon-user-112	user112	User	112	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-113@example.invalid	anon-user-113	user113	User	113	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-114@example.invalid	anon-user-114	user114	User	114	en	EXPERT		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-115@example.invalid	anon-user-115	user115	User	115	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-116@example.invalid	anon-user-116	user116	User	116	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-117@example.invalid	anon-user-117	user117	User	117	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-118@example.invalid	anon-user-118	user118	User	118	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-119@example.invalid	anon-user-119	user119	User	119	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-120@example.invalid	anon-user-120	user120	User	120	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-121@example.invalid	anon-user-121	user121	User	121	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-122@example.invalid	anon-user-122	user122	User	122	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-123@example.invalid	anon-user-123	user123	User	123	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-124@example.invalid	anon-user-124	user124	User	124	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-125@example.invalid	anon-user-125	user125	User	125	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-126@example.invalid	anon-user-126	user126	User	126	en	EXPERT		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-127@example.invalid	anon-user-127	user127	User	127	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-128@example.invalid	anon-user-128	user128	User	128	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-129@example.invalid	anon-user-129	user129	User	129	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-130@example.invalid	anon-user-130	user130	User	130	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-131@example.invalid	anon-user-131	user131	User	131	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-132@example.invalid	anon-user-132	user132	User	132	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-133@example.invalid	anon-user-133	user133	User	133	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-134@example.invalid	anon-user-134	user134	User	134	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-135@example.invalid	anon-user-135	user135	User	135	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-136@example.invalid	anon-user-136	user136	User	136	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-137@example.invalid	anon-user-137	user137	User	137	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-138@example.invalid	anon-user-138	user138	User	138	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-139@example.invalid	anon-user-139	user139	User	139	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-140@example.invalid	anon-user-140	user140	User	140	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-141@example.invalid	anon-user-141	user141	User	141	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-142@example.invalid	anon-user-142	user142	User	142	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-143@example.invalid	anon-user-143	user143	User	143	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-144@example.invalid	anon-user-144	user144	User	144	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-145@example.invalid	anon-user-145	user145	User	145	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-146@example.invalid	anon-user-146	user146	User	146	en	EXPERT		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-147@example.invalid	anon-user-147	user147	User	147	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-148@example.invalid	anon-user-148	user148	User	148	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-149@example.invalid	anon-user-149	user149	User	149	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-150@example.invalid	anon-user-150	user150	User	150	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-151@example.invalid	anon-user-151	user151	User	151	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-152@example.invalid	anon-user-152	user152	User	152	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-153@example.invalid	anon-user-153	user153	User	153	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-154@example.invalid	anon-user-154	user154	User	154	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-155@example.invalid	anon-user-155	user155	User	155	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-156@example.invalid	anon-user-156	user156	User	156	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-157@example.invalid	anon-user-157	user157	User	157	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-158@example.invalid	anon-user-158	user158	User	158	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-159@example.invalid	anon-user-159	user159	User	159	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-160@example.invalid	anon-user-160	user160	User	160	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-161@example.invalid	anon-user-161	user161	User	161	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-162@example.invalid	anon-user-162	user162	User	162	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-163@example.invalid	anon-user-163	user163	User	163	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-164@example.invalid	anon-user-164	user164	User	164	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-165@example.invalid	anon-user-165	user165	User	165	pt	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-166@example.invalid	anon-user-166	user166	User	166	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-167@example.invalid	anon-user-167	user167	User	167	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-168@example.invalid	anon-user-168	user168	User	168	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-169@example.invalid	anon-user-169	user169	User	169	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-170@example.invalid	anon-user-170	user170	User	170	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-171@example.invalid	anon-user-171	user171	User	171	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-172@example.invalid	anon-user-172	user172	User	172	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-173@example.invalid	anon-user-173	user173	User	173	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-174@example.invalid	anon-user-174	user174	User	174	es	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-175@example.invalid	anon-user-175	user175	User	175	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-176@example.invalid	anon-user-176	user176	User	176	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-177@example.invalid	anon-user-177	user177	User	177	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-178@example.invalid	anon-user-178	user178	User	178	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-179@example.invalid	anon-user-179	user179	User	179	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-180@example.invalid	anon-user-180	user180	User	180	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-181@example.invalid	anon-user-181	user181	User	181	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-182@example.invalid	anon-user-182	user182	User	182	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-183@example.invalid	anon-user-183	user183	User	183	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-184@example.invalid	anon-user-184	user184	User	184	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-185@example.invalid	anon-user-185	user185	User	185	en	CONTRIBUTOR		2023-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-186@example.invalid	anon-user-186	user186	User	186	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-187@example.invalid	anon-user-187	user187	User	187	en	CONTRIBUTOR		2023-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-188@example.invalid	anon-user-188	user188	User	188	en	CONTRIBUTOR		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-189@example.invalid	anon-user-189	user189	User	189	es	CONTRIBUTOR		2024-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-190@example.invalid	anon-user-190	user190	User	190	es	CONTRIBUTOR		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-191@example.invalid	anon-user-191	user191	User	191	en	CONTRIBUTOR		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-192@example.invalid	anon-user-192	user192	User	192	en	EXPERT		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-193@example.invalid	anon-user-193	user193	User	193	en	CONTRIBUTOR		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-194@example.invalid	anon-user-194	user194	User	194	en	CONTRIBUTOR		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-195@example.invalid	anon-user-195	user195	User	195	en	CONTRIBUTOR		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-196@example.invalid	anon-user-196	user196	User	196	en	CONTRIBUTOR		2024-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-197@example.invalid	anon-user-197	user197	User	197	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-198@example.invalid	anon-user-198	user198	User	198	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-199@example.invalid	anon-user-199	user199	User	199	en	CONTRIBUTOR		2025-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-200@example.invalid	anon-user-200	user200	User	200	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-201@example.invalid	anon-user-201	user201	User	201	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-202@example.invalid	anon-user-202	user202	User	202	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
transformarai@example.invalid	anon-transformarai	transformarai	Transformar.bio	AI	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-204@example.invalid	anon-user-204	user204	User	204	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-205@example.invalid	anon-user-205	user205	User	205	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-206@example.invalid	anon-user-206	user206	User	206	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-207@example.invalid	anon-user-207	user207	User	207	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-208@example.invalid	anon-user-208	user208	User	208	en	CONTRIBUTOR		2025-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-209@example.invalid	anon-user-209	user209	User	209	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-210@example.invalid	anon-user-210	user210	User	210	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-211@example.invalid	anon-user-211	user211	User	211	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-212@example.invalid	anon-user-212	user212	User	212	en	CONTRIBUTOR		2026-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-213@example.invalid	anon-user-213	user213	User	213	es	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-214@example.invalid	anon-user-214	user214	User	214	en	CONTRIBUTOR		2026-01-01 00:00:00-05	f							\N	\N	\N	\N	\N	\N	\N	t
user-215@example.invalid	anon-user-215	user215	User	215	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-216@example.invalid	anon-user-216	user216	User	216	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-217@example.invalid	anon-user-217	user217	User	217	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-218@example.invalid	anon-user-218	user218	User	218	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-219@example.invalid	anon-user-219	user219	User	219	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-220@example.invalid	anon-user-220	user220	User	220	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-221@example.invalid	anon-user-221	user221	User	221	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-222@example.invalid	anon-user-222	user222	User	222	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-223@example.invalid	anon-user-223	user223	User	223	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-224@example.invalid	anon-user-224	user224	User	224	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-225@example.invalid	anon-user-225	user225	User	225	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-226@example.invalid	anon-user-226	user226	User	226	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-227@example.invalid	anon-user-227	user227	User	227	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-228@example.invalid	anon-user-228	user228	User	228	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-229@example.invalid	anon-user-229	user229	User	229	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
user-230@example.invalid	anon-user-230	user230	User	230	en	CONTRIBUTOR		2026-01-01 00:00:00-05	t							\N	\N	\N	\N	\N	\N	\N	t
\.


--
-- Data for Name: UserTransformation; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."UserTransformation" (id_user, id_transformation, log) FROM stdin;
user-007@example.invalid	159	\N
user-007@example.invalid	160	\N
user-007@example.invalid	36	\N
user-008@example.invalid	17	\N
user-009@example.invalid	78	\N
user-009@example.invalid	72	\N
user-019@example.invalid	92	\N
user-020@example.invalid	86	\N
user-027@example.invalid	117	\N
user-129@example.invalid	141	\N
user-192@example.invalid	161	\N
user-192@example.invalid	162	\N
user-198@example.invalid	166	\N
user-198@example.invalid	167	\N
user-198@example.invalid	168	\N
user-201@example.invalid	170	\N
user-202@example.invalid	220	\N
user-204@example.invalid	211	\N
user-208@example.invalid	219	\N
\.


--
-- Data for Name: UserTransformationCrowdSourcingLike; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."UserTransformationCrowdSourcingLike" (type, id_user, id_transformation, created_at) FROM stdin;
3	user-001@example.invalid	36	2023-03-22 00:00:00-05
4	user-001@example.invalid	36	2023-03-22 00:00:00-05
2	user-001@example.invalid	36	2023-03-22 00:00:00-05
1	user-001@example.invalid	92	2023-03-22 00:00:00-05
1	user-001@example.invalid	36	2023-03-22 00:00:00-05
1	user-002@example.invalid	92	2023-03-26 00:00:00-05
4	user-007@example.invalid	162	2025-01-28 00:00:00-05
4	user-007@example.invalid	92	2023-05-12 00:00:00-05
5	user-007@example.invalid	92	2023-05-12 00:00:00-05
2	user-007@example.invalid	92	2023-05-12 00:00:00-05
4	user-007@example.invalid	72	2023-05-12 00:00:00-05
2	user-007@example.invalid	72	2023-05-12 00:00:00-05
4	user-007@example.invalid	36	2023-05-12 00:00:00-05
2	user-007@example.invalid	36	2023-05-12 00:00:00-05
5	user-007@example.invalid	36	2023-05-12 00:00:00-05
4	user-007@example.invalid	117	2023-05-11 00:00:00-05
2	user-007@example.invalid	86	2023-05-11 00:00:00-05
4	user-007@example.invalid	78	2023-05-11 00:00:00-05
1	user-007@example.invalid	17	2023-05-11 00:00:00-05
1	user-007@example.invalid	117	2023-05-11 00:00:00-05
1	user-007@example.invalid	86	2023-05-11 00:00:00-05
1	user-007@example.invalid	92	2023-05-11 00:00:00-05
1	user-007@example.invalid	78	2023-05-11 00:00:00-05
1	user-007@example.invalid	72	2023-05-11 00:00:00-05
5	user-007@example.invalid	141	2023-05-11 00:00:00-05
3	user-007@example.invalid	141	2023-05-11 00:00:00-05
2	user-007@example.invalid	141	2023-05-11 00:00:00-05
4	user-007@example.invalid	141	2023-05-11 00:00:00-05
1	user-007@example.invalid	141	2023-05-11 00:00:00-05
1	user-007@example.invalid	36	2023-03-27 00:00:00-05
2	user-008@example.invalid	92	2023-03-27 00:00:00-05
1	user-035@example.invalid	117	2023-04-20 00:00:00-05
2	user-046@example.invalid	92	2023-03-25 00:00:00-05
1	user-046@example.invalid	86	2023-03-25 00:00:00-05
1	user-046@example.invalid	17	2023-03-25 00:00:00-05
1	user-046@example.invalid	36	2023-03-25 00:00:00-05
1	user-046@example.invalid	92	2023-03-25 00:00:00-05
1	user-058@example.invalid	92	2023-03-31 00:00:00-05
1	user-058@example.invalid	36	2023-03-31 00:00:00-05
1	user-089@example.invalid	78	2023-03-28 00:00:00-05
2	user-099@example.invalid	36	2023-03-28 00:00:00-05
3	user-099@example.invalid	36	2023-03-28 00:00:00-05
4	user-105@example.invalid	117	2023-03-28 00:00:00-05
2	user-105@example.invalid	117	2023-03-28 00:00:00-05
4	user-105@example.invalid	78	2023-03-28 00:00:00-05
5	user-105@example.invalid	78	2023-03-28 00:00:00-05
2	user-105@example.invalid	78	2023-03-28 00:00:00-05
4	user-105@example.invalid	72	2023-03-28 00:00:00-05
2	user-105@example.invalid	72	2023-03-28 00:00:00-05
3	user-105@example.invalid	17	2023-03-28 00:00:00-05
2	user-105@example.invalid	17	2023-03-28 00:00:00-05
4	user-105@example.invalid	86	2023-03-28 00:00:00-05
2	user-105@example.invalid	86	2023-03-28 00:00:00-05
4	user-105@example.invalid	92	2023-03-28 00:00:00-05
2	user-105@example.invalid	92	2023-03-28 00:00:00-05
2	user-105@example.invalid	36	2023-03-28 00:00:00-05
3	user-105@example.invalid	36	2023-03-28 00:00:00-05
1	user-110@example.invalid	72	2023-03-28 00:00:00-05
2	user-110@example.invalid	72	2023-03-28 00:00:00-05
1	user-113@example.invalid	36	2023-04-08 00:00:00-05
4	user-113@example.invalid	72	2023-04-08 00:00:00-05
1	user-114@example.invalid	36	2023-03-28 00:00:00-05
3	user-114@example.invalid	36	2023-03-28 00:00:00-05
2	user-114@example.invalid	36	2023-03-28 00:00:00-05
2	user-116@example.invalid	78	2026-06-24 00:00:00-05
1	user-116@example.invalid	78	2026-06-24 00:00:00-05
2	user-154@example.invalid	36	2023-04-07 00:00:00-05
2	user-162@example.invalid	78	2023-04-21 00:00:00-05
4	user-162@example.invalid	78	2023-04-21 00:00:00-05
5	user-162@example.invalid	78	2023-04-21 00:00:00-05
3	user-162@example.invalid	78	2023-04-21 00:00:00-05
1	user-162@example.invalid	78	2023-04-21 00:00:00-05
1	user-162@example.invalid	72	2023-04-21 00:00:00-05
5	user-162@example.invalid	72	2023-04-21 00:00:00-05
4	user-162@example.invalid	72	2023-04-21 00:00:00-05
3	user-162@example.invalid	72	2023-04-21 00:00:00-05
2	user-162@example.invalid	72	2023-04-21 00:00:00-05
2	user-162@example.invalid	36	2023-04-21 00:00:00-05
5	user-162@example.invalid	36	2023-04-21 00:00:00-05
4	user-162@example.invalid	36	2023-04-21 00:00:00-05
3	user-162@example.invalid	36	2023-04-21 00:00:00-05
2	user-164@example.invalid	92	2023-05-12 00:00:00-05
5	user-204@example.invalid	211	2026-05-05 00:00:00-05
2	user-221@example.invalid	166	2026-03-18 00:00:00-05
\.


--
-- Data for Name: UserTransformationOBJ; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."UserTransformationOBJ" (id_transformation, id_user, created_at, transformation_obj, log_description, status, id_metadata) FROM stdin;
160	user-007@example.invalid	2024-11-01 09:00:38.284-05	{"market": {"market_analysis": "The market analysis for banana peel powder as a poultry feed ingredient reveals significant potential across multiple segments, from commercial feed manufacturers to small-scale farmers with 100-500 birds. Ethiopia's growing poultry feed demand presents a substantial opportunity, particularly with the possibility of replacing 13-25% of corn in feed formulations. The product's competitive position is strengthened by its cost advantage, offering 5.84% savings at 13% replacement compared to traditional corn-based feed ($0.19/kg), while also providing environmental benefits through waste reduction. Market growth potential is driven by rising feed costs, expansion in the poultry sector, and increasing focus on sustainable waste management practices. However, the market faces several challenges, including quality perception issues, the need for consistent supply chains, and market education requirements. Growth constraints primarily revolve around seasonal availability, processing capacity limitations, and distribution infrastructure needs. A tiered pricing strategy has been developed to address different market segments: wholesale at $0.14/kg, medium volume at $0.15/kg, and small volume at $0.16/kg, ensuring accessibility while maintaining profitability across all segments. This pricing structure, combined with the product's cost advantages and sustainability benefits, positions banana peel powder as a viable alternative in the poultry feed market. \\n\\nThis study has been conducted in Ethiopy, however, it could be developed in ay other country since banana consumption is very popular worldwide, specially as children snack. Therefore, banana peels is an urban waste all over the world. On the other hand, chicken is also a popular meat whose consumption is growing as the population grows. It seems a good solution for both sides, reduction of banana urba wastes as source of protein for chicken feed.", "structure_costs_analysis": "Raw Material & Processing Cost Breakdown:\\n\\nRaw Material (Banana Peels):\\n\\n\\nCollection cost/labor\\nTransportation to facility\\nEstimated cost: $0.02-0.03/kg (mostly labor cost as it's waste material)\\n\\n\\nProcessing Costs:\\n\\n\\nDrying (sun/air drying):\\n\\n\\nLabor for spreading/collecting: $0.01/kg\\nDrying space maintenance: $0.005/kg\\n\\n\\nGrinding:\\n\\n\\nElectricity consumption: $0.01/kg\\nEquipment depreciation: $0.01/kg\\nLabor: $0.01/kg\\n\\n\\nQuality Control:\\n\\n\\nTesting & monitoring: $0.01/kg\\n\\n\\nPackaging & Storage:\\n\\n\\nMaterials & labor: $0.01/kg\\n\\nTotal Estimated Production Cost:\\n\\nDirect costs: $0.075-0.085/kg\\nOverhead (15%): $0.011-0.013/kg\\nTotal: $0.086-0.098/kg (rounded to $0.09/kg)", "economical_estimated_value": 0.18, "production_estimated_value": 0.08, "referent_region_businesses": ["Alema Koudijs Feed", "Ethio-Feed PLC", "Gasco Trading PLC", "Akaki Animal Feed Factory", "ELFORA Agro-Industries", "Alema Farms", "Genesis Farms", "Ethiopian Fruit Processing Enterprises"], "donors_financing_institutions": ["African Development Bank", "World Bank Group"]}, "regulations": {"regulations": "N/A", "certifications": "N/A", "waste_management": "The production process of banana peel flour generates minimal waste. The main residues include washing water (which is biodegradable), some discarded peels due to poor quality, small material losses during processing, and milling dust. However, these wastes are minimal compared to the processed volume, and most can be easily managed or are biodegradable. The process itself is designed to be efficient and minimize waste, as the main objective is to convert a waste product (banana peels) into a valuable product. Therefore, while there is some waste generation in specific steps, it is not significant and does not pose environmental concerns.\\nThe system transforms urban organic waste into valuable feed input while minimizing landfill use and environmental contamination. Primary waste reduction strategies focus on optimizing collection, improving processing efficiency, and managing rejected materials through quality controls and byproduct recycling.", "quality_risks_standards": "Quality risks in banana peel powder production center on three main areas: raw material variability (ripeness levels, pesticide residues, and urban waste contamination), processing challenges (inconsistent drying, moisture control, and grinding uniformity), and final product issues (nutritional variations, particle size consistency, and shelf-life stability). The lack of detailed quality control measures in the research highlights the need for implementing comprehensive quality management systems, particularly focusing on collection methods, drying process control, storage conditions, and regular testing procedures to ensure consistent feed quality.", "indigenous_people_logistics": "Local communities play vital roles in the banana peel transformation chain, primarily through urban households and markets generating the raw material, informal waste collectors and community groups managing collection, and small-scale farmers and cooperatives handling processing and utilization. This creates a circular economy model that generates employment, particularly for urban waste collectors and women's groups, while reducing feed costs for local poultry farmers and improving community waste management. The process strengthens urban-rural linkages and provides income opportunities across the value chain.", "permissions_access_resource": "N/A"}, "scalability": {"max_value": 1000, "min_value": 390, "id_climate": 5, "required_skills": ["Understanding of pressure systems", "heat transfer principles", "fluid dynamics knowledge", "mass transfer operations", "process control expertise", "equipment operation proficiency", "laboratory analytical methods", "calibration techniques", "high-pressure system safety", "CO2 handling and monitoring", "emergency response procedures", "GMP understanding", "HACCP principles", "safety regulations compliance", "environmental regulations knowledge", "documentation management", "batch processing", "process optimization", "equipment troubleshooting", "preventive maintenance", "quality assurance", "production scheduling", "record keeping", "data analysis", "technical writing", "team coordination", "clear communication", "critical thinking", "root cause analysis", "decision making", "risk management", "chemical engineering degree or equivalent", "process technology certification", "safety certifications", "GMP training", "HACCP certification", "equipment-specific training"], "required_supplies": ["banana peels (raw material)", "wheat bran", "wheat middling", "limestone", "fishmeal", "molasses", "salt", "lysine", "methionine", "meat and bone meal", "layer premix", "soya bean", "choline chloride", "packaging materials (bags/containers)", "cleaning supplies", "quality control testing materials", "personal protective equipment (PPE)", "maintenance supplies for equipment", "storage containers/bins", "labeling materials", "dust control supplies", "moisture control agents"], "required_equipment": ["Waste sorting equipment", "industrial washing system", "conveyor belts", "storage bins", "Industrial-scale dryers (thermal/solar hybrid recommended given energy costs)", "industrial grinders/mills", "sieving/screening equipment", "powder handling system", "Industrial mixer/blender", "feed formulation dosing system", "batch weighing equipment", "packaging machinery", "Material handling equipment (forklifts)", "storage silos/containers", "dust collection system", "conveying systems"], "annual_availability": 910, "technical_scalability": "yes", "economical_scalability": "no", "logistical_scalability": "yes", "technical_scalability_challenges": "Collection and Supply Chain: Managing a consistent supply of banana peels from urban areas presents logistical challenges, as the raw material is scattered across multiple sources and may be mixed with other waste. The research mentions that \\"approximately 10 tons of garbage generated in Aksum Town daily\\" with banana peels being a significant portion, but collection remains problematic with \\"30% of garbage rots uncollected.\\"\\nProcessing Infrastructure: The drying process relies on sun/air-drying, which is weather-dependent and requires significant space for large-scale operations. The process of grinding and maintaining consistent particle size for proper feed mixture would require industrial-scale equipment and standardization.\\nQuality Control: Maintaining consistent quality across batches would be challenging due to variations in peel ripeness (lignin content varies from 7% to 15%), potential contamination during collection and processing, and the need for systematic quality testing protocols which aren't detailed in the research.\\nStorage and Preservation: Storage stability or shelf-life of the processed banana peel powder, which would be crucial for industrial-scale operations and year-round availability.", "economical_scalability_challenges": "Investment and Operating Costs:\\n\\nInitial equipment capital requirements (drying, grinding, mixing units)\\nLabor costs across collection, processing, and distribution\\nQuality control system implementation costs\\nStorage facility investments\\nTransportation fleet/logistics costs\\n\\nMarket Dynamics:\\n\\nPrice competition with traditional corn-based feeds (research shows cost savings of 5.84% at 13% replacement)\\nMarket acceptance and demand fluctuations\\nPrice volatility of complementary ingredients\\nSeasonal supply/demand variations affecting pricing\\nScale-dependent pricing strategies\\n\\nFinancial Sustainability:\\n\\nWorking capital requirements for operations\\nCash flow management (especially with multiple small customers)\\nReturn on investment timeline\\nCost recovery period for equipment\\nRisk management costs (insurance, quality control, etc.)\\n\\nEfficiency Trade-offs:\\n\\nLabor vs automation decisions at different scales\\nEnergy costs for processing\\nStorage costs vs just-in-time processing\\nTransportation optimization costs\\nQuality control costs vs price premium potential", "logistical_scalability_challenges": "Supply Chain Management:\\n\\nCollection coordination from scattered urban sources\\nInconsistent supply of banana peels (seasonal variations)\\nHigh perishability of raw material requiring quick processing\\nNeed for regular and reliable collection network\\nStorage limitations due to moisture content and degradation\\n\\nQuality Control Logistics:\\n\\nMaintaining consistent quality across multiple collection points\\nNeed for rapid processing to prevent spoilage\\nQuality testing bottlenecks during peak supply periods\\nTraceability requirements across the supply chain\\nStandardization of peel quality/ripeness\\n\\nProcessing and Storage:\\n\\nWeather dependency for sun-drying process\\nSpace requirements for drying operations\\nStorage capacity for both raw and processed materials\\nInventory management of multiple feed ingredients\\nProduct shelf-life considerations\\n\\nDistribution:\\n\\nTransportation of final product to poultry farms\\nManaging multiple small-scale customers\\nSeasonal demand variations\\nStorage conditions during transport\\nLast-mile delivery challenges"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "The transformation of banana peels into poultry feed strongly contributes to circular economy principles for several key reasons:\\n\\nWaste Reduction & Resource Recovery:\\n\\nConverts urban organic waste (banana peels) into valuable animal feed\\nReduces municipal waste management burden (document mentions 30% uncollected waste in Aksum)\\nCreates value from what was previously considered waste\\n\\nEconomic Benefits:\\n\\nReduces feed costs (5.84% savings with 13% peel incorporation)\\nCreates new economic opportunities in waste collection/processing\\nReduces corn dependency in feed production\\n\\nEnvironmental Impact:\\n\\nDecreases landfill use\\nReduces waste-related pollution in urban areas\\nLowers pressure on corn production for feed\\n\\nCircular Loop Creation:\\n\\nWaste → Feed → Animal Production → Food → Waste\\nUrban-Rural resource cycle\\nLinks food consumption to agricultural production", "contributes_species_preservation": "This transformation primarily contributes to waste revalorization rather than species conservation, as it creates value from banana peels that would otherwise be urban waste. However, by creating an economic incentive for banana production through waste utilization, it indirectly supports banana cultivation sustainability and could encourage preservation of commercially valuable banana varieties in Ethiopian agricultural systems.", "id_sustainable_development_goals": [13, 9, 12], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": false}, "basic_information": {"id_trl_eu": 3, "id_location": 239, "common_names": ["Banana"], "biomass_class": "N", "id_source_type": 2, "id_source_class": 14, "id_source_sub_class": 19, "organic_material_name": "Banana peels", "producing_species_name": "Musa spp.", "current_negative_impact": "Waste management issues in urban areas. For instance, in Aksum Town, Ethiopia, banana peels constitute a significant portion of the approximately 10 tons of daily garbage, with more than 30% of garbage remaining uncollected on pavements, streets, sewerage outlets, and water channels due to high collection and disposal costs.", "brief_biomass_description": "Banana peels are the outer envelopes and by-products of household banana consumption and processing. They contain 6-9% crude protein and 20-30% NDF on dry matter basis, with green peels containing about 15% starch that transforms into 30% free sugars when ripe. The lignin content increases from 7% to 15% during ripening.", "current_uses_or_transformations": ["complementary feeds for cattle", "feed for small rumiants"]}, "transformation_process": {"evidences": [{"evidence_url": "https://uknowledge.uky.edu/igc/24/2-2/19/", "publishing_year": 2022, "url_description": "Araya, H. G.; Gebrekristos, S. G.; and Oliver, W. V., \\"Effects of Banana Peels on Chicken Weight Gain and Egg Production in the Urban and Peri-Urban Areas of Aksum City, Ethiopia\\" (2022). IGC Proceedings (1993-2023). 19.\\nhttps://uknowledge.uky.edu/igc/24/2-2/19"}], "free_access": "yes", "licenses_emitted": "idk", "brief_description": "Additive for poultry feed. These are sun-dried, ground into powder, and mixed with standard feed ingredients (wheat bran, middling, meat/bone meal, molasses, proteins, minerals). Optimal results achieved with 13% banana peel powder in total feed mix, replacing 25% of corn content while maintaining chicken weight gain and egg production.", "patents_associated": "idk", "products_or_services": ["Feed Substitute", "Feed Replacement", "Banana Peel Feed Substitute", "Banana Peel Feed Replacement", "Banana Peel Powder"], "associated_pollutants": ["cross contamination", "pesticides", "fungicides", "non proper drying", "microbial growth"], "developed_technologies": ["Banana Peel Feed Substitution", "Banana Peel Feed Replacement", "Feed Substitution", "Feed Replacement", "Banana Peel Pulverization"], "industrial_applications": ["veterinary", "Banana Peel Feed Conversion", "poultry feed"]}}	\N	PUBLISHED	95
36	user-007@example.invalid	2022-11-08 10:04:34.135-05	{"market": {"market_analysis": "It is estimated that filters value does not exceed 3 dollars, and can be sold at 10 usd dollars", "structure_costs_analysis": "Transportation, columns, pretreatment.", "economical_estimated_unit": "1", "production_estimated_unit": "1", "economical_estimated_value": 10, "production_estimated_value": 3, "referent_region_businesses": ["Yakupura"], "donors_financing_institutions": ["Universidad San Francisco de Quito USFQ"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "There are no regulations regarding this crop.", "certifications": "Sello verde", "waste_management": "It is a direct example of a waste that is now giving a new use", "quality_risks_standards": "Possible cross contamination", "indigenous_people_logistics": "N/A", "permissions_access_resource": "N/A"}, "scalability": {"max_unit": "filters", "min_unit": "filters", "max_value": 500, "min_value": 200, "id_climate": 5, "required_skills": ["chemical engineering", "chemical engineering knowledge", "biochemistry", "chemistry", "engineering", "environmental engineering"], "required_supplies": ["polluted water", "industrial waste water", "ground water", "crude water"], "required_equipment": ["borosilicate columns", "pumps", "columns", "tanks"], "annual_availability": 252, "technical_scalability": "no", "economical_scalability": "no", "logistical_scalability": "no", "technical_scalability_challenges": "Moringa husk is available as residue in certain months. The scale is for rural purposes.", "economical_scalability_challenges": "N/A", "logistical_scalability_challenges": "Not yet"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Husks, which usually are left out in the fields, may help moring productors to sell this product for environmental remediation purposes increasing revenues.", "contributes_species_preservation": "Yes, the husk can be used to partially  substitute commonly used adsorbent and also for soil remediation purposed and sequester carbon, which helps mitigate green house gas effects.", "id_sustainable_development_goals": [6, 13, 8, 11], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": false}, "basic_information": {"id_trl_eu": 2, "id_location": 8, "common_names": ["moringa"], "biomass_class": "R", "id_source_type": 7, "id_source_class": 22, "id_source_sub_class": 33, "organic_material_name": "moringa husk", "producing_species_name": "moringa oleifera lam.", "current_negative_impact": "There are no known negative impacts regarding the production of moringa.", "brief_biomass_description": "It is originary from Asia, introduced in Ecuador in 2012.  It is known as a super food. Its seeds and leaves can be consumed daily to regulate blood pressure, reduce cholesterol, and even aid combat diabetes. Moringa seed oil can be used for cosmetic purposes. Moringa husk is available as a residue in Guayas, Ecuador.", "current_uses_or_transformations": ["Nutritional supplement", "moringa seed oil", "moringa almonds", "moringa dehydrated leaves"]}, "transformation_process": {"evidences": [{"evidence_url": "https://www.tandfonline.com/doi/full/10.1080/19397038.2020.1862350?tab=permissions&scroll=top", "publishing_year": 2020, "url_description": "Link of an article published in The International Journal of Sustainable Engineering from Taylor & Francis"}], "free_access": "idk", "licenses_emitted": "idk", "brief_description": "Moringa husk has been used as an adsorbent for batch processes and in filtration processes. It constitutes a green alternative for sustainable water purification in pristine and activated forms.", "patents_associated": "yes", "products_or_services": ["moringa husk filters", "moringa husk adsorbent"], "associated_pollutants": ["No"], "developed_technologies": ["water filtration", "lead adsorption"], "industrial_applications": ["Drinking water treatment", "industrial water treatment", "wastewater treatment"]}}	\N	PUBLISHED	6
159	user-007@example.invalid	2024-10-29 09:35:18.198-05	{"market": {"market_analysis": "MFSO occupies a niche position in the specialty oils market, with primary applications in cosmetics (40-50%), food (20-30%), and pharmaceuticals (15-20%). Current market prices range from $200-600/kg depending on volume and quality. The market shows strong growth potential (8-12% annually) driven by increasing demand for natural and sustainable ingredients, particularly in luxury cosmetics and functional foods. However, growth is constrained by limited supply, high production costs, and complex processing requirements. The market structure features few major producers with high entry barriers, suggesting opportunities for early movers who can establish reliable production and quality standards.", "structure_costs_analysis": "Direct Production Costs (per kg of oil)\\n\\nRaw Material Costs\\n\\nMiracle fruit seeds: $80-120/kg of seeds\\nCO2 consumption (including losses): $15-25/kg oil\\nOther consumables: $10-15/kg oil\\nEstimated seed-to-oil ratio: 8-12% yield\\n\\n\\nProcessing Costs\\n\\nEnergy consumption: $30-40/kg oil\\nLabor: $40-60/kg oil\\nEquipment maintenance: $20-30/kg oil\\nQuality control: $15-25/kg oil\\n\\n\\n\\nFixed Costs (Annual)\\n\\nCapital Investment\\n\\nEquipment depreciation: $50,000-100,000\\nFacility costs: $30,000-50,000\\nLaboratory equipment: $20,000-30,000\\nSafety systems: $10,000-20,000\\n\\n\\nOperational Overhead\\n\\nInsurance: $15,000-25,000\\nCertifications: $10,000-20,000\\nAdministrative costs: $20,000-30,000\\nTraining: $5,000-10,000\\n\\n\\n\\nCost Variables\\n\\nScale Factors\\n\\nProduction volume\\nFacility utilization rate\\nBatch size optimization\\nProcessing efficiency\\nEquipment capacity\\nLabor efficiency\\n\\n\\nMarket Factors\\n\\nRaw material availability\\nSeasonal variations\\nEnergy costs\\nLabor rates\\nRegulatory requirements\\nMarket demand\\n\\n\\n\\nTotal Cost Estimation\\n\\nSmall Scale Production (<100kg/year)\\n\\nProduction cost: $200-250/kg oil\\nOverhead allocation: $80-100/kg oil\\nTotal cost: $280-350/kg oil\\n\\n\\nMedium Scale Production (100-500kg/year)\\n\\nProduction cost: $150-200/kg oil\\nOverhead allocation: $50-70/kg oil\\nTotal cost: $200-270/kg oil\\n\\n\\nLarge Scale Production (>500kg/year)\\n\\nProduction cost: $120-150/kg oil\\nOverhead allocation: $30-50/kg oil\\nTotal cost: $150-200/kg oil\\n\\n\\nDu, L., Shen, Y., Zhang, X., Prinyawiwatkul, W., & Xu, Z. (2014). Antioxidant-rich phytochemicals in miracle berry (Synsepalum dulcificum) and antioxidant activity of its extracts. Food chemistry, 153, 279-284.\\n\\nThis paper discusses the chemical composition of miracle fruit\\nIncludes information about seed components\\nMethods of extraction discussed\\n\\n\\nGutiérrez, L. F., Ratti, C., & Belkacemi, K. (2008). Effects of drying method on the extraction yields and quality of oils from Quebec sea buckthorn (Hippophae rhamnoides L.) seeds and pulp. Food Chemistry, 106(3), 896-904.\\n\\nThough not specifically about miracle fruit, this paper provides comparable data on supercritical CO2 extraction\\nIncludes cost analysis for similar botanical extraction\\nTechnical parameters for supercritical extraction", "economical_estimated_unit": "mL", "economical_estimated_value": 1, "production_estimated_value": 250, "referent_region_businesses": ["Miracle Fruit Oil"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "The United States regulates access to biological and genetic resources. While not ratifying the Nagoya Protocol (international agreement for fair genetic resource sharing), U.S. researchers must follow regulations in their research countries. The Access and Benefit-sharing Clearing-House facilitates information exchange and connects users with providers. Regulations include review processes to protect endangered species, stakeholder consultation, and compliance with funding agency policies. Researchers must note that resource access doesn't grant automatic use of associated knowledge. They need to negotiate terms with stakeholders, obtain prior informed consent, and get approval from indigenous communities for traditional knowledge use. These measures ensure ethical resource use while protecting stakeholder rights and conservation efforts.", "certifications": "Organic Certification", "waste_management": "Sustainable management of miracle fruit seed waste after supercritical CO2 extraction offers multiple valorization opportunities that support circular economy principles. The spent seed material can be transformed into valuable agricultural inputs such as organic fertilizers, soil amendments, or biochar, improving soil health and reducing waste. Industrial applications include the recovery of remaining bioactive compounds, proteins, and fibers for use in various sectors. The waste can also be converted into bioenergy through biogas generation or biomass fuel production, contributing to renewable energy goals. These approaches not only minimize environmental impact through reduced waste disposal but also create additional revenue streams through value-added products. This comprehensive waste management strategy supports sustainable development by closing resource loops, reducing environmental impact, creating economic opportunities, and promoting resource efficiency in the production chain.", "quality_risks_standards": "The production of miracle fruit (Synsepalum dulcificum) seed oil via supercritical fluid extraction faces several quality risks throughout its production chain. These include processing risks such as temperature and pressure control issues, CO2 purity, and exposure time; raw material risks involving seed quality, moisture content, and preparation; and storage risks like oxidation, contamination, and packaging integrity. These risks can be mitigated through strict process controls, high-purity CO2 usage, proper seed quality specifications, appropriate storage conditions, validated extraction parameters, and regular quality testing.", "indigenous_people_logistics": "Local and indigenous communities are essential to miracle fruit production, combining traditional knowledge of cultivation, harvesting, and seed handling with modern processing methods. They primarily handle seed collection, plant cultivation, harvesting, and initial processing, while maintaining quality standards and storage practices. This involvement provides economic benefits through employment and local enterprise development, while preserving cultural heritage. However, these communities face challenges like limited resources, technical knowledge gaps, and market access difficulties. Success in MFSO production depends on supporting communities through training, financial access, market connections, and certification assistance. Integrating traditional expertise with modern extraction techniques requires fair trade practices and proper benefit-sharing to ensure community empowerment and sustainable development."}, "scalability": {"max_unit": "oz", "min_unit": "mL", "max_value": 32, "min_value": 50, "id_climate": 5, "required_skills": ["Understanding of pressure systems", "heat transfer principles", "fluid dynamics knowledge", "mass transfer operations", "process control expertise", "equipment operation proficiency", "laboratory analytical methods", "calibration techniques", "high-pressure system safety", "CO2 handling and monitoring", "emergency response procedures", "GMP understanding", "HACCP principles", "safety regulations compliance", "environmental regulations knowledge", "documentation management", "batch processing", "process optimization", "equipment troubleshooting", "preventive maintenance", "quality assurance", "production scheduling", "record keeping", "data analysis", "technical writing", "team coordination", "clear communication", "critical thinking", "root cause analysis", "decision making", "risk management", "chemical engineering degree or equivalent", "process technology certification", "safety certifications", "GMP training", "HACCP certification", "equipment-specific training"], "required_supplies": ["Food-grade CO2 (99.9% purity)", "dried miracle fruit seeds", "stainless steel mesh filters", "filter papers (0.22-0.45 μm)", "glass fiber filters", "amber glass collection vessels", "Teflon seals and gaskets", "food-grade cleaning solvents", "sanitizing agents", "lint-free wipes", "safety goggles", "heat-resistant gloves", "chemical-resistant gloves", "lab coats", "steel-toed safety shoes", "moisture meter", "pH meters", "temperature probes", "sample vials", "calibration standards", "logbooks", "airtight storage containers", "spare O-rings", "food-grade lubricants", "maintenance tools", "documentation materials"], "required_equipment": ["High-pressure extraction vessel (200-350 bar rated)", "CO2 storage tank", "CO2 pump (high-pressure capable)", "heat exchanger", "flow meters", "separator vessels", "pressure reduction valves", "temperature control systems", "oil collection vessels", "CO2 recycling system", "filter systems", "temperature sensors", "pressure gauges", "flow controllers", "data logging system", "stainless steel mesh filters", "safety relief valves", "emergency shutdown system", "CO2 monitoring equipment"], "annual_availability": 487, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "Scaling up supercritical CO2 extraction of miracle fruit seed oil faces several technical challenges. Primary concerns include pressure vessel limitations and non-linear cost increases at larger scales, alongside heat transfer issues that affect extraction efficiency. Flow dynamics become more complex in larger vessels, leading to potential channeling and uneven extraction. Process control challenges emerge in maintaining uniform conditions, managing pressure drops, and ensuring consistent separation efficiency. Operational complexities increase with material handling, longer cycle times, and maintenance requirements. The economic impact is significant, with high capital costs for pressure-rated equipment and increased operating expenses for CO2 recycling and energy consumption. These challenges often necessitate choosing between multiple smaller vessels versus single large vessels, implementing advanced control systems, and optimizing energy recovery methods.", "economical_scalability_challenges": "Scaling MFSO production requires substantial capital investment in specialized equipment and facilities, with high ongoing operational costs for CO2, energy, and maintenance. The limited market size and premium pricing affect revenue potential, while regulatory compliance and certification requirements add significant expenses. Raw material costs are volatile due to limited supply and seasonal availability. The long payback period and market uncertainties create financial risks, compounded by the need for working capital and risk management measures. Success requires careful balance of production capacity, market demand, and operational efficiency while maintaining quality standards.", "logistical_scalability_challenges": "Scaling up Miracle Fruit Seed Oil (MFSO) production faces significant logistical hurdles, primarily centered around raw material sourcing due to limited geographical availability and seasonal harvesting constraints. The long cultivation period (3-4 years) for new plants and limited commercial plantations create supply chain bottlenecks. Fresh fruit processing requires precise timing and proper storage conditions to prevent quality degradation. Production planning must navigate equipment availability, maintenance schedules, and resource allocation, while maintaining strict temperature control throughout the process. Quality control demands extensive laboratory testing and certification procedures. Distribution challenges include specialized packaging, temperature-controlled transportation, and compliance with varying international regulations. These challenges are compounded by the need to coordinate multiple stakeholders, manage inventory effectively, and optimize costs while maintaining product quality from seed to final distribution."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "The supercritical CO2 extraction of miracle fruit seed oil strongly contributes to circular economy principles through multiple pathways. The process itself is inherently circular, with CO2 being recycled and reused. The technology enables complete utilization of the miracle fruit: the pulp for food products, seeds for oil extraction, and spent materials for agricultural inputs or bioenergy. The clean extraction technology minimizes waste and environmental impact, while enabling recovery of multiple valuable compounds. The process creates opportunities for cross-industry integration, from food to cosmetics to pharmaceuticals, maximizing resource value. Additionally, the technology promotes sustainable practices through energy efficiency and waste reduction, contributing to a more circular agricultural and processing system.", "contributes_species_preservation": "Supercritical CO2 extraction of miracle fruit seed oil can positively contribute to species conservation and revalorization in several ways. The process creates high-value products from seeds, providing economic incentives for cultivation and preservation. This commercial viability encourages planned cultivation, reducing pressure on wild populations. The sustainable nature of CO2 extraction (solvent-free, environmentally friendly) aligns with conservation goals. However, success depends on implementing proper management strategies to prevent over-exploitation, maintain genetic diversity, and ensure benefits reach local communities involved in cultivation. The technology can support species preservation by making miracle fruit cultivation more economically viable while promoting sustainable practices.", "id_sustainable_development_goals": [12, 3], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 5, "id_location": 187, "common_names": ["Miracle Fruit Berry", "Miracle Frruit", "Miraculin"], "biomass_class": "R", "id_source_type": 1, "id_source_class": 1, "id_source_sub_class": 92, "organic_material_name": "miracle fruit berry seed", "producing_species_name": "Synsepalum Dulcificum", "current_negative_impact": "None.", "brief_biomass_description": "Miracle Fruit, native to West Africa and grown worldwide, contains miraculin that makes sour foods taste sweet. The fruit shows potential in medicine, gastronomy, and industry while promoting biodiversity. Its diverse applications support circular economy practices and resource efficiency.Each berry contains 1 seed from which the oil is extracted.", "current_uses_or_transformations": ["Miracle Fruit Berry Seed Oil", "Lyophilized Berries", "Tablets", "Shampoo", "Conditioner"]}, "transformation_process": {"evidences": [{"evidence_url": "https://pmc.ncbi.nlm.nih.gov/articles/PMC5774910/", "publishing_year": 2017, "url_description": "Paper \\"Effect of Miracle Fruit (Synsepalum dulcificum) Seed Oil (MFSO®) on the Measurable Improvement of Hair Breakage in Women with Damaged Hair\\" published in the Journal of Clinical and Aesthetic Dermatology shows the effectiveness in hair improvement (Del Campo et al. 2017) and cite that supercritial extraction method proposed by Del Valle & De la Fuente (2006) was used."}, {"evidence_url": "https://www.tandfonline.com/doi/abs/10.1080/10408390500526514", "publishing_year": 2006, "url_description": "Paper \\"Supercritical CO2 Extraction of Oilseeds: Review of Kinetic and Equilibrium Models\\" describes Mass transfer models on supercritical carbon dioxide (SC-CO 2 ) extraction of vegetable oils that may facilitate the scale-up of laboratory data for industrial design purposes."}], "free_access": "yes", "licenses_emitted": "idk", "brief_description": "Synsepalum dulcificum has gained interest in the cosmeceutical industry for its potential applications in skincare and cosmeceutical products. Miracle Fruit Seed Oil, rich in palmitic acid, exhibits excellent hair conditioning properties preventing breakage and damage. A non-toxic, environmenal supercritical extraction process is used.", "patents_associated": "yes", "products_or_services": ["Miracle Fruit Seed Oil"], "associated_pollutants": ["No"], "developed_technologies": ["Supercritical CO2 Extraction Process of Seed Oil"], "industrial_applications": ["Cosmeceuticals", "skincare products"]}}	\N	PUBLISHED	94
78	user-009@example.invalid	2022-11-29 16:34:33.995-05	{"market": {"market_analysis": "N/A", "structure_costs_analysis": "N/A", "referent_region_businesses": ["https://www.oxfa.eu/en/technology/"], "donors_financing_institutions": ["N/a"]}, "regulations": {"regulations": "Ecuadorian constitution", "certifications": "N/A", "waste_management": "Planst should be closer to the farm residues producers", "quality_risks_standards": "N/A", "indigenous_people_logistics": "The TEA was developed with biomass from el ORo, where not indigenous people are represented", "permissions_access_resource": "N/A"}, "scalability": {"max_unit": "tons", "min_unit": "tons", "max_value": 5000, "min_value": 1000, "id_climate": 5, "required_skills": ["Chemical engineer", "process engineer", "safety process development"], "required_supplies": ["Raw biomass residues", "solvents", "catalyst (HPA)"], "required_equipment": ["milling machine", "pressure reactor", "flash and extractive distillation"], "annual_availability": 2113, "technical_scalability": "no", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "raw material feed, products storage, solvent import, catalyst import", "economical_scalability_challenges": "import costs, social unstability", "logistical_scalability_challenges": "solvents import, catalyst cost"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "re-use of residues", "contributes_species_preservation": "Yes, revalorization into important intermediates on chemical industry", "id_sustainable_development_goals": [9], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 3, "id_location": 8, "common_names": ["cocoa"], "biomass_class": "R", "id_source_type": 2, "id_source_class": 7, "id_source_sub_class": 33, "organic_material_name": "cocoa husk", "producing_species_name": "Theobroma cacao L.", "current_negative_impact": "residues production without proper post-treatment", "brief_biomass_description": "Cocoa husk residues from agro-industry", "current_uses_or_transformations": ["chocolate", "cocoa powder", "liquor"]}, "transformation_process": {"evidences": [{"evidence_url": "https://doi.org/10.1007/s13399-021-01854-7", "publishing_year": 2021, "url_description": "Experimental oxidation of biomass residues, showing important Yields into the production of formic and acetic acid"}, {"evidence_url": "http://repositorio.usfq.edu.ec/handle/23000/11104", "publishing_year": 2019, "url_description": "USFQ repository"}], "free_access": "idk", "licenses_emitted": "idk", "brief_description": "Biomass oxidation into formic and acetic acids via homogeneous catalysis", "patents_associated": "yes", "products_or_services": ["Formic acid", "acetic acid"], "associated_pollutants": ["p-toluene sulfonic acid", "hexanol"], "developed_technologies": ["Selective catalytic oxidation", "\\"OxFA\\" process"], "industrial_applications": ["intermediate in chemical industry", "hydrogen carrier"]}}	\N	PUBLISHED	16
72	user-009@example.invalid	2022-11-23 15:36:58.44-05	{"market": {"market_analysis": "Approximately, 543 (CIF=490,759 USD) and 553 (CIF=618,080 USD) t of FA and AA are imported per year, respectively. Mainly traded from China, Germany and Sweden, and none of them coming from renewable processes.", "structure_costs_analysis": "An economic analysis determined a return of investment time lower than 5 years, which proves the feasibility of the project, with a sale price of USD 53.75 for 25 kg of Ace-tic Acid of 80% purity and USD 91.75 for 25 kg of Formic Acid 93% purity. This statement is also supported by the fact that NPV value is positive and IRR percent-age is higher than the interest rate proposed by investors or financial institutions. This project offers almost USD 600,000 in net benefit annually, which shows that the cash flow would not be a problem.", "economical_estimated_unit": "25 kg", "production_estimated_unit": "1000 tons", "economical_estimated_value": 91.75, "production_estimated_value": 3400000, "referent_region_businesses": ["https://www.oxfa.eu/en/technology/"], "donors_financing_institutions": ["N/A"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "Ecuadorian constitution", "certifications": "N/A", "waste_management": "N/A", "quality_risks_standards": "N/A", "indigenous_people_logistics": "The second study related to TEA, include agro-residues from El Oro, where not indigenpus people are represented", "permissions_access_resource": "N/A"}, "scalability": {"max_unit": "ton/year", "min_unit": "ton/year", "max_value": 5000, "min_value": 1000, "id_climate": 5, "required_skills": ["proccess enginer", "chemical engineer with experience in scale-up", "safety engineer with experience in pressure systems"], "required_supplies": ["solvents", "heteropolyacid catalyst"], "required_equipment": ["milling machine for reducing particle size", "drying machine for avoiding humidity", "actor for performing catalyst reoxidation", "flash distillation for separating catalyst and solvent", "mixer", "extractive distillation for deparating both products (formic and acetic acid)"], "annual_availability": 2145, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "no", "technical_scalability_challenges": "Raw material availabitliy --> contratcs with farm owners\\nSolvents import --> proper storage\\nPressure reactor --> proper safety methods", "economical_scalability_challenges": "Solvent imports: most solvent in the process are not available in the ecuadorian market. Variability of prices are also a problem.\\nMachine costs: most equipment shoould be imported from USA or China", "logistical_scalability_challenges": "Biomass availability: for large-scale production, residual biomass transportation and storage might be problem\\nProduct transportation: formic and acetic are used in many different industries, thus, a complex delivery system might be necessary\\nmaterials storage: formic and acetic require a controlled storage due to purity requirements"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "This process, reduce the high ammount of residues produce each year in the Ecuadorian agro", "contributes_species_preservation": "Yes, coffee husks residues can be used as raw materials for the production of important intermediates in chemical industry", "id_sustainable_development_goals": [9], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 3, "id_location": 8, "common_names": ["Coffee"], "biomass_class": "R", "id_source_type": 2, "id_source_class": 8, "id_source_sub_class": 33, "organic_material_name": "coffee husks", "producing_species_name": "Coffea arabica L.", "current_negative_impact": "Solid waste", "brief_biomass_description": "Residues from coffee industry", "current_uses_or_transformations": ["fuel in farms", "silage", "animal feed", "fermentation studies", "use as adsorbents"]}, "transformation_process": {"evidences": [{"evidence_url": "https://doi.org/10.1007/s13399-021-01854-7", "publishing_year": 2022, "url_description": "Published paper: Biomass Conv. Bioref. (Springer)"}, {"evidence_url": "http://repositorio.usfq.edu.ec/handle/23000/11104", "publishing_year": 2020, "url_description": "USFQ repository"}], "free_access": "idk", "licenses_emitted": "idk", "brief_description": "Biomass (coffee husks) chemical oxidation process for producing formic acid and acetic acid", "patents_associated": "yes", "products_or_services": ["formic acid", "acetic acid"], "associated_pollutants": ["p-toluene sulfonic acid", "hexanol", "trichloroethylene", "heteropolyacid"], "developed_technologies": ["catalytic oxidation using heteropolyacid catalyst and oxygen"], "industrial_applications": ["silage", "animal feed", "LOHC", "textile industry", "rubber industry"]}}	\N	PUBLISHED	13
86	user-020@example.invalid	2022-12-01 15:40:43.298-05	{"market": {"market_analysis": "NA", "structure_costs_analysis": "NA", "economical_estimated_value": 24, "production_estimated_value": 10, "referent_region_businesses": ["Ingelia"], "donors_financing_institutions": ["NA"]}, "regulations": {"regulations": "When using converted biomass as biofuel pellets, these fuels must met the emission requirements according to the European Ecodesign limits (The European Commission, 2015. COMMISSION REGULATION (EU) 2015/1185 of 24 April 2015 implementing Directive 2009/125/EC of the European Parliament and of the Council with regard to ecodesign requirements for solid fuel local space heaters).", "certifications": "Biofuel pellet must met the pellet quality requirements according to the European Pellet Council, 2015. ENplus Handbook – Part 3: Pellet Quality Requirements. European Pellet Council, Brussels, Belgium.", "waste_management": "Using biomass-based fuels can reduce the use of fossil fuels.", "quality_risks_standards": "High ash contents, which produces inorganic particulates when burned.", "indigenous_people_logistics": "Areas where trees are planted can be surrounded by indigenous locations.", "permissions_access_resource": "It depends on every country's laws, but mostly, when forest residues are used, it must be ensured that new trees are planted in the areas that were harvested."}, "scalability": {"max_value": 1000, "min_value": 100, "id_climate": 15, "required_skills": ["thermochemical conversion", "large-scale biomass conversion", "life cycle assessment", "wastewater treatment"], "required_supplies": ["Subcritical water injection (temperature range between 180-250°C)"], "required_equipment": ["Screw auger-based continuous reactor."], "annual_availability": 4095, "technical_scalability": "yes", "economical_scalability": "no", "logistical_scalability": "no", "technical_scalability_challenges": "Designing a continuous reactor for hydrothermal conversion, which contains a screw auger to simulate the pressure conditions obtained in laboratory scale (performed in batch operation with high-pressure reactors).", "economical_scalability_challenges": "No techno-economical analysis of this technology is clear when comparing to other technologies. Is it really profiteable?", "logistical_scalability_challenges": "The construction of the continuous reactor."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Valorization of the residual biomass from timber industry.", "contributes_species_preservation": "When mixing with other residual biomass (e.g. agroindustrial waste), it can be reduced the uncontrollable exploitation of forest biomass.", "id_sustainable_development_goals": [7, 9, 13], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 3, "id_location": 184, "common_names": ["Pine sawdust"], "biomass_class": "R", "id_source_type": 6, "id_source_class": 33, "id_source_sub_class": 84, "organic_material_name": "Sawdust", "producing_species_name": "Pinus radiata", "current_negative_impact": "There is a controversy about the carbon neutrality of sawdust since it has been widely labeled as carbon neutral; however, the reabsorption of carbon dioxide from sawdust combustion by other trees takes long periods of time, and assuming that new trees are planted. On the other hand, pollutant emissions are released immediately.", "brief_biomass_description": "Lignocellulosic waste from timber industry. Used as energy source for domestic heating and cooking.", "current_uses_or_transformations": ["Biofuel pellets"]}, "transformation_process": {"evidences": [{"evidence_url": "https://doi.org/10.1016/j.indcrop.2021.114219", "publishing_year": 2021, "url_description": "Hydrothermal carbonization of oat husk/pine sawdust mixtures to create biofuel pellets for household heating stoves."}, {"evidence_url": "https://doi.org/10.1016/j.biombioe.2021.106153", "publishing_year": 2021, "url_description": "Hydrothermal carbonization of rapeseed meal/pine sawdust mixtures to create biofuel pellets for household heating stoves."}], "free_access": "yes", "licenses_emitted": "idk", "brief_description": "Thermochemical conversion via hydrothermal carbonization, which means biomass is reacted in aqueous media. The aim is to upgrade the energy density of biomass (sawdust in this case).", "patents_associated": "idk", "products_or_services": ["Hydrochar pellets"], "associated_pollutants": ["Ash content", "nitrogen content"], "developed_technologies": ["Hydrothermal carbonization", "Pyrolysis", "Anaerobic digestion"], "industrial_applications": ["Boiler operation", "Gasification", "Pyrolysis"]}}	\N	PUBLISHED	24
117	user-027@example.invalid	2023-03-16 07:06:56.283-05	{"market": {"market_analysis": "The market for cellulose fibers extracted from pear peel has potential applications in the food, cosmetic, and healthcare\\nindustries. The fibers can be used as natural food additives, thickener, stabilizer, and as an ingredient in skincare\\nproducts due to its moisturizing and anti-aging properties. Additionally, the fibers can be used in wound dressings, drug\\ndelivery systems, and immunostimulant products. The demand for natural and sustainable products is growing globally,\\nbut challenges in scaling up the production process and ensuring consistent quality may impact growth. Further research\\nand development may enable the market for cellulose fibers extracted from pear peel to grow and offer sustainable\\nsolutions for various industries.", "structure_costs_analysis": "The structure cost analysis for the extraction of pear peel can be estimated as follows: the equipment cost is\\napproximately $50,000 for a lyophilizer, sonicator, gas extraction cabin, and centrifuge. The raw material cost is around\\n$16 per kg. The labor cost and overhead costs are not specified but can be estimated at around $200 and 10% of the\\ntotal production cost, respectively. Using these estimates, the total cost for the extraction of 1 kg of pear peel is around\\n$55,795.", "economical_estimated_unit": "1", "production_estimated_unit": "1", "economical_estimated_value": 16, "production_estimated_value": 16, "referent_region_businesses": ["Ceaori Inc Fiber", "Lean Technologies Ltd", "PaperFoam", "Blopak", "Fruitleather Rotterdam", "Ecovative Design"], "donors_financing_institutions": ["CEDIA"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "No, there are no regulations", "certifications": "To build and run a biomass treatment business in Ecuador, it is important to obtain critical certifications.\\nEnvironmental licenses from the Ministry of Environment are required to ensure compliance with environmental\\nregulations and standards.Quality certifications such as ISO 9001 can help improve operational efficiency and customer\\nsatisfaction.\\nSafety certifications such as ISO 14001 and OHSAS 18001 can help ensure compliance with safety regulations. Carbon\\ncredits can generate additional revenue streams and promote environmental sustainability.", "waste_management": "To manage the waste generated during the cellulose extraction process using solvents and chemicals several measures\\ncan be taken to attain sustainable development. These include recycling solvents, treating waste to remove harmful\\ncomponents, using waste as a source of energy, composting solid waste, and properly disposing of waste that cannot be\\nmanaged in other ways. By adopting these environmentally friendly practices, the impact of waste on the environment\\ncan be minimized, and sustainable development can be achieved.", "quality_risks_standards": "The use of pear peel in the obtention of cellulose fibers can cause quality risks because pear peel contains non-cellulosic components such as hemicelluloses, lignin, pectin, and extractives that can affect the quality and properties of\\nthe cellulose fibers obtained. These components can interfere with the chemical and physical processes used to extract\\nand refine the cellulose fibers, resulting in lower yields, reduced purity, and lower quality fibers.", "indigenous_people_logistics": "Indigenous people in Ecuador play a significant role in pear production in the highland regions. Tungurahua is the\\nprovince where the largest amount of pears is grown in Ecuador. It ranks first with 1,110 hectares. It is followed by the\\nprovinces of Cotopax, Azuay and Cañar. The main Many communities rely on pear production for income and\\nsubsistence. Indigenous farmers have developed traditional knowledge and sustainable farming practices related to pear\\ncultivation. Indigenous community members promote agroecology and environmental care in Tungurahua.", "permissions_access_resource": "No, there is no law or regulation in Ecuador."}, "scalability": {"max_unit": "1", "min_unit": "1", "max_value": 16, "min_value": 16, "id_climate": 8, "required_skills": ["lab technician", "experience in scale-up processes", "knowledge of analytical techniques", "FTIR", "XRD", "SEM", "Familiarity with green chemistry"], "required_supplies": ["pear peel", "organic solvents", "acid solution", "base solution", "chlorine", "distilled water"], "required_equipment": ["sonicator", "lyophylizer", "refrigerator", "centrifuge"], "annual_availability": 3711, "technical_scalability": "no", "economical_scalability": "no", "logistical_scalability": "no", "technical_scalability_challenges": "However, scaling up this process presents technical challenges, including environmental concerns related to the use of solvents and the high energy and time required for the lyophilization step. Possible solutions include using green solvents, optimizing the process parameters, and exploring alternative dying techniques.", "economical_scalability_challenges": "There are several scalability challenges that need to be addressed, such as the cost of organic solvents and chemicals used in the reaction and bleaching steps, as well as the energy-intensive liofilization step. To overcome these challenges, possible solutions include exploring alternative solvents, optimizing reaction conditions, using alternative bleaching agents, and exploring alternative drying methods.", "logistical_scalability_challenges": "The logistical scalability challenges includes solvent and chemical availability, energy and water consumption, and equipment and infrastructure. To address these challenges, possible alternatives include using sustainable and environmentally friendly extraction methods, implementing energy and water efficiency measures, and exploring modular or flexible production systems."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "The cellulose extraction of pear peel biomass can contribute to the circular economy in several ways. Firstly, it can help reduce waste by utilizing a waste product that would otherwise be discarded. Secondly, the extracted cellulose can be used to produce various products, such as biodegradable materials or textiles, which can then be recycled or reused at the end of their useful life. This helps to promote the reuse of materials and reduce the reliance on non-renewable resources. Additionally, the cellulose extraction process itself can be optimized to reduce waste and promote energy efficiency, further contributing to the circular economy.", "contributes_species_preservation": "By utilizing a waste product such as pear peel, which would otherwise be discarded, the extraction process can help reduce waste and promote sustainability. Additionally, the cellulose extracted from the pear peel can be used for various applications, such as the production of biodegradable materials, which can help reduce the use of non-renewable resources and promote eco-friendliness. Overall, while the cellulose extraction process itself may not directly impact the conservation or preservation of the species, it can contribute to sustainable practices and promote the revalorization of waste products.", "id_sustainable_development_goals": [12, 9, 3], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 3, "id_location": 8, "common_names": ["Pear"], "biomass_class": "N", "id_source_type": 2, "id_source_class": 25, "id_source_sub_class": 19, "organic_material_name": "Pear peel", "producing_species_name": "Pyrus communis", "current_negative_impact": "Not using pear peel can have negative environmental impacts related to waste and resource use. Discarded pear peels can contribute to landfill space and greenhouse gas emissions, while wasting resources used to produce and transport the pears.", "brief_biomass_description": "The pear peel is the thin, smooth, and edible outer layer of the pear fruit. It is rich in fiber, vitamins, and antioxidants, and contains sugars and volatile compounds that give it its distinct properties. The pear peel is primarily composed of plant-based structural carbohydrates such as cellulose, hemicellulose, and lignin.", "current_uses_or_transformations": ["Jams", "jellies", "flavors", "supplements", "animal feeds"]}, "transformation_process": {"evidences": [{"evidence_url": "https://repositorio.ucp.pt/handle/10400.14/25960", "publishing_year": 2018, "url_description": "This study evaluated the potential of pineapple peel as a source of cellulose nanocrystals. The peels were purified and bleached to remove pigments, lipids, and hemicellulose."}], "free_access": "no", "licenses_emitted": "idk", "brief_description": "The cellulose extraction process involves preparing the sample, grinding, and separating components using organic solvents. An acid and base bath removes contaminants and chlorine bleaching increases purity. Lyophilization removes moisture, producing pure cellulose powder.", "patents_associated": "yes", "products_or_services": ["Cellulose fibers"], "associated_pollutants": ["chlorinated organic compounds", "residual solvents"], "developed_technologies": ["grinding", "organic solvent", "acid and base hydrolysis", "lyophilization", "bleaching"], "industrial_applications": ["biocomposites", "food additives", "paper", "packaging", "wound dressing", "immunostimulants"]}}	\N	PUBLISHED	52
141	user-129@example.invalid	2023-03-28 18:53:07.941-05	{"market": {"market_analysis": "Reduce importation of paper by producing locally.\\nMore non-wood cellulose paper is needed to reduce logging and transportation costs.\\nLocal communities can benefit from collection and job creation from paper manufacture.", "structure_costs_analysis": "Profitability = (Paper products revenue) + (relevant byproducts revenue) + (saved electric power cost) + (saved steam cost)] − [(unit − level activity cost : total material cost + total expense + total direct labour cost + total machine cost) + (batch − level activity cost) + (product − level activity cost) + (total facility − level activity cost) + environmental management cost]", "economical_estimated_unit": "1000", "production_estimated_unit": "1000", "economical_estimated_value": 1000000, "production_estimated_value": 500000, "referent_region_businesses": ["Biofutura", "Lifepack", "Chic Leaf", "Releaf"], "donors_financing_institutions": ["FAO"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "N/A", "certifications": "N/A", "waste_management": "Spent liquor must be treated and evaporate water to reduce the volume before environmental release.", "quality_risks_standards": "Incomplete removal of lignin from the leaf veins can lead to yellowing of the paper.\\nSmooth surfaces needed for drying for uniform surface of paper.", "indigenous_people_logistics": "Farmers and locals can cut down the leaves and call and arrange for collection. This requires less transportation costs than logging.", "permissions_access_resource": "No"}, "scalability": {"max_unit": "30 kg", "min_unit": "100 kg", "max_value": 100, "min_value": 100, "id_climate": 5, "required_skills": ["Paper making"], "required_supplies": ["NaOH", "HCl", "household bleach", "30% hydrogen peroxide"], "required_equipment": ["Shredder", "boiler", "filtration system", "paper making machinery"], "annual_availability": 4095, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "Moulds for pressing paper pulp into food containers and addition of wet strength additives", "economical_scalability_challenges": "Lack of equipment and paper pulp Mills in LAC countries.", "logistical_scalability_challenges": "Equipment and factories for efficiency"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "There is a need for more non-wood cellulose to supplement wood pulp. This prevents logging, deforestation, loss of habitats and loss of biodiversity. The cellulose can also be used to make nanocrystalline cellulose which has a number of applications in food, pharmaceutical, medical industries and for wastewater treatment and nanocomposite materials.", "contributes_species_preservation": "Yes", "id_sustainable_development_goals": [9, 11, 12], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 1, "id_location": 62, "common_names": ["Banana", "fig"], "biomass_class": "N", "id_source_type": 1, "id_source_class": 33, "id_source_sub_class": 37, "organic_material_name": "Banana leaves", "producing_species_name": "Musa sp", "current_negative_impact": "Burning foliage, transportation costs", "brief_biomass_description": "Waste foliage of banana trees", "current_uses_or_transformations": ["Bananas are harvested once for their fruit and the tree is cut down and discarded."]}, "transformation_process": {"evidences": [{"evidence_url": "https://doi.org/10.1038/s41598-021-90903-2", "publishing_year": 2021, "url_description": "Bar-Shai, N., Sharabani-Yosef, O., Zollmann, M. et al. Seaweed cellulose scaffolds derived from green macroalgae for tissue engineering. Sci Rep 11, 11843 (2021). https://doi.org/10.1038/s41598-021-90903-2"}], "free_access": "idk", "licenses_emitted": "no", "brief_description": "Shred leaves and weigh\\nAdd 4% NaOH in a 1:10 ratio and heat around 80°C for 2h.\\nStrain, rinse with water and repeat.\\nNeutralize liquor with HCl. Steam can operate boilers. Residue can be used for fertilizer.\\nAdd 1.7% bleach (dilute bleach 1:1) for 1h. Strain and repeat.\\nAdd 5% hydrogen peroxide. \\nSieve, rinse with water, blend, dry at 80°C.", "patents_associated": "no", "products_or_services": ["Paper"], "associated_pollutants": ["Waxes", "lignin"], "developed_technologies": ["Valorization using alkali"], "industrial_applications": ["Packaging"]}}	\N	PUBLISHED	76
161	user-192@example.invalid	2024-11-05 09:09:39.923-05	{"market": {"market_analysis": "The global microfibrillated cellulose fiber industry will expand significantly by 14.80% Compound Annual Growth Rate (CAGR) between 2023 and 2030. The demand for microfibrillated cellulose fiber is rising due to rising investment by key players. North America will continue to lead, whereas the European microfibrillated cellulose fiber market will experience the most substantial growth until 2030.\\nSource: https://www.cognitivemarketresearch.com/microfibrillated-cellulose-fiber-market-report", "structure_costs_analysis": "Techno-Economic Considerations on Nanocellulose’s Future Progress: A Short Review\\nhttps://www.mdpi.com/2227-9717/11/8/2312", "economical_estimated_unit": "kg", "production_estimated_unit": "kg", "economical_estimated_value": 7.46, "production_estimated_value": 3.44, "referent_region_businesses": ["Borregaard Chemicals Company", "Norske Skog ASA", "Valmet"], "donors_financing_institutions": ["BID", "International Technical Assistance", "bilateral organizations", "Corporación Financiera Nacional"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "The Ministry of Environment, Water and Ecological Trasition is working in the regulations of the sustainable use of bioresources", "certifications": "Certifications such as Green Deal, Fairtarde and other international certifications are needed if the exportation of MFC is desired.", "waste_management": "The process of MFC production may have liquid wastes (acid hydrolysis, alkalie hydrolisys, bleaching tretament, washing water, etc.), therefore, iti s important to have a save and clea management of these liquids.", "quality_risks_standards": "The initial moisture content of the raw material is very important when working with organic matter. High mositure contents (> 80%) will require a drying process to avoid biodegradation (molding, fungi, etc). This can decrease the yield of the process and compromise the quality of the final product (MFC).", "indigenous_people_logistics": "The local communities will play a very importat role in the production of MFC from cocoa pod husks, specially in the production and collection of these bioresidues. The production of MFC fro agri/wastes will need labour from local peple, creating new jobs and new income and incrementing their quality of life, access to education for their children and an overall better standard of living.", "permissions_access_resource": "No, since it is a waste"}, "scalability": {"max_unit": "ton/yr", "min_unit": "Kg/d", "max_value": 2000, "min_value": 5.8, "id_climate": 5, "required_skills": ["Technical (chemical/physical treatments)", "practical skills (equip. handling&operation)", "R&D skills (interdisciplinary)"], "required_supplies": ["distilled water", "ethanol", "oxalic acid", "NaOH reagent", "bleaching solution"], "required_equipment": ["Extractor", "autoclave", "filtration unit", "ultrasonicator", "homogenizer", "freszee-dryer", "characterization equipment"], "annual_availability": 2079, "technical_scalability": "no", "economical_scalability": "no", "logistical_scalability": "no", "technical_scalability_challenges": ". Need of larger and more sophisticated equipment for a large process optimization\\n. Funds for buying the equipment, for buildig the infrastructure\\n. Global market demand for a sustainable material such as MFC from agri-industrial wastes", "economical_scalability_challenges": "- Expensive large equipment\\n- Finding funds for the development of basic infrastructure\\n- Finding skilled technicians in local communities", "logistical_scalability_challenges": "- Feedstocks collection and transportation mey be costly due to constrains in geographical locations of the raw material\\n- It may require a lot of labour\\n- The transportation and storage of MFC may be expensive"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Yes, adding value to a bioresidue from cocoa/chocolate industry will contribute to the CE as it will increases the rentability of the industry. Additionally, this process will contribute to the reduction of wastes from the environment and will minimize their nagative impact.", "contributes_species_preservation": "Yes, MFC production would contribute to the conservation and revalorization of the resource. The generation of a new value chain in cocoa/chocolate industry could also generate new income  to the industry as well as to the local people.", "id_sustainable_development_goals": [8, 9, 15, 12, 11], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 2, "id_location": 8, "common_names": ["cocoa"], "biomass_class": "R", "id_source_type": 2, "id_source_class": 7, "id_source_sub_class": 33, "organic_material_name": "Cocoa pod husks", "producing_species_name": "Theobroma cacao L.", "current_negative_impact": "Agri-industrial residues production without proper management or post-treatment", "brief_biomass_description": "Cocoa pod husk residues from agro-industrial processing", "current_uses_or_transformations": ["chocolate", "cocoa powder", "liquor"]}, "transformation_process": {"evidences": [{"evidence_url": "https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue", "publishing_year": 2023, "url_description": "https://www.cell.com/heliyon/fulltext/S2405-8440(23)04466-3?_returnURL=https%3A%2F%2Flinkinghub.elsevier.com%2Fretrieve%2Fpii%2FS2405844023044663%3Fshowall%3Dtrue"}], "free_access": "idk", "licenses_emitted": "no", "brief_description": "Ground CPH was Soxhlet extracted (extractive-free), followed by oxalic acid hydrolysis, diluted alkaline hydrolysis, and bleaching pre-treatments to producing microfibrillated cellulose (MFC). A Response Surface Methodology was used to optimize the hydrolysis reaction (between 110 and 125 ◦C, 30–90 min at 5–10% (w/v) oxalic acid concentration).", "patents_associated": "yes", "products_or_services": ["Microfibrillated cellulose"], "associated_pollutants": ["Traces of hemicelluloses and lignins"], "developed_technologies": ["Mild acid hydrolysis usig an organic acid", "and steam explosion treatment"], "industrial_applications": ["Biomedical", "bioplastics", "packing and packaging", "3D printing", "flexible electronics", "automotive parts and pieces", "construction applications"]}}	\N	PUBLISHED	96
162	user-192@example.invalid	2024-11-05 12:37:00.522-05	{"market": {"market_analysis": "Value Per Unit\\nThe economic value of eucalyptus leaf extract is determined by market prices and production efficiency. Prices for eucalyptus leaf extract can vary widely based on quality and extraction methods (conventionl or organic).\\nMarket Prices: Global market prices for eucalyptus essential oils range from $16 to $44 per kg for conventional oils, while organic oils can fluctuate between $45 to $135 per kg. \\nYield Estimates: The extract yield from eucalyptus leaves is typically expressed in terms of oil yield per area over time. Yields can range from 2 to 4 kg of pure essential oil from 200 kg of foliage during distillation runs.\\nThe economic value of eucalyptus oil depends on its application in various industries, including pharmaceuticals, cosmetics, aromatherapy, flavor ans odors in household products, contributing to its demand and price stability in the market.", "structure_costs_analysis": "The total production cost of leaf eucalyptus extract could include capital investmets, and operational costs (direct and indirect costs). Direct costs could include raw materials (eucalyptus leaves), labor, and utilities, while indirect costs include overheads such as maintenance, administrative expenses, and financing costs.\\nRaw Material Costs: Raw material consumption, material flow, and material balance\\nLand and site costs: civil works, equpment cost, auxiliary equipment, engineerig and consulting charges, working capital\\nVariable costs: raw material, utilities\\nFixed costs: labor and wages, overhead expenses, maintenance charges.\\n\\nEconomic Value Per Unit Estimation\\nThe economic viability of eucalyptus extract production shoul consider several factors:\\nReturn on Investment (ROI): Economic analyses often calculate ROI based on net profits generated against total investment costs. For example, the total plant cost (TPC) combines both direct and indirect costs to provide a comprehensive view of financial viability.\\nPayback Period: This metric assesses how long it will take for an investment to pay off through generated profits. Shorter payback periods indicate more favorable economic conditions for producers.\\n\\nhttps://www.procurementresource.com/cost-analysis/eucalyptus-oil-production-process-from-eucalyptus-plant\\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/pdf/41598_2023_Article_40632.pdf", "economical_estimated_unit": "kg", "production_estimated_unit": "kg", "economical_estimated_value": 44, "production_estimated_value": 16, "referent_region_businesses": ["Young Living Essential Oils", "doTERRA International", "Plant Therapy", "Healing Solutions", "Edens Garden"], "donors_financing_institutions": ["BID", "International Technical Assistance", "bilateral organizations", "Corporacion Financiera Nacional"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "Regulations are administered by the Ministry of Evironment, Water and Ecological Transition of Ecuador.", "certifications": "International certifications including the Green Deal agreement, and FairTrade are recommended.", "waste_management": "Eucalyptus leaves that are rich in valuable compounds can be fully utilized across various processes, reducing waste and increasing overall profitability. For example, by-products from essential oil extraction can be further processed into other valuable chemicals or used as biomass for energy production.", "quality_risks_standards": "The quality of raw materials significantly impacts the scalability of eucalyptus extract production, influencing both the efficiency of extraction processes and the quality of the final products. The key aspects of how raw material quality affects scalability:\\n- Composition of Eucalyptus Leaves: Eucalyptus leaves' chemical composition varies among species and even within individual trees, affecting the yield and quality of extracted compounds.\\n- Freshness and Processing\\nThe freshness of eucalyptus leaves at the time of processing is crucial. Generally, fresh leaves contain higher concentrations of essential oils and other bioactive compounds compared to older or dried leaves.\\n- Environmental Factors\\nEnvironmental conditions during cultivation, such as soil quality, climate, and water availability, directly influence the growth and chemical profile of eucalyptus trees.\\n- Harvesting Techniques\\nThe methods used for harvesting eucalyptus leaves can also affect their quality.", "indigenous_people_logistics": "Indigenous and local communties play and important role, specially in the production, collection and transportation of great volumes of eucalyptus leaves from the forest/crops areas to the extraction plant. Also in the transformation process, handlig the equipment and the wastes of the Eucalyptus leaf extract processing.", "permissions_access_resource": "Yes, a permit for bioresource management from the Ministry of Evironment, Water and Ecological Transition of Ecuador is needed."}, "scalability": {"max_unit": "ton of fresh folliage (continuous processing system)", "min_unit": "kg/run, yielding 2-4 kg pure eucalyptus oil in 40 min", "max_value": 2.5, "min_value": 200, "id_climate": 3, "required_skills": ["Technical (chemical/physical treatments)", "practical skills (equip. handling&operation)", "R&D skills (interdisciplinary)"], "required_supplies": ["distilled water", "ethanol", "green solvents", "supercritical fluids"], "required_equipment": ["Extractor", "hydrodistillator", "filtration unit", "ultrasonicator", "microwave oven", "supercritcal extraction equipment"], "annual_availability": 4095, "technical_scalability": "no", "economical_scalability": "no", "logistical_scalability": "no", "technical_scalability_challenges": "Collecting and quality control of eucalyptus leaves\\n- Storage of great volumes of eucalyptus leaves\\n- Size reduction of great volumes of eucalyptus leaves\\n- Acquisition of larger equipment for scaling up extraction process (Larger equipment must maintain efficiency while handling increased volumes, which requires adaptation of existing technologies)\\n- Monitoring and controlling the process parameters (temperature, pressure, and flow rates)", "economical_scalability_challenges": "Cost Analysis: the cost-effectiveness of different extraction methods should be evaluated. High initial investments in equipment and ongoing operational costs must be justified by market demand and pricing for the final products.\\n\\nEconomic potential of essential oil production from New Zealand-grown Eucalyptus bosistoana:\\nhttps://pmc.ncbi.nlm.nih.gov/articles/PMC10462639/", "logistical_scalability_challenges": "- Leaves collection, transportation and storage\\n- Quality control of eucalyptus extracts\\n- Storage and transportation of leaf eucalyptus extract"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Yes, using residues from eucalyptus forest/crop management contributes to the CE, promoting a sustiaable use of an acgricultural/crop waste and minimizing the use of antibiotics produced by microorganisms tha can be harmful or can produce resistence to bacterial pathogens.", "contributes_species_preservation": "Yes, conventional antibiotics in the environment can generate bacterial resistance genes, decrease microbial diversity, and can be toxic to some animals such as fish and invertebrates. Meanwhile, natural antibacterials are more eco-friendly alternatives.", "id_sustainable_development_goals": [8, 3, 9, 15, 12, 11], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": false}, "basic_information": {"id_trl_eu": 1, "id_location": 8, "common_names": ["eucalyptus"], "biomass_class": "N", "id_source_type": 2, "id_source_class": 25, "id_source_sub_class": 26, "organic_material_name": "eucalyptus leaves", "producing_species_name": "Eucalyptus globulus", "current_negative_impact": "N/A", "brief_biomass_description": "Eucalyptus leaves constitute raw and cheap materials with well-known antimicrobial activity, which are not commonly used in the aquaculture industry, thus constituting a source of antimicrobial agents for a new potential sustainable economy for the Ecuadorian market.", "current_uses_or_transformations": ["Eucalyptus leaf extracts are commonly used as natural antibacterials."]}, "transformation_process": {"evidences": [{"evidence_url": "https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126", "publishing_year": 2024, "url_description": "protocolo://servidor:puerto/directorio/pagina \\nJournal PlusOne/original article/id=10.1371/30"}], "free_access": "idk", "licenses_emitted": "no", "brief_description": "Eucalyptus leaf extracts are evaluated as antimicrobial agents against Vibrio spp., a common bacteria that is affecting the shrimp aquaculture industry.", "patents_associated": "no", "products_or_services": ["Antibacterial extracts against Vibrio parahaemolyticus and V. cholerae biofilms from shrimp industry"], "associated_pollutants": ["Some toxicological test of shrimp are necessary to evaluate before the use of eucalyptus extracts"], "developed_technologies": ["Eco-alternative treatments for shrimp industry through Eucalyptus and Guava extracts for a sustainable economyhttps://journals.plos.org/plosone/article?id=10.1371/journal.pone.0304126"], "industrial_applications": ["Aromatherapy", "natural extracts to reduce the use of conventional antibiotics with negative impact on the environment."]}}	\N	PUBLISHED	97
168	user-198@example.invalid	2025-03-10 11:23:08.132-05	{"market": {"market_analysis": "The demand for sustainable textiles is increasing due to environmental regulations and consumer awareness, Competitiveness depends on cost-efficiency, quality, and scalability, Market entry opportunities exist in eco-fashion, biodegradable packaging, and technical textiles.", "structure_costs_analysis": "A breakdown of costs includes: Raw material procurement (cogollo collection), Processing (fiber extraction, treatment, blending with cotton), Labor and logistics, Energy and water usage, Equipment maintenance.", "production_estimated_unit": "Metro Lineal", "production_estimated_value": 32, "referent_region_businesses": ["Pyratex", "Piñatex", "Ananas Anam", "Orange Fiber"], "donors_financing_institutions": ["Potential Donors and Financing Institutions: CI Ventures", "NESsT", "BID Lab", "Regenerative Fund", "Kering Fund for Nature", "Inditex Sustainability Innovation Fund", "as well as other fashion brand funds supporting sustainable textile initiatives."], "production_estimated_currency": 30}, "regulations": {"regulations": "Textile industry safety and environmental standards", "certifications": "N/A", "waste_management": "Circular solutions can be applied to textile end-of-life management (recycling, composting).", "quality_risks_standards": "Variability in fiber quality due to environmental conditions, Processing inconsistencies affecting textile quality, Contaminants in raw materials affecting final product quality.", "indigenous_people_logistics": "Local and indigenous communities play a key role in sourcing Chelyocarpus Ulei sustainably. This initiative supports community-based economies and incentivizes conservation.", "permissions_access_resource": "Certification of Origin"}, "scalability": {"max_unit": "kg", "min_unit": "kg", "max_value": 4000, "min_value": 100, "id_climate": 5, "required_skills": ["Expertise in fiber extraction and processing from Chelyocarpus Ulei", "Knowledge in textile blending techniques (fiber-cotton integration)", "Operation of machinery for fiber refinement spinning and weaving", "Experience in quality control to ensure consistency in fiber properties", "Logistics and supply chain management for biomass collection and distribution."], "required_supplies": ["Fresh Chelyocarpus Ulei leaf bud", "water and energy for the cleaning and fiber transformation processes", "etc."], "required_equipment": ["Tools for harvesting and cutting the Chelyocarpus Ulei leaf bud", "machines for the treatment and refinement of the fibers", "including drying and conditioning systems", "blending and carding equipment for integration with cotton", "spinning machines and industrial looms for the production of the final textile material."], "annual_availability": 4095, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "Optimization of the leaf extraction process to increase efficiency without compromising fiber quality.", "economical_scalability_challenges": "Market acceptance and consumer demand for sustainable textiles, Competition with synthetic and established natural fibers in pricing and performance.", "logistical_scalability_challenges": "Ensuring a consistent supply of high-quality Chelyocarpus Ulei biomass, Developing efficient harvesting and transportation networks while maintaining sustainability, Storage and preservation of raw material to prevent degradation before processing, Infrastructure investments required for large-scale fiber processing."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Yes, this transformation aligns with circular economy principles by repurposing biomass that would otherwise be discarded, extending material lifecycles, and reducing dependence on synthetic fibers. Additionally, it integrates sustainable harvesting and recycling practices within the textile industry.", "contributes_species_preservation": "Yes, the transformation process helps conserve Chelyocarpus Ulei by utilizing its leaf bud instead of cutting down the entire tree, ensuring plant regeneration. It also promotes sustainable harvesting practices that maintain ecosystem balance and generate economic value, revalorizing the species.", "id_sustainable_development_goals": [12, 13, 15], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 4, "id_location": 79, "common_names": ["Bombonaje", "Sacha Aguajillo"], "biomass_class": "N", "id_source_type": 11, "id_source_class": 34, "id_source_sub_class": 37, "organic_material_name": "Chelyocarpus Ulei", "producing_species_name": "Bombonaje - Chelyocarpus Ulei", "current_negative_impact": "Lack of knowledge about sustainable management. Possible population reduction if overexploited.", "brief_biomass_description": "Chelyocarpus ulei is a single-stemmed palm reaching 1 to 8 meters in height, with fan-shaped leaves up to 1.5 meters in diameter. It is found in tropical rainforests.", "current_uses_or_transformations": ["Traditionally the stems are burned and the ashes are used as a salt substitute", "Potential use in bioplastics and biodegradable paper."]}, "transformation_process": {"evidences": [], "free_access": "yes", "licenses_emitted": "idk", "brief_description": "The process developed by Neofibers is based on the extraction of the Chelyocarpus Ulei leaf bud to transform it into fibers. These fibers are then treated and blended with cotton for the production of sustainable yarns and fabrics. The process uses both conventional and novel production textile processes to make it possible.", "patents_associated": "no", "products_or_services": ["Ecological yarns and fabrics from natural Bomnonaje fibers."], "associated_pollutants": ["The presence of contaminants in the biomass such as pesticides or heavy metals can affect the quality of the fibers obtained", "In addition exposure to excessive moisture or microorganisms can degrade the raw material prior to processing."], "developed_technologies": ["The process begins with the harvesting and selection of the Chelyocarpus Ulei leaf bud followed by the manual extraction of its fibers", "These fibers are treated to improve their quality and strength", "They are blended with cotton for the production of yarns which are subsequently transformed into sustainable and biodegradable fabrics."], "industrial_applications": ["Textile industry (sustainable fashion and ecological textiles)", "Development of biodegradable fabrics to replace synthetic materials."]}}	\N	PUBLISHED	103
167	user-198@example.invalid	2025-03-10 10:58:17.556-05	{"market": {"market_analysis": "The demand for sustainable textiles is increasing due to environmental regulations and consumer awareness, Competitiveness depends on cost-efficiency, quality, and scalability, Market entry opportunities exist in eco-fashion, biodegradable packaging, and technical textiles.", "structure_costs_analysis": "A breakdown of costs includes: Raw material procurement (cogollo collection), Processing (fiber extraction, treatment, blending with cotton), Labor and logistics, Energy and water usage, Equipment maintenance", "production_estimated_unit": "Metro Lineal", "production_estimated_value": 32, "referent_region_businesses": ["Pyratex", "Piñatex", "Ananas Anam", "Orange Fiber"], "donors_financing_institutions": ["Potential Donors and Financing Institutions: CI Ventures", "NESsT", "BID Lab", "Regenerative Fund", "Kering Fund for Nature", "Inditex Sustainability Innovation Fund", "as well as other fashion brand funds supporting sustainable textile initiatives."], "production_estimated_currency": 30}, "regulations": {"regulations": "Textile industry safety and environmental standards", "certifications": "N/A", "waste_management": "Circular solutions can be applied to textile end-of-life management (recycling, composting).", "quality_risks_standards": "Variability in fiber quality due to environmental conditions, Processing inconsistencies affecting textile quality, Contaminants in raw materials affecting final product quality.", "indigenous_people_logistics": "Local and indigenous communities play a key role in sourcing Astrocaryum Chambira sustainably. This initiative supports community-based economies and incentivizes conservation.", "permissions_access_resource": "Certification of Origin"}, "scalability": {"max_unit": "kg", "min_unit": "kg", "max_value": 4000, "min_value": 100, "id_climate": 5, "required_skills": ["Expertise in fiber extraction and processing from Astrocaryum Chambira", "Knowledge in textile blending techniques (fiber-cotton integration)", "Operation of machinery for fiber refinement spinning and weaving", "Experience in quality control to ensure consistency in fiber properties", "Logistics and supply chain management for biomass collection and distribution."], "required_supplies": ["Fresh Astrocaryum Chambira leaf bud", "water and energy for the cleaning and fiber transformation processes", "etc."], "required_equipment": ["Tools for harvesting and cutting the Astrocaryum Chambira leaf bud", "machines for the treatment and refinement of the fibers including drying and conditioning systems", "blending and carding equipment for integration with cotton", "spinning machines and industrial looms for the production of the final textile material."], "annual_availability": 4095, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "Optimization of the leaf extraction process to increase efficiency without compromising fiber quality.", "economical_scalability_challenges": "Market acceptance and consumer demand for sustainable textiles, Competition with synthetic and established natural fibers in pricing and performance.", "logistical_scalability_challenges": "Ensuring a consistent supply of high-quality Astrocaryum Chambira biomass, Developing efficient harvesting and transportation networks while maintaining sustainability, Storage and preservation of raw material to prevent degradation before processing, Infrastructure investments required for large-scale fiber processing."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Yes, this transformation aligns with circular economy principles by repurposing biomass that would otherwise be discarded, extending material lifecycles, and reducing dependence on synthetic fibers. Additionally, it integrates sustainable harvesting and recycling practices within the textile industry.", "contributes_species_preservation": "Yes, the transformation process helps conserve Astrocaryum Chambira by utilizing its leaf bud instead of cutting down the entire tree, ensuring plant regeneration. It also promotes sustainable harvesting practices that maintain ecosystem balance and generate economic value, revalorizing the species.", "id_sustainable_development_goals": [15, 12, 13], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 4, "id_location": 79, "common_names": ["Chambira"], "biomass_class": "N", "id_source_type": 11, "id_source_class": 33, "id_source_sub_class": 37, "organic_material_name": "Natural Biomass", "producing_species_name": "Chambira - Astrocaryum chambira", "current_negative_impact": "Overexploitation without adequate reforestation. Loss of biodiversity in their habitat due to deforestation.", "brief_biomass_description": "Astrocaryum chambira is a spiny palm that can reach up to 25 meters in height. Its young leaves provide high quality fibers used in the production of handicrafts such as nets, hammocks and bags.", "current_uses_or_transformations": ["Production of ropes and fibers for handicraft fabrics", "Production of hammocks bags nets and other products", "Potential use in biocomposites due to its resistant properties", "Handicraft fabrics hammocks bags nets and other products can be produced from the fibers and ropes derived from this material", "Its resistant properties also lend it to potential use in biocomposites."]}, "transformation_process": {"evidences": [], "free_access": "yes", "licenses_emitted": "idk", "brief_description": "The process developed by Neofibers is based on the extraction of the Astrocaryum Chambira leaf bud to transform it into fibers. These fibers are then treated and blended with cotton for the production of sustainable yarns and fabrics. The process uses both conventional and novel production textile processes to make it possible.", "patents_associated": "no", "products_or_services": ["Ecological yarns and fabrics from natural Chambira fibers."], "associated_pollutants": ["Yes the presence of contaminants in the biomass such as pesticides or heavy metals can affect the quality of the fibers obtained", "In addition exposure to excessive moisture or microorganisms can degrade the raw material prior to processing."], "developed_technologies": ["The process begins with the harvesting and selection of the Astrocaryum Chambira leaf bud", "followed by the manual extraction of its fibers. These fibers are treated to improve their quality and strength. They are blended with cotton for the production of yarns", "which are subsequently transformed into sustainable and biodegradable fabrics."], "industrial_applications": ["Textile industry (sustainable fashion and ecological textiles)", "Development of biodegradable fabrics to replace synthetic materials."]}}	\N	PUBLISHED	102
166	user-198@example.invalid	2025-03-10 09:54:28.208-05	{"market": {"market_analysis": "The demand for sustainable textiles is increasing due to environmental regulations and consumer awareness, Competitiveness depends on cost-efficiency, quality, and scalability, Market entry opportunities exist in eco-fashion, biodegradable packaging, and technical textiles.", "structure_costs_analysis": "A breakdown of costs includes: Raw material procurement (cogollo collection), Processing (fiber extraction, treatment, blending with cotton), Labor and logistics, Energy and water usage, Equipment maintenance", "production_estimated_unit": "Metro Lineal", "production_estimated_value": 32, "referent_region_businesses": ["Pyratex", "Piñatex", "Ananas Anam", "Orange Fiber"], "donors_financing_institutions": ["Potential Donors and Financing Institutions: CI Ventures", "NESsT", "BID Lab", "Regenerative Fund", "Kering Fund for Nature", "Inditex Sustainability Innovation Fund", "as well as other fashion brand funds supporting sustainable textile initiatives."], "production_estimated_currency": 30}, "regulations": {"regulations": "Textile industry safety and environmental standards", "certifications": "N/A", "waste_management": "Circular solutions can be applied to textile end-of-life management (recycling, composting).", "quality_risks_standards": "Variability in fiber quality due to environmental conditions, Processing inconsistencies affecting textile quality, Contaminants in raw materials affecting final product quality.", "indigenous_people_logistics": "Local and indigenous communities play a key role in sourcing Mauritia flexuosa sustainably. This initiative supports community-based economies and incentivizes conservation.", "permissions_access_resource": "Certification of Origin"}, "scalability": {"max_unit": "kg", "min_unit": "kg", "max_value": 4000, "min_value": 100, "id_climate": 5, "required_skills": ["Expertise in fiber extraction and processing from Mauritia flexuosa", "Knowledge in textile blending techniques (fiber-cotton integration)", "Operation of machinery for fiber refinement spinning and weaving", "Experience in quality control to ensure consistency in fiber properties", "Logistics and supply chain management for biomass collection and distribution."], "required_supplies": ["Fresh Mauritia flexuosa leaf bud", "water and energy for the cleaning and fiber transformation processes", "etc."], "required_equipment": ["Tools for harvesting and cutting the Mauritia flexuosa leaf bud", "machines for the treatment and refinement of the fibers", "including drying and conditioning systems", "blending and carding equipment for integration with cotton", "spinning machines and industrial looms for the production of the final textile material."], "annual_availability": 4095, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "Optimization of the leaf bud extraction process to increase efficiency without compromising fiber quality.", "economical_scalability_challenges": "Market acceptance and consumer demand for sustainable textiles, Competition with synthetic and established natural fibers in pricing and performance.", "logistical_scalability_challenges": "Ensuring a consistent supply of high-quality Mauritia flexuosa biomass, Developing efficient harvesting and transportation networks while maintaining sustainability, Storage and preservation of raw material to prevent degradation before processing, Infrastructure investments required for large-scale fiber processing."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Yes, this transformation aligns with circular economy principles by repurposing biomass that would otherwise be discarded, extending material lifecycles, and reducing dependence on synthetic fibers. Additionally, it integrates sustainable harvesting and recycling practices within the textile industry.", "contributes_species_preservation": "Yes, the transformation process helps conserve Mauritia flexuosa by utilizing its leaf bud instead of cutting down the entire tree, ensuring plant regeneration. It also promotes sustainable harvesting practices that maintain ecosystem balance and generate economic value, revalorizing the species.", "id_sustainable_development_goals": [15, 12, 13], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 4, "id_location": 79, "common_names": ["Aguaje (Peru)", "Moriche (Venezuela", "Colombia)", "Buriti (Brazil)", "Canangucho (Colombia)", "Water Palm (Various regions)"], "biomass_class": "N", "id_source_type": 11, "id_source_class": 34, "id_source_sub_class": 37, "organic_material_name": "Mauritia flexuosa", "producing_species_name": "Aguaje - Mauritia flexuosa", "current_negative_impact": "Deforestation and ecosystem degradation due to overexploitation of the fruit, Loss of biodiversity due to indiscriminate logging of palms for fruit extraction instead of sustainable methods, Impact on the availability of the resource for local communities and fauna that depend on aguaje.", "brief_biomass_description": "Mauritia flexuosa (Aguaje) is a palm native to wetland and tropical forest ecosystems. Its biomass is composed of a fibrous trunk, large leaves and fruits rich in oils and carotenoids. Its high cellulose and lignin content makes it suitable for various industrial and energy applications.", "current_uses_or_transformations": ["Human consumption (fruit pulp rich in vitamin A and antioxidants)", "Production of natural oils for cosmetics and food", "Production of flours and nutritional supplements."]}, "transformation_process": {"evidences": [], "free_access": "yes", "licenses_emitted": "idk", "brief_description": "The process developed by Neofibers is based on the extraction of the Mauritia flexuosa (Aguaje) leaf bud to transform it into fibers. These fibers are blended with cotton to produce sustainable yarns and fabrics. The process uses both conventional and novel production textile processes to make it possible.", "patents_associated": "no", "products_or_services": ["Ecological yarns and fabrics from natural aguaje fibers."], "associated_pollutants": ["Yes", "the presence of contaminants in the biomass", "such as pesticides or heavy metals", "can affect the quality of the fibers obtained. In addition", "exposure to excessive moisture or microorganisms can degrade the raw material prior to processing."], "developed_technologies": ["The process begins with the harvesting and selection of the Mauritia flexuosa leaf bud", "followed by the manual extraction of its fibers. These fibers are treated to improve their quality and strength. They are then blended with cotton for the production of yarns", "which are subsequently transformed into sustainable and biodegradable fabrics."], "industrial_applications": ["Textile industry (sustainable fashion and ecological textiles)", "Development of biodegradable fabrics to replace synthetic materials."]}}	\N	PUBLISHED	101
170	user-201@example.invalid	2025-06-22 14:28:42.846-05	{"market": {"market_analysis": "AWÁ Nutrition focuses on expanding into high-potential international markets for plant-based proteins and functional foods. Global plant protein markets are projected to grow at a CAGR of 10.7% through 2028, driven by increasing consumer demand for natural, sustainable nutrition. Target markets include Panama, UAE, Saudi Arabia, Colombia, and Germany, selected based on market size, purchasing power, regulatory feasibility, and consumer trends. AWÁ has successfully entered Panama through Grupo Rey, with national distribution and strong marketing execution. In the UAE, AWÁ showcased at Organic & Natural Expo Dubai 2024 and held strategic B2B meetings.", "structure_costs_analysis": "Raw materials represent approximately 50% of total costs, due to the premium price of sacha inchi and lupin. Specialized machinery accounts for 20%, while direct labor and R&D services make up 10%. Packaging and logistics represent 8%, quality control (lab tests, detectors, traceability) 7%, and administrative costs, including certifications and compliance, 5%. This cost structure reflects the complexity of working with high-value, underutilized crops while ensuring product quality and market competitiveness.", "economical_estimated_unit": "kg", "production_estimated_unit": "kg", "economical_estimated_value": 15, "production_estimated_value": 11, "referent_region_businesses": ["Vega", "Orgain", "Garden of Life", "Kos", "Kachava"], "donors_financing_institutions": ["Inter-American Development Bank", "GIZ", "Municipio de Quito (Conquito)"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "Environmental Regulations, compliance with the Unified Text of Secondary Environmental Legislation (TULSMA) issued by the Ministry of Environment, which governs the sustainable use of natural resources, waste management, emissions, and environmental impact assessments.\\n\\nSanitary and Food Safety Regulations, all production must meet the requirements of ARCSA (Agencia Nacional de Regulación, Control y Vigilancia Sanitaria), including product registration, labeling, and good manufacturing practices (BPM/GMP).\\n\\nAgricultural and Organic Certification, if applying for organic or sustainable certifications, compliance with MAG (Ministry of Agriculture and Livestock) regulations is required, along with international standards like USDA Organic or EU Organic when exporting.\\n\\nTrade and Commercial Regulations, compliance with local and international trade laws, customs procedures, and intellectual property protections, including trademarks and technical patents related to biomass transformation.", "certifications": "AWA Nutrition is seeking key certifications to strengthen the quality and sustainability of its production. We already hold Good Manufacturing Practices (GMP) certification, which guarantees food safety and consistent production standards, and are in the process of considering B Corp certification, which assesses the company's overall social and environmental performance, governance, and community impact. While certifications such as Non-GMO Project Verified, Vegan, and Gluten-Free were considered, they were deemed less suitable at this stage of product development.", "waste_management": "Waste from the transformation process can be managed through valorization strategies such as composting, bioenergy production, or creating by-products like animal feed or biofertilizers, minimizing environmental impact and promoting circular economy principles.", "quality_risks_standards": "Organic raw materials may have variability in composition, contamination by pests or microbes, and inconsistent quality due to environmental factors, which affect the final product's safety and performance if not properly controlled.", "indigenous_people_logistics": "Local and indigenous communities in Ecuador play a vital role in the cultivation, harvesting, and early-stage processing of native crops such as lupin (chocho) and sacha inchi. Their ancestral knowledge supports sustainable and regenerative agricultural practices that align with the local ecosystem. As part of our model, we aim to empower these communities to carry out the initial handling and pre-treatment of raw materials such as cleaning, drying, and sorting at the farm level. This not only enhances the quality of the biomass entering the value chain but also creates opportunities for fair trade, income generation, and long-term rural development.", "permissions_access_resource": "N/A"}, "scalability": {"max_unit": "kg", "min_unit": "kg", "max_value": 20000, "min_value": 2000, "id_climate": 5, "required_skills": ["Food technologists", "Chemical engineers with expertise in protein extraction and purification", "Process engineers skilled in scale up and industrial drying", "Quality control specialists", "Sensory analysis experts", "Bioprocess technicians familiar with ultrasound assisted extraction", "Project managers experienced in food ingredient development"], "required_supplies": ["Solvents (ethanol water)", "pH adjustment chemicals (acids and bases)", "Filtration membranes", "Packaging materials (trilaminate aluminized bags)", "Calibration standards for analytical equipment", "Cleaning agents", "Inert gas for packaging atmosphere (eg.nitrogen)"], "required_equipment": ["Centrifuge for mechanical dehydration", "Convection forced-air drying oven", "High-speed turbine pulverizer mill (mesh 80)", "Mechanical oil press (Florapower system)", "Ultrasonic extraction system", "Stainless steel storage tanks", "Industrial water installations"], "annual_availability": 3075, "technical_scalability": "no", "economical_scalability": "no", "logistical_scalability": "no", "technical_scalability_challenges": "Like optimizing ultrasound parameters for large batches to ensure uniform antinutrient removal without protein loss, and acquiring specialized equipment such as decorticators and industrial-scale ultrasonic reactors. Solutions involve incremental pilot testing, collaboration with equipment suppliers, and process control automation to maintain quality during scale-up.", "economical_scalability_challenges": "Lupin and sacha inchi face high raw material costs often 10 times more than common crops like soy, pea, or rice due to limited and fragmented supply chains. Specialized processing, such as alkaloid removal or oil/protein extraction, requires costly infrastructure. Quality control to manage rancidity or residual antinutrients adds further expense. Without economies of scale or broad market awareness, achieving price competitiveness remains a major hurdle.", "logistical_scalability_challenges": "Main barriers include limited continuous supply of high-quality raw materials due to seasonal harvests and small-scale local farming, plus infrastructure constraints in remote areas affecting transport reliability. A key challenge with sacha inchi seeds is their high unsaturated fat content, which quickly turns rancid upon oxygen exposure, affecting taste and shelf life. Solutions include establishing supplier cooperatives, and working closely with local farmers to improve yield and quality consistency."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Yes. This transformation process contributes to the circular economy by upcycling underutilized native crops like lupino and sacha inchi often discarded or undervalued into high-value protein ingredients. The process reduces waste (husks, oilcake), reintegrates by products into food or agriculture, promotes zero-waste extraction, and supports local value chains, thus preserving biomass value while boosting local economies.", "contributes_species_preservation": "Yes, this transformation contributes to the preservation and revalorization of the species. By promoting the cultivation of sacha inchi within mixed agricultural systems in the Ecuadorian Amazon, we support sustainable land use that respects the rainforest’s ecological balance. Sacha inchi can be intercropped with other native species, enhancing biodiversity, improving soil health, and providing income to local communities without deforestation or ecosystem disruption. This approach not only protects the Amazon but also revalues ancestral crops through modern innovation.", "id_sustainable_development_goals": [12, 2, 13, 15, 8, 9], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 2, "id_location": 8, "common_names": ["Sacha Inchi", "Chocho"], "biomass_class": "P", "id_source_type": 1, "id_source_class": 22, "id_source_sub_class": 65, "organic_material_name": "Sacha Inchi seeds, Lupin (Chocho) seeds", "producing_species_name": "Plukenetia volubilis,  Lupinus mutabilis", "current_negative_impact": "The traditional removal of antinutrients uses a large amount of water. We are trying to use ultrasound technology to reduce the water consumption by 50% or less.", "brief_biomass_description": "We transform lupin and sacha inchi into high-quality plant protein ingredients through cleaning, oil extraction, antinutrient removal, drying, milling, concentration and ultrasound purification, achieving functional flours with up to 70% protein, ideal for plant-based products and sustainable nutrition.", "current_uses_or_transformations": ["Cleaning and conditioning of seeds", "Mechanical oil extraction", "Antinutrient removal", "Ultrasound assisted protein concentration", "Drying through centrifugation and heat convection", "Milling and particle size reduction"]}, "transformation_process": {"evidences": [{"evidence_url": "https://www.researchgate.net/publication/303573001_Isolation_of_proteins_from_sacha_inchi_Plukenetia_volubilis_L_in_presence_of_water_and_salt", "publishing_year": 2016, "url_description": "This study details protein isolation from sacha inchi using isoelectric precipitation with water and salt, focusing on yield and protein electrophoretic profile."}, {"evidence_url": "https://www.sciencedirect.com/science/article/pii/S1350417725000112", "publishing_year": 2020, "url_description": "Compares mechanical pressing and solvent extraction for degreasing Andean lupin, enriching protein content up to 55%. Mechanical pressing is more sustainable, achieving nearly 66% oil extraction. This matches the mechanical pressing step in our process, providing data on protein enhancement."}, {"evidence_url": "https://www.sciencedirect.com/science/article/abs/pii/S0268005X20317355", "publishing_year": 2020, "url_description": "This study reviews and compares various lupin protein isolation techniques and examines how each method impacts the protein’s yield, chemical composition, and functional properties such as solubility, water-holding capacity, emulsification, gelling, and viscosity. It highlights the need for improved, scalable extraction methods to enhance the use of lupin protein in food applications."}, {"evidence_url": "https://www.sciencedirect.com/science/article/abs/pii/S0308814621007640", "publishing_year": 2024, "url_description": "This study evaluates how adding ultrasonicated and traditionally debittered lupin flour (0–20%) and resistant starch type 4 (RS4, 0–10%) affects pasta’s nutritional and functional qualities. It finds that using 15% ultrasonicated lupin flour with 5–10% RS4 improves protein, fiber, and mineral content, while maintaining acceptable cooking and sensory properties and reducing the glycemic index."}, {"evidence_url": "https://www.sciencedirect.com/science/article/pii/S2772502224001550", "publishing_year": 2024, "url_description": "This study compares conventional alkaline extraction and ultrasound-assisted extraction (optimized via response surface methodology) for recovering proteins from sacha inchi cake. While both methods yielded high protein content (∼77% for conventional, ∼72% for ultrasound), the ultrasound method produced protein with distinct structural and physicochemical properties, such as smaller particle size, higher surface area, and altered secondary structure. These findings support the development of optimized, functional sacha inchi protein ingredients for future food applications."}, {"evidence_url": "https://www.researchgate.net/publication/379510805_Alkaline_Extraction_of_Protein_from_Sacha_Inchi_Oil_Press-cake_Effect_of_pH_Temperature_and_Extraction_Time", "publishing_year": 2024, "url_description": "This study explores the valorization of sacha inchi oil press cake a protein-rich by product by optimizing alkaline extraction conditions. The highest protein recovery (83.57%) was achieved at pH 12, 60 °C, and 30 minutes. Findings confirm that sacha inchi press-cake is a valuable protein source and that conventional alkaline extraction is an effective method for its recovery."}, {"evidence_url": "https://www.researchgate.net/publication/371709074_Isolation_and_Characterization_of_Protein_Fractions_for_Valorization_of_Sacha_Inchi_Oil_Press-Cake", "publishing_year": 2023, "url_description": "This study investigates different extraction conditions to obtain protein fractions from sacha inchi oil press-cake, aiming to enhance its valorization within a circular economy model. Extraction at pH 11 without salt yielded the highest protein recovery and functional performance. The resulting protein fractions showed strong oil absorption, foaming, solubility, and emulsifying properties, with structure function relationships confirmed by correlation analysis. Findings support the use of sacha inchi press-cake as a valuable protein source for sustainable food applications."}], "free_access": "no", "licenses_emitted": "no", "brief_description": "Integrated processes for sacha inchi and Andean lupin to obtain protein concentrates: cleaning, dehulling, oil extraction, removal of antinutrients (saponins/alkaloids), concentration, drying, milling, and analysis. Optimized for efficiency, scalability, and use in functional foods.", "patents_associated": "no", "products_or_services": ["High protein lupin flour", "Sacha inchi protein concentrate", "Plant based protein powders", "Nutritional supplements", "Functional food ingredients", "Protein enriched beverages", "Gluten free baking mixes", "Vegan protein formulations"], "associated_pollutants": ["Yes"], "developed_technologies": ["Yes"], "industrial_applications": ["Dietary supplements", "Functional foods", "Protein-enriched beverages", "Nutrition bars", "Snacks", "Pharmaceutical products", "Nutraceuticals", "Sustainable food formulations", "Health and wellness products"]}}	\N	PUBLISHED	105
220	user-202@example.invalid	2026-01-18 13:45:59.627-05	{"market": {"market_analysis": "The product is an instant-reconstitution, natural powder beverage made from quinoa and açaí. While the global plant-based beverage market is crowded, particularly in Europe, few competitors offer a product with comparable protein and antioxidant content. None currently offer an instant powder formula combining both quinoa and açaí. This positions the product as unique and without direct competition for the moment. The currently value of vegetal beverage is ~$26–33 billion, projected to reach ~$47–54 billion by 2030–2032. with a Strong annual growth (CAGR: 10.9–12.4%).\\nAs an example, Europe: Mature market (~$9.8 billion, 28% global share). Consumers prioritize organic, natural, and sustainable products; North America: Largest regional share (42%). 74% of US consumers actively seek dairy alternatives. and Asia-Pacific: Fastest-growing, driven by lactose intolerance (68% global prevalence).\\n\\nOur patented-pending enzymatic process stabilizes the liquid early, preserving nutrients before conversion into an instantly soluble powder, energy-efficient. Furthermore, consumers seek minimally processed, instantly soluble options without artificial ingredients, our clean label is another plus.\\n\\nBoth inputs are entirely Bolivian. Quinoa is organically farmed in the high-Andes protecting wetlands; açaí is harvested through Amazonian agroforestry, preserving forest cover and biodiversity. In conclusion, major global players exist, but quinoa-based beverages remain a niche segment. The instant quinoa-açaí powder with high protein and antioxidants occupies a unique, uncontested position.", "structure_costs_analysis": "Processing Equipment: Spray Dryer\\n1. Spray drying is the core transformation technology for converting liquid into instant powder. Costs vary significantly by scale and origin,\\nand goes from 2000 $us a small scale to a Larger capacity spray dryers can reach ~$120,000, depending on automation and throughput . Spray drying is energy-intensive. Novel steam-based systems claim up to 65% energy cost savings compared to conventional thermal drying, which could significantly impact long-term operating expenses .\\n\\n2. Packaging Equipment – Tetra Pak Aseptic Filling\\nHigh-tech liquid packaging is a critical bottleneck and major capital investment, prices for Tetra Pak-compatible equipment range from $115,000–$220,000 for fully automatic aseptic lines with higher capacity and sterilization features .However, there are supplier alternatives: Indian and Chinese manufacturers offer aseptic fillers at 30–50% lower CAPEX than European equivalents. \\nCapacity range: Industrial units typically handle 2,000 6,000 cartons per hour, with shelf life up to 12 months for aseptic filling .\\n\\n3. Raw Materials= Quinoa\\nQuinoa is the stable, established input in your supply chain: Current EU import price: Average €2.41/kg (~$2.60/kg) .\\nMarket context: Bolivian quinoa exports to the EU increased 19.1% in 2025/26, demonstrating strong export experience .\\n\\n4. Raw Materials = Açaí (Bolivian)\\nAçaí represents the greater supply chain challenge:\\nMarket availability: Bolivia has a developing açaí market with products available in frozen puree, powdered, and extract forms . Cost drivers: The cold chain remains under organization, and producers are still strengthening their operations. This creates potential volatility and higher logistics costs compared to established supply chains.However, we will buy from the Bolivian Food Company (EBA in Spanish), that buys from local associations and transform it in powder, this seems the best option for product raw material.\\n\\n Summary\\nCost Category\\tEstimated Range\\tKey Considerations\\nSpray Dryer (CAPEX)\\t$2,000 – $120,000\\tScale dependent; energy efficiency impacts long-term OPEX\\nTetra Pak Filler (CAPEX) $1,100 – $220,000\\tAseptic capability critical; Indian/Chinese alternatives offer cost savings\\nQuinoa (Raw Material)\\t~$2.60/kg\\tStable supply; transport costs increased post-fuel subsidy removal\\nAçaí (Raw Material)\\tOther: Cold chain logistics and producer organization are key cost variables; personal and other material (heat incubators, bots, etc).", "economical_estimated_unit": "lt", "production_estimated_unit": "lt", "economical_estimated_value": 4, "production_estimated_value": 3, "referent_region_businesses": ["There are several companies that produces similar but not the same", "Oatley", "Bolthouse Farms", "NUWI"], "donors_financing_institutions": ["Inter-American development bank", "Andean forest biotech"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "This used to be regulated by the Ministry of Environment and Water, however, with the new government this ministry was removed.", "certifications": "N/A", "waste_management": "Since we purchase pre-cleaned quinoa (beneficiada) and lyophilized açaí, on-site organic waste is minimal. Our primary waste stream is packaging materials. Management focuses on circular principles: ensuring suppliers valorize quinoa husks and saponins locally, and exploring partnerships to recycle or repurpose used aseptic packaging like Tetra Pak. In any case, we will ensure that waste is minimized and any residual materials are reintegrated into productive cycles.", "quality_risks_standards": "Even with certified organic production, crops can absorb synthetic pesticide residues from the environment, through contaminated soil, water, or airborne drift from neighboring conventional farms.  During production, processing, or storage, unintended botanical impurities can enter the supply chain. This includes cross-contact with allergens or commingling with conventional materials, posing risks for consumers with sensitivities \\nTherefore, for us is a key component to have a rigorous supplier verification, traceability systems, and supplemental testing help safeguard organic integrity.", "indigenous_people_logistics": "Local communities play an important role; For açaí, local and indigenous communities in the Bolivian Amazon harvest the fruit from agroforestry systems (SAF), ensuring it comes from standing forests rather than cleared land. These communities are organized into producer associations, which sell directly to the state-owned Bolivian food company. We mandate that all açaí purchased through this channel originates from sustainable, forest-friendly systems that protect biodiversity and support local livelihoods.\\nFor quinoa, high-Andean indigenous communities produce the grain using traditional organic methods protecting native prairies and wetlands (bofedales). They sell their harvest to beneficiadoras, companies that clean the quinoa . We select source from communities meeting our quality and sustainability standards. In both supply chains, communities are active stewards of their ecosystems, and our sourcing model reinforces their role while ensuring product quality and traceability.", "permissions_access_resource": "In Bolivia, there were not specific law to access biomass, specially for food."}, "scalability": {"max_unit": "kg", "min_unit": "kg", "max_value": 200, "min_value": 100, "id_climate": 5, "required_skills": ["Chemist", "chemical engineer"], "required_supplies": ["Quinoa", "Asai", "water"], "required_equipment": ["Spray dryer", "tetra pak"], "annual_availability": 1920, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "A main scalability is the acquisition of a industrial Spray dryer that can handle a dense liquid. As mentioned before, the beverage is highly nutritive therefore could be rapidly contaminated, therefore a Hight-tech liquid packaging is needed, such is tetra pack", "economical_scalability_challenges": "The need of partners, Swebol have an agreement with a National company (Andean Forest food) that are interested to invest in this product.", "logistical_scalability_challenges": "Açai supply presents a scalability challenge: Bolivian producers are still organizing, and the cold chain remains underdeveloped, although several organizations are working and improving from the fruit harvest, cold chains, etc. That is one reason to obtain the lyophilized product from the Food Bolivian company (a government company that buy in a preferential price to producers)  Quinoa, however, benefits from established export channels. This contrast requires a dual sourcing strategy to ensure consistent, scalable production, also several companies are exporting and is easier to get the raw material."}, "sustainability": {"closes_productive_cycle_gap": false, "contributes_circular_economy": "Our quinoa-açaí beverage transformation embeds circular economy principles directly into Andean and Amazonian ecosystems. By working with communities on organic, traditional production, as example rotating crops and protecting native prairies and high-Andean wetlands (bofedales), we preserve critical carbon sinks and water regulators. This approach avoids expansion into fragile ecosystems, maintaining biodiversity while supporting local livelihoods. Communities also use quinoa for their own nutrition, reinforcing food sovereignty.\\n\\nSourcing through agroforestry systems ensures that açaí is harvested from standing forests, not cleared land. This maintains canopy cover, sequesters carbon, and protects watersheds. Local communities uses as well other native species, such as Brazil nuts, cacao, and copoazu, provide additional food and income, further supporting biodiversity. The açaí seeds, often discarded, represent a valorization opportunity for bioenergy, composting, or biodegradable materials.", "contributes_species_preservation": "Swebol's philosophy is rooted in conservation. With quinoa: we empowered communities to maintain traditional, organic production, for example, rotating crops and protecting native prairies and high Andean wetlands from expansion (a current environmental problem in Peru an Bolivia). For Bolivian açaí (Euterpre precatoria), we are pursuing the same ethos through agroforestry systems, partnering with local communities to harvest from the forest without degrading it, maintaining biodiverse forests.\\n\\nAs we scale our beverage, this commitment shapes our supply chain. Expansion must be environmentally responsible, ensuring every ingredient- from Andean quinoa to Amazonian açaí- is traceable, community-sourced, and forest-friendly. We are not just building a product; we are building a model that values ecosystems and the people who steward them.  to get the açaí, and buying a product from the government that already is beneficiating these local associations of producers", "id_sustainable_development_goals": [3, 8, 5, 9, 1, 12, 2], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": false}, "basic_information": {"id_trl_eu": 3, "id_location": 221, "common_names": ["Quinua", "Acai"], "biomass_class": "N", "id_source_type": 1, "id_source_class": 5, "id_source_sub_class": 31, "organic_material_name": "quinoa flour; Asai dried", "producing_species_name": "Chenopodium quinoa; Euterpe precatoria", "current_negative_impact": "Currently Quinoa is heavily exported as raw material, and in different  zones destroying native soil and ecosystems.", "brief_biomass_description": "Quinoa is widely cultivated in the High Andes of Bolivia, Peru. one of the main characteristic is its high amount of amino acids and proteins. Only the edible seeds are harvested.\\nAçai, is a palm tree growing in the Amazon, characterized by its amount of antioxidants. Is the fibrous material surrounding the seed, removed during pulp production..", "current_uses_or_transformations": ["Quinoa seeds are  used in different dishes and cookies. Açai is widely used in Brazil as juice and ice-cream"]}, "transformation_process": {"evidences": [], "free_access": "no", "licenses_emitted": "no", "brief_description": "The quinoa-açai beverage and powder innovation, is its the transformation. Through a patented-pending enzymatic process, native enzymes stabilize the liquid, preserving nutrients before it becomes an instantly soluble powder. This unique method ensures maximum bioavailability, setting it apart from all existing processes", "patents_associated": "yes", "products_or_services": ["quinoa-açai beverage", "quinoa-açai powder"], "associated_pollutants": ["Due to its nutritive nature the liquid product must be conservated in special containers."], "developed_technologies": ["Enzymatic process of transformation"], "industrial_applications": ["food industries", "health related super food"]}}	\N	PUBLISHED	155
211	user-204@example.invalid	2025-09-15 10:47:50.256-05	{"market": {"market_analysis": "El Paquete de Transferencia Tecnológica (PTT) de P sanguineus se desarrolla dentro de una oportunidad de alto valor para la industria cosmética, especialmente en el segmento premium/clean beauty. Este sector, valorado en 117,8 mil millones USD en 2024, presenta una base de más de 47,1 mil millones USD de consumidores que priorizan formulaciones naturales, sostenibles y éticas. Dentro de este macrosegmento, el nicho de la micocosmética, basado en metabolitos fúngicos con propiedades dermatológicas, proyecta un crecimiento hasta 2,8 mil millones USD para 2030, impulsado por la demanda de ingredientes exclusivos y bioseguros. El PTT aborda una brecha crítica, donde el 97% del reino fúngico permanece inexplorado, lo que representa un reservorio quimiodiverso de aproximadamente 4,85 millones de especies con potencial bioactivo no aprovechado. Esta falta de acceso ético y tecnológico limita la innovación y provoca la comoditización de las marcas de cosmética natural, dependientes de un reducido repertorio de especies. El pipeline biotecnológico de Symbiont ofrece una respuesta estructurada a esta ineficiencia mediante un modelo de etnobioprospección fúngica y biotecnología convergente, orientado a transformar la biodiversidad en bioactivos patentables y trazables. Su propuesta de valor se fundamenta en la integración de comunidades indígenas amazónicas en la cadena de valor como actores de conocimiento, donde los análisis metabolómicos permiten traducir los saberes locales a un lenguaje técnico compatible con los estándares de comercialización responsable. Este proceso asegura el cumplimiento del Protocolo de Nagoya, previene el bioepistemicidio y consolida un marco de gobernanza intercultural validado, posicionando a las comunidades como socias soberanas dentro de un sistema biotecnológico inclusivo. Bajo esta arquitectura, la Amazonía se consolida como una frontera viva de conocimiento, en la cual la etnobioprospección se configura como motor de una bioeconomía justa, basada en la trazabilidad, legitimidad ética y generación de activos biotecnológicos competitivos para mercados globales de alto valor.", "structure_costs_analysis": "El Paquete de Transferencia Tecnológica (PTT) basado en P. sanguineus para la industria cosmética presenta un costo unitario estimado de 17,67 USD/kg para el ingrediente activo, calculado mediante un modelo de producción estandarizado en el sistema SipracSef, que integra control automatizado de cultivo, extracción y formulación. Este valor confiere al PTT una ventaja competitiva frente a los rangos internacionales de bioactivos cosméticos naturales (35–1.250 USD/kg). El modelo comercial se implementa bajo una estrategia de licenciamiento B2B, con pagos iniciales (Upfront Fees) proyectados entre 13.000 y 160.000 USD, complementados con regalías del 3 % al 5 % sobre ventas netas. La modelación de escenarios evidencia una correlación directa entre el nivel de exclusividad contractual y el valor económico del acuerdo. Se incluye una inversión estratégica en propiedad intelectual, estimada entre 6.300 y 9.000 USD, para patentes y modelos de utilidad, garantizando exclusividad, evitando la comoditización y maximizando los retornos del bioactivo.", "economical_estimated_unit": "PTT", "production_estimated_unit": "kg", "economical_estimated_value": 86.7, "production_estimated_value": 17.65, "referent_region_businesses": ["Natura &Co", "Clariant", "Symrise", "Givaudan", "Citróleo", "Candela", "IZUNAI"], "donors_financing_institutions": ["Banco Interamericano de Desarrollo – BID", "Ministerio de Ciencia Tecnología e Innovación de Colombia - Minciencias"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "El Modelo de Gobernanza Policéntrico Intercultural (MGPI) opera bajo una lógica de pluriversalidad con centros de decisión autónomos e interdependientes. Concibe los recursos como patrimonio biocultural, no como activos de mercado. El modelo articula dos nodos: el empresarial, enfocado en la viabilidad de I+D+i para generar productos de alto valor; y el comunitario, como custodio soberano del patrimonio, que ejerce soberanía epistémica y territorial. Ambos operan sin jerarquía, coordinados por reglas co-creadas y articulados por un Embajador Tecnológico que traduce y ejecuta los acuerdos. El sistema asegura una redistribución equitativa de beneficios, reinvirtiendo excedentes en el bienestar colectivo e integridad socioecológica, al tiempo que garantiza retornos financieros superiores al costo de oportunidad del capital invertido.", "certifications": "Union for Ethical BioTrade - UEBT\\nNatural and Organic Certification For Cosmetics - COSMOS", "waste_management": "Los residuos del cultivo, una vez que el micelio pierde su capacidad de producir basidiocarpos y tras el proceso de extracción primaria, se aprovechan como biomasa residual en sistemas de pacas digestoras implementados por la comunidad. El compost resultante se utiliza posteriormente en sus unidades productivas familiares (conucos o chagras).", "quality_risks_standards": "El desafío central de la iniciativa no es tecnológico, sino la construcción de confianza y la integración equitativa del conocimiento ancestral. El reto radica en asegurar la replicabilidad científica de los saberes tradicionales sin subyugarlos a la validación exclusiva de la ciencia occidental, garantizando la robustez de los resultados. El marco normativo vigente, como la Decisión Andina 391, resulta estratégicamente insuficiente, su enfoque procedimental y estatal-céntrico regula el “acceso” a los recursos, pero omite la “relación” con sus custodios. Al tratar a las comunidades como terceros consultados y no como socios soberanos, este marco perpetúa asimetrías de poder y obstaculiza la licencia social para operar. En consecuencia, el cumplimiento normativo es una condición necesaria pero insuficiente para la sostenibilidad de las iniciativas. Para superar esta barrera estructural, se implementó el MGPI como estrategia metodológica que construye gobernanza intercultural y cooperación genuina.", "indigenous_people_logistics": "La intervención de CTeI en territorios de alta densidad biocultural se fundamentó en la justicia epistémica. A través de Diálogos de Saberes se habilitó la traducción entre Conocimiento Tradicional (CT) y Científico (CC), en un proceso validado comunitariamente para fortalecer la autonomía técnica en el manejo sostenible de recursos fúngicos. Este marco de gobernanza promueve la pluriversalidad para superar asimetrías históricas y la dicotomía CT-CC. Sobre esta base se co-creó el Modelo de Gobernanza Policéntrico Intercultural (MGPI), que integra mesas de gestión de Propiedad Intelectual (PI) y la figura del Embajador Tecnológico (ET). Como puente bicultural, el ET resulta clave para la retroalimentación continua, la apropiación tecnológica local y el co-desarrollo de los sistemas de cultivo. De esta manera se busca que las comunidades se integren a la cadena de valor no cómo proveedores de materia prima, sino como actores de conocimiento.", "permissions_access_resource": "La iniciativa ha implementado un plan integral de gestión de interesados, consolidando un diálogo técnico y regulatorio con entidades gubernamentales como la Gobernación y Alcaldía de Inírida, junto con autoridades ambientales y sanitarias (CDA e ICA), garantizando articulación y retroalimentación institucional. En el ámbito comunitario, se mantiene comunicación permanente con los distintos niveles de gobernanza indígena, desde el Consejo CIMTARAI hasta las asambleas locales, formalizando un Convenio Marco de Cooperación con la comunidad. Mediante la Resolución ST-1324 del 16 de octubre de 2024, el Ministerio del Interior determinó que no era necesaria la consulta previa, ratificando la legitimidad del proceso. En materia de Acceso a Recursos Genéticos, Symbiont tramitó la fase investigativa, mientras que el otro sí comercial será gestionado por ASOEICO, asegurando su rol como custodio del recurso y la coherencia con el MGPI."}, "scalability": {"max_unit": "kg", "min_unit": "g", "max_value": 1, "min_value": 0.7, "id_climate": 5, "required_skills": ["Habilidades en fungicultura (cultivo)", "Ingeniero químico o Químico (procesos de extracción)", "Microbiólogo (manejo de semillas G0 y G1)."], "required_supplies": ["Habilidades en fungicultura", "ingeniero quimos o químicos (procesos de extracción)", "microbiólogos ( manejo de semillas G0 y G1)."], "required_equipment": ["Sistema de Pasteurización de Alta Eficiencia – SIPAE", "Reactor de conservación de condiciones operativas óptimas para mantenimiento del micelio - Re (COM)2", "Sistema para el Crecimiento Optimo de Micelio – SiCOM", "Sistema de Inducción de crecimiento asistido por Campos Electromagnéticos de baja frecuencia - ICAELF-EMFs", "Sistema de automatización/monitoreo y control – SymCore."], "annual_availability": 504, "technical_scalability": "yes", "economical_scalability": "no", "logistical_scalability": "no", "technical_scalability_challenges": "Los principales retos se centran en mantener la calidad de las semillas (G0 – G1) en condiciones amazónicas y controlar patógenos, como Trichoderma spp, que afectan los cultivos fúngicos. Asimismo, los procesos de extracción y separación por centrifugación requieren validaciones adicionales para optimizar los flujos operativos y garantizar la escalabilidad de los extractos cosméticos", "economical_scalability_challenges": "N.A", "logistical_scalability_challenges": "N.A"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Los residuos del cultivo, una vez que el micelio pierde su capacidad de producir basidiocarpos y tras el proceso de extracción primaria, se aprovechan como biomasa residual en sistemas de pacas digestoras implementados por la comunidad. El compost resultante se utiliza posteriormente en sus unidades productivas familiares (conucos o chagras).", "contributes_species_preservation": "El aprovechamiento de especies fúngicas amazónicas constituye una oportunidad estratégica para las comunidades locales, al diversificar la producción de biomasa con propiedades de interés industrial. Este enfoque impulsa la generación de ingresos sostenibles y ofrece alternativas económicas frente a las economías ilícitas, fortaleciendo los planes de vida de los jóvenes. El sistema SipracSef orienta esta transición desde la recolección extractiva hacia una producción controlada y tecnificada de especies fúngicas.", "id_sustainable_development_goals": [8, 12, 9], "reduces_greenhouse_effect_gasses": false, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 2, "id_location": 235, "common_names": ["Hongo del sol", "Cumichichitg"], "biomass_class": "N", "id_source_type": 1, "id_source_class": 33, "id_source_sub_class": 21, "organic_material_name": "Biomasa fungica", "producing_species_name": "Pycnoporus sanguineus", "current_negative_impact": "Se siguen evaluando posibles impactos negativos, para fecha no se tiene documentado ningún impacto negativo.", "brief_biomass_description": "Basidiomiceto tropical de la familia Polyporaceae, ampliamente distribuido en América, África, Asia, Oceanía y Europa, presente en Colombia desde el Amazonas hasta la región Andina. Este hongo destaca por su intensa coloración rojiza, relacionada simbólicamente con el fuego, y por su uso ancestral medicinal.", "current_uses_or_transformations": ["Antiinflamatorio", "Protector solar", "Remedio para la micosis bucal", "Tinción del cuero cabelludo", "Antidiarreico", "Antiparasitario", "Cosmética natural"]}, "transformation_process": {"evidences": [{"evidence_url": "https://doi.org/10.1002/ardp.19913240103", "publishing_year": 1991, "url_description": "Investigation of the Pigments of Pycnoporus sanguineus - Pycnosanguin and New Phenoxazin-3-ones"}, {"evidence_url": "https://doi.org/10.53346/wjbpr.2022.3.1.0039", "publishing_year": 2022, "url_description": "Mycochemical analysis, anti-inflammatory and cytotoxic activities of Pycnoporus sanguineus (L.) Murrill, a medicinal mushroom from Gabon"}, {"evidence_url": "https://doi.org/10.1590/1983-21252022v35n201rc", "publishing_year": 2022, "url_description": "Substrate With Lignocellulosic Residues For Pycnoporus Sanguineus Cultivation"}, {"evidence_url": "https://doi.org/10.1007/s00203-024-04213-y", "publishing_year": 2024, "url_description": "Sawdust-based compost for production of Pycnoporus sanguineus basidiocarps"}], "free_access": "no", "licenses_emitted": "no", "brief_description": "El cultivo de Pycnoporus sanguineus se realiza en sistemas de fungicultura de precisión SipracSef, adaptados modularmente al territorio amazónico. Se aprovechan micelio y basidiocarpo para extraer compuestos dermatológicos como ácido azelaico, fitosfingosina, ácido oleanólico y ergotioneína", "patents_associated": "no", "products_or_services": ["Paquete de Transferencia Tecnológica (PTT) derivado de P. sanguineus. Este PTT integra el a) Dossier científico de claims b) los SOPs de producción estandarizada y c Dossier de Propiedad Intelectual y el borrador de licencia social."], "associated_pollutants": ["No - El proceso se alinea con los estándares COSMOS"], "developed_technologies": ["Extracción Alcalina", "Agitación y Lisis", "Separación Primaria ( vía centrifugación)", "Recolección del Extracto (decantación o pipeteo)", "Precipitación Ácida Selectiva", "Maduración  ( reposo protegido de la luz - 4 °C)", "Aislamiento  ( centrifugación)", "Lavado y Secado"], "industrial_applications": ["Paquete de Transferencia Tecnológica  para la industria cosmética –PTT 1  Línea antiacné/antimanchas (ácido azelaico - fitosfingosina). PTT 2 - Línea de fotoprotección premium con antioxidantes (ácido oleanólico - ergotioneína)."]}}	\N	PUBLISHED	146
219	user-208@example.invalid	2025-12-27 14:01:33.624-05	{"market": {"market_analysis": "El mercado de gestión integral de agua residuales ha aumentado debido a la exigencia de la normativa ambiental, como consecuencia aumentó la demanda de implementación de plantas de tratamiento de aguas residuales, siendo el sector agroalimentario las más fiscalizadas y en ocasiones sancionadas. Asimismo, los corporativos buscan tecnologías que les brinde un retorno de la inversión y que cumplan con obtener agua limpia, siendo una excelente oportunidad para nuestro modelo de negocio.", "structure_costs_analysis": "Los requerimientos son: Adquisición de materia prima (escobajo y/o fibra de palma), insumos (costales para abono, costales para harina, hilo pabilo, lombrices de tierra, consorcio microbiano, larvas de Hermetia illucens, lombrices de tierra), equipos y bienes duraderos (multiparámetro, zaranda rotativa, trituradora, motocultor, tablero de control con variadores de frecuencia, sensores de pH y humedad de suelo) fluido eléctrico, mantenimiento de equipos, mano de obra y logística.", "economical_estimated_unit": "m3", "production_estimated_unit": "m3", "economical_estimated_value": 9.5, "production_estimated_value": 4, "referent_region_businesses": ["AQUALIMPIA", "RECASA", "SPENA GROUP", "SYNERTECH"], "donors_financing_institutions": ["PRODUCE", "MINAM", "GIZ", "BID", "BANCO MUNDIAL", "OEA", "PROINNOVATE", "UNIÓN EUROPEA"], "economical_estimated_currency": 30, "production_estimated_currency": 30}, "regulations": {"regulations": "- Decreto Supremo N° 004-2017-MINAM - Estándares de Calidad Ambiental para Agua y establece disposiciones complementarias.\\n- Guías sobre medio ambiente, salud y seguridad   PROCESAMIENTO DE ACEITE VEGETAL de la Cooperación Financiera Internacional del Banco Mundial.", "certifications": "- Empresa Operadora de Residuos Sólidos otorgado por el MINAM.\\n- ISO 14001 y 9001.", "waste_management": "La tecnología STARI YAQUA permite a las industrias de palma valorizar los residuos sólidos (escobajo y fibra) y aguas residuales, ya que son transformados en agua limpia, abono orgánico y fuente de proteína alternativa.", "quality_risks_standards": "Altas concentraciones de metales pesados en aguas residuales y residuos sólidos (escobajo y fibra de palma), debido a malas prácticas agrícolas en la fertilización de las plantaciones, malas prácticas durante el proceso de extracción de aceite crudo de palma, insumos no adecuado para el proceso de tratamiento.", "indigenous_people_logistics": "No aplica.", "permissions_access_resource": "En el caso de Consorcio microbiano se realizará la consulta la consulta al INIA si aplica algún permiso, puesto que es extraído a partir de las mismas bacterias y hongos que se encuentran en el agua residual de industrias extractoras de aceite crudo de palma. Además, se realizará la consulta al SERFOR para el uso de la biomasa de larvas de Hermetia illucens para la elaboración de piensos."}, "scalability": {"max_unit": "m3/h", "min_unit": "m3/h", "max_value": 90, "min_value": 5, "id_climate": 5, "required_skills": ["Experiencia en gestión integral de residuos sólidos y  valorización", "Experiencia en puesta en marcha y operación de tratamiento de aguas residuales", "Experiencia en monitore de aguas residuales y suelo", "Experiencia en manejo de ciclo de vida de moscas de Hermetia illucens y Lombrices Eisenia foetida", "Experiencia en obtención de proteínas para la elaboración de alimenbo balanceado."], "required_supplies": ["Agua residual", "fibra y/o escobajo de palma o residuos lignocelulósicos", "Fluido eléctrico", "Larvas de Hermetia illucnes", "Lombrices de tierra (Eisenia foetida)", "equipos de monitoreo de agua y suelo."], "required_equipment": ["Sistema de recoleción de biomasa de larvas de Hermetia illucens", "Zaranda rotativa y vibratoria", "Bioreactor", "Termoprensado", "Deshidratador", "Centriguradora."], "annual_availability": 496, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "Maximizar la reproducción de moscas y recolección de larvas de Hermetia illucens, para incrementar la producción de su biomasa y acelerar el proceso de bioconversión, lo cual mejorará los resultados de tratamiento de agua residual. Para ello, realizaremos una pasantía en el Sudeste Asiático, donde cuentan con el Know How para manejo intensivo y extensivo de larvas de Hermetia illucens. Asimismo, la disponibilidad de insumos químicos fiscalizables para la producción de harina mejorada de larvas de Hermetia illucens es limitado y restringido. En tal sentido, optaremos por certificarnos como un centro de I+D+i en el Perú, para poder adquirir de manera segura los reactivos necesarios para la producción.", "economical_scalability_challenges": "Inserción de nueva tecnología de tratamiento de aguas residuales para la industria extractora de aceite crudo de palma. Mostrar indicadores financieros potenciales sobre implementación de la tecnología. La inserción de un nuevo alimento balanceado para la especie Arapaima gigas.", "logistical_scalability_challenges": "Abastecimiento constante de bioadsorbente para filtro percolador. Brindar una gestión integral de residuos sólidos y garantizar la disponibilidad de escobajo y/o fibra de palma para procesamiento y obtención de bioadsorbente. Recolección y transporte de biomasa de larvas y lombrices para obtener proteína de calidad. Gestión integral de insumos químicos fiscalizables para obtención de proteína y su aplicación en alimento balanceado."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Sí, la tecnología STARI YAQUA está basado en un modelo de negocio circular, debido a que utilizamos los residuos sólidos (escobajo y/o fibra) como bioadsorbente del primer filtro, donde se vierte el agua residual y queda retenido los sólidos de mayor tamaño, aceites y grasas, que son digeridos por bacterias, hongos larvas de Hermetia illucens y lombrices Eisenia foetida, obteniendo agua limpia, abono orgánico y fuente de proteína alternativa.", "contributes_species_preservation": "La implementación de la tecnología STARI YAQUA contribuye a la conservación del recurso hídrico al evitar su contaminación por aguas residuales de industrias de palma. Asimismo, valoriza los residuos sólidos generados por este sector.", "id_sustainable_development_goals": [6, 9, 12, 13], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": false}, "basic_information": {"id_trl_eu": 5, "id_location": 79, "common_names": ["Palma aceitera", "Palma africana de aceite", "Palma del aceite", "Palmera de Guinea"], "biomass_class": "R", "id_source_type": 7, "id_source_class": 1, "id_source_sub_class": 34, "organic_material_name": "Escobajo y fibra de Palma aceitera", "producing_species_name": "Palma Aceitera - Elaeis guineensis", "current_negative_impact": "Deforestación y pérdida de biodiversidad por uso intensivo y extensivo de plantaciones de palma aceitera. Generación de aguas residuales y reducción de disponibilidad de agua limpia para consumo humano y agropecuario, generación de vectores por manejo inadeacuado de residuos sólidos", "brief_biomass_description": "El escobajo y fibra de palma son residuos generados del proceso de extracción de aceite crudo y representan hasta el 40% del total del racimo de fruto fresco. Se caracteriza por su composición lignocelulósico, filamentos delgados, material altamente inflamble y alto poder calorífico.", "current_uses_or_transformations": ["Abono orgánico", "Biocombustible", "Envases Biodegradables", "Fabricación de cuerdas", "Alimentación animal"]}, "transformation_process": {"evidences": [], "free_access": "no", "licenses_emitted": "no", "brief_description": "STARI YAQUA transforma las aguas residuales mediante un filtro a base de residuos de palma, bacterias, hongos, larvas Hermetia illucens y lombrices de tierra, que retiene los sólidos de mayor tamaño y aceites y grasas. El segundo filtro de herbáceas retiene los sólidos de menor tamaño, obteniendo agua limpia, abono y fuente de proteína alternativa.", "patents_associated": "yes", "products_or_services": ["Agua limpia", "abono orgánico y fuente de proteína alternativa"], "associated_pollutants": ["Los contaminantes que pueden afectar el proceso biológico del tratamiento son metales pesados como plomo y cromo. Asimismo", "la presencia de zinc", "cobre y hierro afectarían a los equipos de impulsión del agua residual (electrobombas). Posterior al pasar por los filtros", "quedan retenidos los metales pesados y los niveles de descarga no superan los límites permitidos."], "developed_technologies": ["Las aguas residuales ingresan al sistema de filtros patentado STARI YAQUA", "en el primer filtro de biosorbente de residuos de palma retienen los sólidos de mayor tamaño y las concentraciones de aceites y grasas. El segundo filtro de  herbáceas", "retiene los sólidos de menor tamaño a través de raíces", "micro y nanoporos del filtro. De esta manera", "obteniendo agua limpia apta para regadío de plantaciones agrícolas", "abono para fertilizar las plantaciones y biomasa de larvas y lombrices para la elaboración de  alimento balanceado."], "industrial_applications": ["Regadío de plantaciones agrícolas (palma aceitera", "cacao", "café", "entre otros)", "Fertilizante orgánico para plantaciones agrícolas", "elaboración de alimento balanceado para peces", "aves", "porcinos", "vacunos", "entre otros)."]}}	\N	PUBLISHED	154
17	user-008@example.invalid	2022-10-21 11:31:30.129-05	{"market": {"referent_region_businesses": ["APALE", "SODERAL", "PRODECARGO", "CODANA"], "donors_financing_institutions": ["Cedia"]}, "regulations": {"regulations": "The Ministry of the Environment prohibits the open burning of agro-industrial waste on a large scale and therefore companies are responsible for waste management, which in many cases represents additional management costs.", "waste_management": "Waste water plant for water re-circulation. Further recovery of subproducts.", "quality_risks_standards": "Problems associated with low conversions due to accumulation of toxic products as well as other by-products.", "indigenous_people_logistics": "N/A", "permissions_access_resource": "N/A"}, "scalability": {"max_unit": "kg", "min_unit": "kg", "max_value": 10, "min_value": 1, "id_climate": 8, "required_skills": ["chemical engineering", "industrial plant design"], "required_supplies": ["strong acid", "strong base"], "required_equipment": ["mill", "drier"], "annual_availability": 4095, "technical_scalability": "yes", "economical_scalability": "no", "logistical_scalability": "yes", "technical_scalability_challenges": "The scalability could have problems associated with low conversions due to accumulation of toxic products as well as other by-products in the fermentation broth.", "economical_scalability_challenges": "The circular economy is a new global trend, and sometimes a complex subject to understand, so it becomes a challenge to attract private domestic or foreign investment focused on waste utilization. In many cases, investors do not trust the value of agro-industrial waste.", "logistical_scalability_challenges": "Banana waste has a high water content, so it would be a potential challenge to transport it to the milling and drying facilities."}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Through this technology, banana waste is used to transform it into a product. Thus, the waste is converted into raw material and transformed into biofuel. This biofuel could replace fossil fuels and be used in the same facilities for different processes. Thus, transformation adds value to waste and closes energy gaps.", "contributes_species_preservation": "Banana is a perennial crop and is not exploited from any natural ecosystem. However, banana waste represents costs, so with this process it could become an income and be transformed into biofuel. Therefore, fossil fuels could be substituted and the residue could be sold as a by-product.", "id_sustainable_development_goals": [12, 7, 9], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 1, "id_location": 8, "common_names": ["banano", "guineo", "plátano"], "biomass_class": "R", "id_source_type": 2, "id_source_class": 14, "id_source_sub_class": 19, "organic_material_name": "Banana peels", "producing_species_name": "Musa sp.", "current_negative_impact": "It can generate an economic impact by turning waste management into an expense.", "brief_biomass_description": "Residues of the banana fruit, including banana peels", "current_uses_or_transformations": ["Waste", "Animal feed", "Compost"]}, "transformation_process": {"evidences": [{"evidence_url": "https://www.sciencedirect.com/science/article/pii/S0016236117313625", "publishing_year": 2016, "url_description": "Guerrero, A. B., Ballesteros, I., & Ballesteros, M. (2018). The potential of agricultural banana waste for bioethanol production. Fuel, 213, 176-185."}, {"evidence_url": "https://jsre.jkuat.ac.ke/index.php/jsre/article/view/9", "publishing_year": 2014, "url_description": "Nyandiga, G. O., Siagi, Z. O., & Makokha, A. B. (2014). Modeling of a Still Reactor Banana Peels Fermentation: Waste to Energy Approach. JOURNAL OF SUSTAINABLE RESEARCH IN ENGINEERING, 1(2), 1-10."}, {"evidence_url": "https://www.sciencedirect.com/science/article/pii/S2405882316300060", "publishing_year": 2016, "url_description": "Gebregergs, A., Gebresemati, M., & Sahu, O. (2016). Industrial ethanol from banana peels for developing countries: Response surface methodology. Pacific Science Review A: Natural Science and Engineering, 18(1), 22-29."}, {"evidence_url": "https://www.researchgate.net/profile/Adebayo-Osesusi/publication/322676154_production_of_bioethanol_from_agrowaste_biomass_using_Saccharomyces_cerevisiae/links/5aaaaa3e45851517881b4197/production-of-bioethanol-from-agrowaste-biomass-using-Saccharomyces-cerevisiae.pdf", "publishing_year": 2017, "url_description": "Osesusi, A. O., Edward, C. O., & Ogunniran, A. O. Production Of Bioethanol From Agrowaste Biomass Using Saccharomyces Cerevisae."}, {"evidence_url": "https://go.gale.com/ps/i.do?id=GALE%7CA481650458&sid=googleScholar&v=2.1&it=r&linkaccess=abs&issn=09737510&p=AONE&sw=w", "publishing_year": 2015, "url_description": "Dalawai, N. H., Kumar, K. H., Kumar, H. M., Krupa, K. N., Hampanna, V., Chethan, K. L., & Raghavendra, S. (2015). Screening of efficient ethanol tolerant yeast strain for production of bio-ethanol. Journal of Pure and Applied Microbiology, 9(4), 3213-3218."}, {"evidence_url": "https://www.thaiscience.info/Journals/Article/SONG/10984782.pdf", "publishing_year": 2017, "url_description": "Chongkhong, S. (2017). Response surface optimization of ethanol production from banana peels by organic acid hydrolysis and fermentation. Songklanakarin Journal of Science & Technology, 39(2)."}, {"evidence_url": "https://www.academia.edu/download/38539690/Bio-ethanol_Production_from_Lignocellulosic_Banana.pdf", "publishing_year": 2015, "url_description": "Meena, R. K., Sahu, R., Shukla, P., & Thakur, S. (2015). Bioethanol production from lignocellulosic banana waste using co-culture techniques. Current Trends in Biotechnology and Pharmacy, 9(3), 259-265."}, {"evidence_url": "https://www.academia.edu/download/61758315/10.TRENDS_IN_BIOSCIENCES_7-1-JANUAURY-201420200112-87541-106p4q0.pdf#page=29", "publishing_year": 2014, "url_description": "Singh, A. R. P., Singh, A. K., Charan, A. I., & Charan, A. A. (2014). Production of Bioethanol by Banana and Orange peel using Sacchromyces cerevisiae. Biosciences, 904."}, {"evidence_url": "https://www.researchgate.net/profile/Yashab-Kumar/publication/307175371_Bio-Ethanol_Production_from_Banana_peel_by_Simultaneous_Saccharification_and_Fermentation_Process_using_cocultures_Aspergillus_niger_and_Saccharomyces_cerevisiae/links/57dcf44b08ae5292a37c902b/Bio-Ethanol-Production-from-Banana-peel-by-Simultaneous-Saccharification-and-Fermentation-Process-using-cocultures-Aspergillus-niger-and-Saccharomyces-cerevisiae.pdf", "publishing_year": 2014, "url_description": "Benjamin, C., Singh, P. K., Dipuraj, P. S., Singh, A., Rath, S., Kumar, Y., ... & Peter, J. (2014). Bio-ethanol production from banana peel by simultaneous saccharification and fermentation process using cocultures Aspergillus niger and Saccharomyces cerevisiae. International Journal of Current Microbiology and Applied Sciences, 3(5), 84-96."}, {"evidence_url": "https://www.sciencedirect.com/science/article/pii/S0956053X13004996", "publishing_year": 2014, "url_description": "Gabhane, J., William, S. P., Gadhe, A., Rath, R., Vaidya, A. N., & Wate, S. (2014). Pretreatment of banana agricultural waste for bio-ethanol production: individual and interactive effects of acid and alkali pretreatments with autoclaving, microwave heating and ultrasonication. Waste management, 34(2), 498-503."}, {"evidence_url": "https://www.sciencedirect.com/science/article/pii/S0956053X11000742", "publishing_year": 2011, "url_description": "Oberoi, H. S., Vadlani, P. V., Saida, L., Bansal, S., & Hughes, J. D. (2011). Ethanol production from banana peels using statistically optimized simultaneous saccharification and fermentation process. Waste management, 31(7), 1576-1584."}, {"evidence_url": "http://nopr.niscpr.res.in/bitstream/123456789/2735/1/IJBT%207%281%29%2083-88.pdf", "publishing_year": 2008, "url_description": "Manikandan, K., Saravanan, V., & Viruthagiri, T. (2008). Kinetics studies on ethanol production from banana peel waste using mutant strain of Saccharomyces cerevisiae."}, {"evidence_url": "https://www.ajol.info/index.php/ajb/article/view/59424", "publishing_year": 2008, "url_description": "Brooks, A. A. (2008). Ethanol production potential of local yeast strains isolated from ripe banana peels. African journal of Biotechnology, 7(20)."}], "free_access": "yes", "licenses_emitted": "idk", "brief_description": "In this research, banana peels were dried, ground into fine powder to pass through a 1 mm screen, and then hydrolyzed using 60% concentrated H2SO4 at 50°C. Bioethanol was produced by anaerobic fermentation of the hydrolysate using Saccharomyces cerevisiae.", "patents_associated": "no", "products_or_services": ["etanol", "bioetanol"], "associated_pollutants": ["waste water", "black liquour"], "developed_technologies": ["Banana waste hydrolysis"], "industrial_applications": ["fuel"]}}	\N	PUBLISHED	2
92	user-019@example.invalid	2022-12-03 19:22:55.516-05	{"market": {"market_analysis": "The feasibility of the market is expected to be viable, not only because of the good reception that has been seen in the natural dyes market, but also because of its added value for the circular economy. It is expected that consumers, knowing the great advantage of the use of the natural additive in the peach yogurt offer, will be well received, even increasing the number of yogurt consumers. Expectations also in European market for BtoB enterprises, which provide additives to food and dairy industries.", "structure_costs_analysis": "Production cost per unit (6 kg):\\nEnergy 229,52\\nRaw material 69,55\\nTotal cost 299,08", "economical_estimated_unit": "kg", "production_estimated_unit": "kg", "economical_estimated_value": 69.43, "production_estimated_value": 49.85, "referent_region_businesses": ["Colorantes Levapan", "Aromcolor", "Aditmaq"], "economical_estimated_currency": 34, "production_estimated_currency": 34}, "regulations": {"regulations": "In some countries the expansion of avocado trees plantations would need a permission, as lately mass production represents an environmental risk for water basins.", "certifications": "For natural dye for food and dairy products use, it is necessary to get the sanitary registration (food consumption permissions).", "waste_management": "After the natural dye extraction, the dried solid residue could continue into the biorefinery process to the next step for the recovery of oil, cellulose, starch and another chemical components that can be include in paper, textile, chemical, bioplastcis, packing and packaging industries.", "indigenous_people_logistics": "N/A", "permissions_access_resource": "N/A"}, "scalability": {"max_unit": "m3", "min_unit": "m3", "max_value": 9.1, "min_value": 0.7, "id_climate": 5, "required_skills": ["chemical engineering", "industrial plant design", "food sciences and engineering"], "required_supplies": ["OxiSelectTM", "Total Antioxidant Capacity (TAC)", "Assay Kit Cell Biolabs", "Filters", "Antibacterial assays", "cytotoxic assays."], "required_equipment": ["Thermo Scientific Centrifuge", "Thermo Scientific vacuum pump", "Mixing Tank", "Shaker", "Grinder", "Dryer", "Filters", "Evaporator", "Condenser"], "annual_availability": 4095, "technical_scalability": "yes", "economical_scalability": "yes", "logistical_scalability": "yes", "technical_scalability_challenges": "In order to scale up, it is necessary to perform stability studies over longer periods of time and test more variables such as different pH, high temperatures and different water contents. The use of NADESs in large scale become an economical limitation, therefore ethanol has been identified as the most feasible solvent.\\nEnergy consumption can be reduced with the implementation of heating systems using steam or hot fluids rather than electrical heating elements.", "economical_scalability_challenges": "The yield is 23%, which is low, but by choosing a relatively cheap raw material it is not so significant in the process, but this can be increased with the addition of a freeze-drying after washing, to extract all the moisture from the seed, which would be optimal for the extraction to be much more effective. \\nIn terms of extraction time, this would decrease by 30%, which is a significant percentage for energy consumption, since the extractor is the equipment with the highest energy consumption.\\nThe performance of the plant can be improved by implementing a plant for secondary products such as bioplastics, from the starch of the biomass residues obtained in the production of the dye, thus closing the cycle and obtaining two different high value-added products with potential applications in the pharmaceutical, nutraceutical, cosmetic, textile, paper and cardboard, packaging, inks, etc. industries.", "logistical_scalability_challenges": "To supply one month's demand of dye, it is necessary to visit 92 locations that use at least 100 avocados per day.    \\nStorage should be in a dark room at a temperature of 15-20°C, avoiding contact with sunlight"}, "sustainability": {"closes_productive_cycle_gap": true, "contributes_circular_economy": "Avocado seeds could become raw material to create a new product instead of being a waste product. The use of natural dyes instead of synthetic chemicals could avoid the production of GHGs.", "contributes_species_preservation": "Avocado is a perennial tree crop. Its seeds are of no use and do not affect any species, therefore its transformation contributes to the revalorization of this residue biomass.", "id_sustainable_development_goals": [12], "reduces_greenhouse_effect_gasses": true, "replaces_materials_fossil_origin": true}, "basic_information": {"id_trl_eu": 1, "id_location": 8, "common_names": ["Aguacate", "Palta"], "biomass_class": "R", "id_source_type": 2, "id_source_class": 22, "id_source_sub_class": 19, "organic_material_name": "Avocado seed", "producing_species_name": "Persea americana", "current_negative_impact": "There are no negative impacts reported", "brief_biomass_description": "The avocado seed is an ideal candidate for biorefinery due to high production and consumption of the fruit, its seed is 30% of the total mass. It has chemical components such as: fatty acids, steroids, potassium, and its antioxidants, antibacterial and cytotoxic properties. Its natural dye can replace tartrazin dye used in food and dairy industries", "current_uses_or_transformations": ["Discarded as waste", "at present"]}, "transformation_process": {"evidences": [{"evidence_url": "https://www.academia.edu/download/51486590/composicion_quimica_d_la_semilla_de_aguacate.pdf", "publishing_year": 2006, "url_description": "Bressani, R., Rodas, B., & Ruíz, A. (2006). La composición química, capacidad oxidativa y valor nutritivo de la semilla de aguacate. Universidad del Valle Guatemala."}, {"evidence_url": "https://www.sciencedirect.com/science/article/pii/S096399690500092X", "publishing_year": 2005, "url_description": "Coïsson, J. D., Travaglia, F., Piana, G., Capasso, M., & Arlorio, M. (2005). Euterpe oleracea juice as a functional pigment for yogurt. Food Research International, 38(8–9), 893–897."}, {"evidence_url": "https://www.sciencedirect.com/science/article/pii/S0960852417309641", "publishing_year": 2017, "url_description": "Dávila, J. A., Rosenberg, M., Castro, E., & Cardona, C. A. (2017). A model biorefinery for avocado (Persea americana mill.) processing. Bioresource technology, 243, 17-29."}, {"evidence_url": "https://www.ingentaconnect.com/content/ben/cpd/2013/00000019/00000034/art00007", "publishing_year": 2013, "url_description": "Dabas, D., M Shegog, R., R Ziegler, G., & D Lambert, J. (2013). Avocado (Persea americana) seed as a source of bioactive phytochemicals. Current pharmaceutical design, 19(34), 6133-6140."}, {"evidence_url": "https://onlinelibrary.wiley.com/doi/abs/10.1111/j.1750-3841.2011.02415.x", "publishing_year": 2011, "url_description": "Dabas, D., Elias, R. J., Lambert, J. D., & Ziegler, G. R. (2011). A colored avocado seed extract as a potential natural colorant. Journal of food science, 76(9), C1335-C1341."}, {"evidence_url": "https://www.academia.edu/download/58336280/Polyphenols-as-Colorants-AFTNSOJ-SE-2-101.pdf", "publishing_year": 2016, "url_description": "Dabas, D. (2016). Polyphenols as colorants. Adv. Food Technol. Nutr. Sci. Open J, S1-S6."}, {"evidence_url": "https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0192577", "publishing_year": 2018, "url_description": "Tremocoldi, M. A., Rosalen, P. L., Franchin, M., Daiuto, R., Augusto, J., Massarioli, P., … Alencar, S. M. De. (2018). Exploration of avocado by-products as natural sources of \\nbioactive compounds, 1–12."}, {"evidence_url": "https://repositorio.usfq.edu.ec/bitstream/23000/9614/1/131784.pdf", "publishing_year": 2020, "url_description": "Bachelor Thesis: Heredia Silva, David Sebastián\\n\\"Estudio de prefactibilidad de una planta de producción de un\\ncolorante natural extraído de la semilla de aguacate para un\\nalimento funcional.\\""}], "free_access": "yes", "licenses_emitted": "no", "brief_description": "Natural colorant was extracted with 2 different solvents: 70% ethanol (EtOH) and glycerol: sodium acetate (3:1) (Gly: NaOAc) (The last one is a Natural Deep Eutectic solvents considered as \\"green\\" - NADES). The approximate average yields obtained were between 13- 19% with EtOH and between 84.2-88.6% with Gly: NaOAc.", "patents_associated": "no", "products_or_services": ["Production of a natural dye"], "associated_pollutants": ["N/A"], "developed_technologies": ["Dye extraction with ethanol and  natural deep eutectic solvents (NADESs)"], "industrial_applications": ["Food industry", "Pharmaceutics", "Nutraceutical", "Cosmetic", "Textile", "Bioplastics", "Paper and cardboard", "Packaging", "Inks"]}}	\N	PUBLISHED	30
\.


--
-- Name: BasicInformation_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."BasicInformation_id_seq"', 65, true);


--
-- Name: Climate_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Climate_id_seq"', 17, true);


--
-- Name: CuratorApplication_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."CuratorApplication_id_seq"', 24, true);


--
-- Name: Currency_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Currency_id_seq"', 37, true);


--
-- Name: DocumentaryEvidence_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."DocumentaryEvidence_id_seq"', 186, true);


--
-- Name: Language_id_language_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Language_id_language_seq"', 1, false);


--
-- Name: Location_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Location_id_seq"', 251, true);


--
-- Name: Market_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Market_id_seq"', 65, true);


--
-- Name: Regulations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Regulations_id_seq"', 65, true);


--
-- Name: Scalability_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Scalability_id_seq"', 65, true);


--
-- Name: SourceClass_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."SourceClass_id_seq"', 38, true);


--
-- Name: SourceSubClass_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."SourceSubClass_id_seq"', 124, true);


--
-- Name: SourceType_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."SourceType_id_seq"', 12, true);


--
-- Name: SustainabilityDevelopmentGoal_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."SustainabilityDevelopmentGoal_id_seq"', 206, true);


--
-- Name: Sustainability_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."Sustainability_id_seq"', 65, true);


--
-- Name: SustainableDevelopmentGoal_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."SustainableDevelopmentGoal_id_seq"', 17, true);


--
-- Name: TechnologyReadinessLevel_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."TechnologyReadinessLevel_id_seq"', 5, true);


--
-- Name: TransformationMetadata_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."TransformationMetadata_id_seq"', 166, true);


--
-- Name: TransformationOBJCuration_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."TransformationOBJCuration_id_seq"', 103, true);


--
-- Name: TransformationProcess_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."TransformationProcess_id_seq"', 65, true);


--
-- Name: UserTransformationOBJ_id_transformation_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public."UserTransformationOBJ_id_transformation_seq"', 231, true);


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


