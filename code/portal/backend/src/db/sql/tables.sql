CREATE TABLE IF NOT EXISTS "User" (
    email VARCHAR(256) NOT NULL PRIMARY KEY UNIQUE,
    sub VARCHAR(256) NOT NULL UNIQUE,
    username VARCHAR(20) NOT NULL UNIQUE,
    given_name VARCHAR(45) NOT NULL,
    family_name VARCHAR(45) NOT NULL,
    locale VARCHAR(5) NOT NULL,
    role VARCHAR(45) NOT NULL,
    picture VARCHAR(256) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    email_verified BOOLEAN NOT NULL,
    institution_name VARCHAR(256) NOT NULL,
    institution_position VARCHAR(256) NOT NULL,
    professional_affiliation VARCHAR(256) NOT NULL,
    location_country VARCHAR(256) NOT NULL,
    location_province VARCHAR(256) NOT NULL,
    location_city VARCHAR(256) NOT NULL,
    phone VARCHAR(45) NULL,
    socials_website VARCHAR(256) NULL,
    socials_facebook VARCHAR(256) NULL,
    socials_instagram VARCHAR(256) NULL,
    socials_twitter VARCHAR(256) NULL,
    socials_linkedin VARCHAR(256) NULL,
    bio VARCHAR(1000) NULL,
    email_notifications_enabled BOOLEAN DEFAULT true
);

CREATE TABLE IF NOT EXISTS "Language" (
    id_language SERIAL NOT NULL PRIMARY KEY UNIQUE,
    name VARCHAR(40) NOT NULL UNIQUE,
    short_name VARCHAR(2) NOT NULL UNIQUE,
    "default" BOOLEAN NOT NULL DEFAULT false
);

CREATE TABLE IF NOT EXISTS "TransformationMetadata" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    picture VARCHAR(256) NOT NULL
);

