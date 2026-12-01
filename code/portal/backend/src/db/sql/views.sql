CREATE OR REPLACE VIEW "PublicUser" AS
    SELECT
        username, given_name, family_name, picture,
        bio, role, created_at,
        institution_name, institution_position, professional_affiliation,
        location_country, location_province, location_city,
        email, phone,
        socials_website, socials_facebook, socials_instagram, socials_twitter, socials_linkedin
    FROM "User";

CREATE OR REPLACE VIEW "PartialUser" AS
    SELECT
        username, given_name, family_name, email,
        picture, bio, sub, role, socials_linkedin
    FROM "User";

CREATE OR REPLACE VIEW "AggregatedBasicInformation" AS
    SELECT
        B.id_transformation, B.id_language,
        B.producing_species_name, B.common_names, B.biomass_class,
        B.organic_material_name, B.brief_biomass_description, B.current_uses_or_transformations,
        B.current_negative_impact,

        S.type as source_type,
        C.class as source_class,
        SC.sub_class as source_sub_class,
        T.name as trl_eu,
        json_build_object(
            'name', L.name,
            'short_name', L.short_name
        ) AS location

    FROM "BasicInformation" AS B
        LEFT JOIN "SourceType" AS S ON B.id_source_type = S.id AND B.id_language = S.id_language
        LEFT JOIN "SourceClass" AS C ON B.id_source_class = C.id AND B.id_language = C.id_language
        LEFT JOIN "SourceSubClass" AS SC ON B.id_source_sub_class = SC.id AND B.id_language = SC.id_language
        LEFT JOIN "TechnologyReadinessLevel" AS T ON B.id_trl_eu = T.id AND B.id_language = T.id_language
        LEFT JOIN "Location" AS L ON B.id_location = L.id AND B.id_language = L.id_language;

CREATE OR REPLACE VIEW "AggregatedTransformationProcess" AS
    SELECT
        P.id_transformation, P.id_language,
        P.developed_technologies, P.products_or_services, P.industrial_applications,
        P.associated_pollutants, P.patents_associated, P.licenses_emitted,
        P.free_access, P.brief_description,

        json_agg(json_build_object(
            'evidence_url', E.evidence_url,
            'url_description', E.url_description,
            'publishing_year', E.publishing_year
        )) AS evidences

    FROM "TransformationProcess" AS P
        LEFT JOIN "DocumentaryEvidence" AS E ON P.id = E.id_transformation_process
        GROUP BY P.id_transformation, P.id_language,
        P.developed_technologies, P.products_or_services, P.industrial_applications,
        P.associated_pollutants, P.patents_associated, P.licenses_emitted,
        P.free_access, P.brief_description;

CREATE OR REPLACE VIEW "AggregatedScalability" AS
    SELECT
        S.id_transformation, S.id_language,
        S.required_equipment, S.required_supplies, S.required_skills,
        S.min_value, S.min_unit,
        S.max_value, S.max_unit,
        S.logistical_scalability, S.logistical_scalability_challenges,
        S.economical_scalability, S.economical_scalability_challenges,
        S.technical_scalability, S.technical_scalability_challenges,
        S.geographical_location, S.annual_availability,

        C.name AS climate

    FROM "Scalability" AS S
        LEFT JOIN "Climate" AS C ON S.id_climate = C.id AND S.id_language = C.id_language;

CREATE OR REPLACE VIEW "AggregatedSustainability" AS
    SELECT
        S.id_transformation, S.id_language,
        S.contributes_species_preservation, S.contributes_circular_economy, S.closes_productive_cycle_gap,
        S.replaces_materials_fossil_origin, S.reduces_greenhouse_effect_gasses,

        json_agg(
            G.goal
        ) AS sustainable_development_goals

    FROM "Sustainability" AS S
        LEFT JOIN "SustainabilityDevelopmentGoal" AS J ON S.id = J.id_sustainability AND S.id_language = J.id_language
        LEFT JOIN "SustainableDevelopmentGoal" AS G ON J.id_sustainable_development_goal = G.id AND S.id_language = G.id_language
        GROUP BY S.id_transformation, S.id_language,
        S.contributes_species_preservation, S.contributes_circular_economy, S.closes_productive_cycle_gap,
        S.replaces_materials_fossil_origin, S.reduces_greenhouse_effect_gasses;

CREATE OR REPLACE VIEW "AggregatedMarket" AS
    SELECT
        M.id_transformation, M.id_language,
        M.production_estimated_value, M.production_estimated_unit,
        M.economical_estimated_value, M.economical_estimated_unit,
        M.market_analysis, M.structure_costs_analysis,
        M.referent_region_businesses, M.donors_financing_institutions,

        json_build_object(
            'name', PEC.name,
            'unit', PEC.unit
        ) AS production_estimated_currency,

        json_build_object(
            'name', EEC.name,
            'unit', EEC.unit
        ) AS economical_estimated_currency

    FROM "Market" AS M
        LEFT JOIN "Currency" AS PEC ON M.production_estimated_currency = PEC.id AND M.id_language = PEC.id_language
        LEFT JOIN "Currency" AS EEC ON M.economical_estimated_currency = EEC.id AND M.id_language = EEC.id_language;

