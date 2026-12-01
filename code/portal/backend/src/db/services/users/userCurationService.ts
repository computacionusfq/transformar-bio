import db from '@common/aws/rds/rdsPostgresClient';
import { AggregatedPartialPublishedTransformationModel, RequestingUserId } from '@models/TransformationModel';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';

export const listPublishedCuratedTransformationsByUser = async (lang: string, email: string, paginationRequest: PaginationRequest, requestingUserId: RequestingUserId): Promise<WithPagination<AggregatedPartialPublishedTransformationModel[]>> => {
  console.info(`Listing curated published transformations by ${email} with context for ${requestingUserId}...`);

  try {
    return await db.task(async (t) => {
      const countQuery = `
SELECT COUNT(DISTINCT C.id_transformation) AS total
    FROM "TransformationOBJCuration" AS C
    LEFT JOIN "UserTransformationOBJ" T on T.id_transformation = C.id_transformation
    WHERE C.id_curator = $1 AND T.status = 'PUBLISHED'
    `;
      const count = await t.one(countQuery, [email]);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const query = `
SELECT
    jsonb_concat(result::jsonb, jsonb_build_object(
        'likes', get_transformation_likes(id_transformation),
        'user_liked', get_transformation_user_liked(id_transformation, $3)
    )) AS result
FROM "AggregatedPartialPublishedTransformation"
    WHERE id_transformation IN (
        SELECT C.id_transformation FROM "TransformationOBJCuration" AS C
            WHERE C.id_curator = $1
            ORDER BY C.created_at DESC
            OFFSET $4
            LIMIT $5
    ) AND id_language IN (SELECT id_language FROM "Language" WHERE short_name = $2)
      `;

      const transformations = await t.manyOrNone(query, [email, lang, requestingUserId, pagination.currentIndex, paginationRequest.limit]) ?? [];

      return {
        result: transformations.map(({ result }) => result),
        pagination
      };
    });
  } catch (error) {
    console.error(`Error listing curated published transformations by ${email} with context for ${requestingUserId}.`);
    throw error;
  }
};

export const getNotifiableCuratorsWithTransformationCount = async (): Promise<[string[], number]> => {
  console.info('Listing notifiable curators emails...');

  try {
    return await db.task(async (t) => {
      const curatorQuery = `
SELECT json_agg(email) AS result FROM "User"
    WHERE role = 'EXPERT' AND email_notifications_enabled = true
  `;
      const curators = (await t.one(curatorQuery)).result ?? [];

      const transformationCountQuery = "SELECT COUNT(*) AS total FROM \"UserTransformationOBJ\" WHERE status = 'AWAITING_CURATION'";
      const count = await t.one(transformationCountQuery);
      const total = parseInt(count.total, 10);

      return [curators, total];
    });
  } catch (error) {
    console.error(`Error listing notifiable curators emails.`);
    throw error;
  }
};