CREATE TABLE IF NOT EXISTS "Transformation" (
    id_transformation INT NOT NULL PRIMARY KEY,
    id_metadata INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    CONSTRAINT fk_TransformationMetadata FOREIGN KEY ("id_metadata")
        REFERENCES "TransformationMetadata" MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "TransformationLanguage" (
    id_transformation INT NOT NULL,
    id_language INT NOT NULL,
    original BOOLEAN NOT NULL,
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "UserTransformation" (
    id_user VARCHAR(256) NOT NULL,
    id_transformation INT NOT NULL,
    log TEXT,
    CONSTRAINT pk_UserTransformation PRIMARY KEY ("id_user", "id_transformation"),
    CONSTRAINT uq_pk_UserTransformation UNIQUE ("id_user", "id_transformation"),
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_User FOREIGN KEY ("id_user")
        REFERENCES "User" ("email") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "UserTransformationOBJ" (
    id_transformation SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_user VARCHAR(256) NOT NULL,
    id_metadata INT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    transformation_obj JSONB NOT NULL,
    log_description TEXT,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT fk_User FOREIGN KEY ("id_user")
        REFERENCES "User" ("email") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_TransformationMetadata FOREIGN KEY ("id_metadata")
        REFERENCES "TransformationMetadata" MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "TransformationOBJCuration" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation INT NOT NULL,
    id_curator VARCHAR(256) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    comment_basic_information TEXT,
    comment_transformation_process TEXT,
    comment_scalability TEXT,
    comment_sustainability TEXT,
    comment_market TEXT,
    comment_regulations TEXT,
    publish BOOLEAN,
    committed BOOLEAN NOT NULL,
    CONSTRAINT fk_UserTransformationOBJ FOREIGN KEY ("id_transformation")
        REFERENCES "UserTransformationOBJ" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_User FOREIGN KEY ("id_curator")
        REFERENCES "User" ("email") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Climate" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    name VARCHAR(256) NOT NULL,
    CONSTRAINT pk_Climate PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_Climate UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Currency" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    name VARCHAR(256) NOT NULL,
    unit VARCHAR(3) NOT NULL,
    CONSTRAINT pk_Currency PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_Currency UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Location" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    name VARCHAR(256) NOT NULL,
    short_name VARCHAR(2) NOT NULL,
    CONSTRAINT pk_Location PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_Location UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "SourceClass" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    class VARCHAR(256) NOT NULL,
    CONSTRAINT pk_SourceClass PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_SourceClass UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "SourceSubClass" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    sub_class VARCHAR(256) NOT NULL,
    CONSTRAINT pk_SourceSubClass PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_SourceSubClass UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "SourceType" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    type VARCHAR(256) NOT NULL,
    CONSTRAINT pk_SourceType PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_SourceType UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "TechnologyReadinessLevel" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    name VARCHAR(256) NOT NULL,
    CONSTRAINT pk_TechnologyReadinessLevel PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_TechnologyReadinessLevel UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "SustainableDevelopmentGoal" (
    id SERIAL NOT NULL,
    id_language INT NOT NULL,
    goal VARCHAR(256) NOT NULL,
    CONSTRAINT pk_SustainableDevelopmentGoal PRIMARY KEY ("id", "id_language"),
    CONSTRAINT uq_pk_SustainableDevelopmentGoal UNIQUE ("id", "id_language"),
    CONSTRAINT fk_Language FOREIGN KEY ("id_language")
        REFERENCES "Language" ("id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "BasicInformation" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation INT NOT NULL,
    id_language INT NOT NULL,
    id_source_type INT NOT NULL,
    id_source_class INT NOT NULL,
    id_source_sub_class INT NOT NULL,
    id_location INT NOT NULL,
    id_trl_eu INT NOT NULL,
    producing_species_name VARCHAR(400) NOT NULL,
    common_names VARCHAR(400)[] NOT NULL,
    biomass_class VARCHAR(3) NOT NULL,
    organic_material_name VARCHAR(400) NOT NULL,
    brief_biomass_description VARCHAR(550) NOT NULL,
    current_uses_or_transformations VARCHAR(400)[] NOT NULL,
    current_negative_impact VARCHAR(550) NOT NULL,
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_SourceType FOREIGN KEY ("id_source_type", "id_language")
        REFERENCES "SourceType" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_SourceClass FOREIGN KEY ("id_source_class", "id_language")
        REFERENCES "SourceClass" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_SourceSubClass FOREIGN KEY ("id_source_sub_class", "id_language")
        REFERENCES "SourceSubClass" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_Location FOREIGN KEY ("id_location", "id_language")
        REFERENCES "Location" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_TechnologyReadinessLevel FOREIGN KEY ("id_trl_eu", "id_language")
        REFERENCES "TechnologyReadinessLevel" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "TransformationProcess" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation INT NOT NULL,
    id_language INT NOT NULL,
    brief_description VARCHAR(550) NOT NULL,
    developed_technologies VARCHAR(400)[] NOT NULL,
    products_or_services VARCHAR(400)[] NOT NULL,
    industrial_applications VARCHAR(400)[] NOT NULL,
    associated_pollutants VARCHAR(400)[] NOT NULL,
    patents_associated VARCHAR(3) NOT NULL,
    licenses_emitted VARCHAR(3) NOT NULL,
    free_access VARCHAR(3) NOT NULL,
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "DocumentaryEvidence" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation_process INT NOT NULL,
    evidence_url VARCHAR(512) NOT NULL,
    url_description VARCHAR(1600) NOT NULL,
    publishing_year INT NOT NULL,
    CONSTRAINT fk_TransformationProcess FOREIGN KEY ("id_transformation_process")
        REFERENCES "TransformationProcess" ("id") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Scalability" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation INT NOT NULL,
    id_language INT NOT NULL,
    id_climate INT NOT NULL,
    technical_scalability VARCHAR(3) NOT NULL,
    technical_scalability_challenges TEXT NOT NULL,
    required_equipment VARCHAR(400)[],
    required_supplies VARCHAR(400)[],
    required_skills VARCHAR(400)[],
    min_value NUMERIC,
    min_unit VARCHAR(128),
    max_value NUMERIC,
    max_unit VARCHAR(128),
    logistical_scalability VARCHAR(3) NOT NULL,
    logistical_scalability_challenges TEXT NOT NULL,
    economical_scalability VARCHAR(3) NOT NULL,
    economical_scalability_challenges TEXT NOT NULL,
    geographical_location JSONB,
    annual_availability INT,
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_Climate FOREIGN KEY ("id_climate", "id_language")
        REFERENCES "Climate" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Sustainability" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation INT NOT NULL,
    id_language INT NOT NULL,
    contributes_species_preservation VARCHAR(1600) NOT NULL,
    contributes_circular_economy VARCHAR(1600) NOT NULL,
    closes_productive_cycle_gap BOOLEAN NOT NULL,
    replaces_materials_fossil_origin BOOLEAN NOT NULL,
    reduces_greenhouse_effect_gasses BOOLEAN NOT NULL,
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "SustainabilityDevelopmentGoal" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_sustainability INT NOT NULL,
    id_sustainable_development_goal INT NOT NULL,
    id_language INT NOT NULL,
    CONSTRAINT fk_Sustainability FOREIGN KEY ("id_sustainability")
        REFERENCES "Sustainability" ("id") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_SustainableDevelopmentGoal FOREIGN KEY ("id_sustainable_development_goal", "id_language")
        REFERENCES "SustainableDevelopmentGoal" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Market" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation INT NOT NULL,
    id_language INT NOT NULL,
    production_estimated_value NUMERIC,
    production_estimated_currency INT,
    production_estimated_unit VARCHAR(128),
    market_analysis TEXT,
    economical_estimated_value NUMERIC,
    economical_estimated_currency INT,
    economical_estimated_unit VARCHAR(128),
    structure_costs_analysis TEXT,
    referent_region_businesses VARCHAR(400)[],
    donors_financing_institutions VARCHAR(400)[],
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_Currency_production_estimated_currency FOREIGN KEY ("production_estimated_currency", "id_language")
        REFERENCES "Currency" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_Currency_economical_estimated_currency FOREIGN KEY ("economical_estimated_currency", "id_language")
        REFERENCES "Currency" ("id", "id_language") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "Regulations" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_transformation INT NOT NULL,
    id_language INT NOT NULL,
    indigenous_people_logistics VARCHAR(1600),
    permissions_access_resource VARCHAR(1600),
    regulations VARCHAR(1600),
    certifications VARCHAR(1600),
    quality_risks_standards VARCHAR(1600),
    waste_management VARCHAR(1600),
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "CuratorApplication" (
    id SERIAL NOT NULL PRIMARY KEY UNIQUE,
    id_applicant VARCHAR(256) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    description VARCHAR(512) NOT NULL,
    accepted BOOLEAN,
    CONSTRAINT fk_User FOREIGN KEY ("id_applicant")
        REFERENCES "User" ("email") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE TABLE IF NOT EXISTS "CrowdSourcingLike" (
    type INT NOT NULL PRIMARY KEY UNIQUE,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS "UserTransformationCrowdSourcingLike" (
    type INT NOT NULL,
    id_user VARCHAR(256) NOT NULL,
    id_transformation INT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    CONSTRAINT pk_UserTransformationCrowdSourcingLike PRIMARY KEY ("type", "id_user", "id_transformation"),
    CONSTRAINT uq_pk_UserTransformationCrowdSourcingLike UNIQUE ("type", "id_user", "id_transformation"),
    CONSTRAINT fk_Type FOREIGN KEY ("type")
        REFERENCES "CrowdSourcingLike" ("type") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_User FOREIGN KEY ("id_user")
        REFERENCES "User" ("email") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fk_Transformation FOREIGN KEY ("id_transformation")
        REFERENCES "Transformation" ("id_transformation") MATCH SIMPLE
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);