CREATE OR REPLACE VIEW "AggregatedRegulations" AS
    SELECT
        R.id_transformation, R.id_language,
        R.indigenous_people_logistics, R.permissions_access_resource, R.regulations,
        R.certifications, R.quality_risks_standards, R.waste_management
    FROM "Regulations" AS R;

CREATE OR REPLACE VIEW "PublishedTransformation" AS
    SELECT
        T.id_transformation, L.id_language,

        json_build_object(
            'id_transformation', T.id_transformation,
            'id_language', L.id_language,
            'status', T.status,
            'created_at', T.created_at,
            'original_language', L.original,

            'basic_information', json_build_object(
                'producing_species_name', P1.producing_species_name,
                'common_names', P1.common_names,
                'biomass_class', P1.biomass_class,
                'organic_material_name', P1.organic_material_name,
                'brief_biomass_description', P1.brief_biomass_description,
                'current_uses_or_transformations', P1.current_uses_or_transformations,
                'current_negative_impact', P1.current_negative_impact,
                'source_type', P1.source_type,
                'source_class', P1.source_class,
                'source_sub_class', P1.source_sub_class,
                'trl_eu', P1.trl_eu,
                'location', P1.location
            ),

            'transformation_process', json_build_object(
                'developed_technologies', P2.developed_technologies,
                'products_or_services', P2.products_or_services,
                'industrial_applications', P2.industrial_applications,
                'associated_pollutants', P2.associated_pollutants,
                'patents_associated', P2.patents_associated,
                'licenses_emitted', P2.licenses_emitted,
                'free_access', P2.free_access,
                'brief_description', P2.brief_description,
                'evidences', P2.evidences
            ),

            'scalability', json_build_object(
                'required_equipment', P3.required_equipment,
                'required_supplies', P3.required_supplies,
                'required_skills', P3.required_skills,
                'min_value', P3.min_value,
                'min_unit', P3.min_unit,
                'max_value', P3.max_value,
                'max_unit', P3.max_unit,
                'logistical_scalability', P3.logistical_scalability,
                'logistical_scalability_challenges', P3.logistical_scalability_challenges,
                'economical_scalability', P3.economical_scalability,
                'economical_scalability_challenges', P3.economical_scalability_challenges,
                'technical_scalability', P3.technical_scalability,
                'technical_scalability_challenges', P3.technical_scalability_challenges,
                'geographical_location', P3.geographical_location,
                'annual_availability', P3.annual_availability,
                'climate', P3.climate
            ),

            'sustainability', json_build_object(
                'contributes_species_preservation', P4.contributes_species_preservation,
                'contributes_circular_economy', P4.contributes_circular_economy,
                'closes_productive_cycle_gap', P4.closes_productive_cycle_gap,
                'replaces_materials_fossil_origin', P4.replaces_materials_fossil_origin,
                'reduces_greenhouse_effect_gasses', P4.reduces_greenhouse_effect_gasses,
                'sustainable_development_goals', P4.sustainable_development_goals
            ),

            'market', json_build_object(
                'production_estimated_value', P5.production_estimated_value,
                'production_estimated_unit', P5.production_estimated_unit,
                'production_estimated_currency', P5.production_estimated_currency,
                'economical_estimated_value', P5.economical_estimated_value,
                'economical_estimated_unit', P5.economical_estimated_unit,
                'economical_estimated_currency', P5.economical_estimated_currency,
                'market_analysis', P5.market_analysis,
                'structure_costs_analysis', P5.structure_costs_analysis,
                'referent_region_businesses', P5.referent_region_businesses,
                'donors_financing_institutions', P5.donors_financing_institutions
            ),

            'regulations', json_build_object(
                'indigenous_people_logistics', P6.indigenous_people_logistics,
                'permissions_access_resource', P6.permissions_access_resource,
                'regulations', P6.regulations,
                'certifications', P6.certifications,
                'quality_risks_standards', P6.quality_risks_standards,
                'waste_management', P6.waste_management
            ),

            'metadata', json_build_object(
                'picture', M.picture
            )
        ) AS result

    FROM "Transformation" AS T
        LEFT JOIN "TransformationLanguage" AS L ON T.id_transformation = L.id_transformation
        LEFT JOIN "AggregatedBasicInformation" AS P1 ON T.id_transformation = P1.id_transformation AND P1.id_transformation = L.id_transformation AND P1.id_language = L.id_language
        LEFT JOIN "AggregatedTransformationProcess" AS P2 ON T.id_transformation = P2.id_transformation AND P2.id_transformation = L.id_transformation AND P2.id_language = L.id_language
        LEFT JOIN "AggregatedScalability" AS P3 ON T.id_transformation = P3.id_transformation AND P3.id_transformation = L.id_transformation AND P3.id_language = L.id_language
        LEFT JOIN "AggregatedSustainability" AS P4 ON T.id_transformation = P4.id_transformation AND P4.id_transformation = L.id_transformation AND P4.id_language = L.id_language
        LEFT JOIN "AggregatedMarket" AS P5 ON T.id_transformation = P5.id_transformation AND P5.id_transformation = L.id_transformation AND P5.id_language = L.id_language
        LEFT JOIN "AggregatedRegulations" AS P6 ON T.id_transformation = P6.id_transformation AND P6.id_transformation = L.id_transformation AND P6.id_language = L.id_language
        LEFT JOIN "TransformationMetadata" AS M ON T.id_metadata = M.id;

