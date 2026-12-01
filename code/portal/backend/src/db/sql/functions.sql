CREATE OR REPLACE FUNCTION "get_transformation_likes"(id_transformation INT) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE AS
$$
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
$$;

CREATE OR REPLACE FUNCTION "get_transformation_user_liked"(id_transformation INT, id_user VARCHAR(256)) RETURNS jsonb
LANGUAGE plpgsql IMMUTABLE AS
$$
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
$$;

CREATE OR REPLACE FUNCTION "delete_expired_ongoing_curations"(max_age_seconds INT) RETURNS SETOF "TransformationOBJCuration"
LANGUAGE plpgsql VOLATILE AS
$$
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