CREATE OR REPLACE VIEW "PartialPublishedTransformation" AS
    SELECT
        T.id_transformation, L.id_language,
        B.producing_species_name, B.brief_biomass_description,
        B.common_names, B.organic_material_name,
        M.picture, T.created_at

    FROM "Transformation" AS T
        LEFT JOIN "TransformationLanguage" AS L ON T.id_transformation = L.id_transformation
        LEFT JOIN "BasicInformation" AS B ON T.id_transformation = B.id_transformation AND B.id_transformation = L.id_transformation AND B.id_language = L.id_language
        LEFT JOIN "TransformationMetadata" AS M ON T.id_metadata = M.id;

CREATE OR REPLACE VIEW "AggregatedPartialPublishedTransformation" AS
    SELECT
        T.id_transformation, T.id_language, T.created_at,
        json_build_object(
            'transformation', T,
            'author', U
        ) AS result

    FROM "PartialPublishedTransformation" AS T
        LEFT JOIN "UserTransformation" AS UT ON T.id_transformation = UT.id_transformation
        LEFT JOIN "PartialUser" AS U ON U.email = UT.id_user;

CREATE OR REPLACE VIEW "AggregatedPublishedTransformationModel" AS
    SELECT
        T.id_transformation, T.id_language,
        json_build_object(
            'transformation', T.result,
            'author', U
        ) AS result

    FROM "PublishedTransformation" AS T
        LEFT JOIN "UserTransformation" AS UT ON T.id_transformation = UT.id_transformation
        LEFT JOIN "PartialUser" AS U ON U.email = UT.id_user;

CREATE OR REPLACE VIEW "AggregatedUserTransformationOBJ" AS
    SELECT
        T.id_transformation, T.id_user, T.status, T.created_at,

        json_build_object(
            'id_transformation', T.id_transformation,
            'created_at', T.created_at,
            'transformation_obj', T.transformation_obj,
            'log_description', T.log_description,
            'status', T.status,
            'author', U,
            'metadata', json_build_object(
                'picture', M.picture
            )
        ) AS result

    FROM "UserTransformationOBJ" AS T
        LEFT JOIN "TransformationMetadata" AS M ON T.id_metadata = M.id
        LEFT JOIN "PartialUser" AS U ON T.id_user = U.email;

CREATE OR REPLACE VIEW "AggregatedCuratorApplication" AS
    SELECT
        C.id, C.id_applicant, C.created_at, C.accepted,

        json_build_object(
            'id', C.id,
            'id_applicant', C.id_applicant,
            'created_at', C.created_at,
            'description', C.description,
            'accepted', C.accepted,
            'applicant', U
        ) AS result

    FROM "CuratorApplication" AS C
        LEFT JOIN "PartialUser" U on U.email = C.id_applicant;

CREATE OR REPLACE VIEW "AggregatedCurationForUserTransformationOBJ" AS
    SELECT
        C.id, C.id_transformation, C.id_curator, C.created_at, C.committed,
        T.status,

        json_build_object(
            'curation', C.*,
            'transformation', json_build_object(
                'id_transformation', T.id_transformation,
                'created_at', T.created_at,
                'transformation_obj', T.transformation_obj,
                'log_description', T.log_description,
                'status', T.status,
                'author', U,
                'metadata', json_build_object(
                    'picture', M.picture
                )
            )
        ) AS result

    FROM "TransformationOBJCuration" AS C
        LEFT JOIN "UserTransformationOBJ" AS T ON C.id_transformation = T.id_transformation
        LEFT JOIN "TransformationMetadata" AS M ON T.id_metadata = M.id
        LEFT JOIN "PartialUser" AS U ON T.id_user = U.email;
