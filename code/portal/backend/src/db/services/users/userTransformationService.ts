import db from '@common/aws/rds/rdsPostgresClient';
import { AggregatedPartialPublishedTransformationModel, RequestingUserId } from '@models/TransformationModel';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';

export const listPublishedTransformationsByUser = async (lang: string, email: string, paginationRequest: PaginationRequest, requestingUserId: RequestingUserId): Promise<WithPagination<AggregatedPartialPublishedTransformationModel[]>> => {
  console.info(`Listing published transformations by ${email} with context for ${requestingUserId}...`);

  try {
    return await db.task(async (t) => {
      const countQuery = `SELECT COUNT(*) AS total FROM "UserTransformation" WHERE id_user = $1`;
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
        SELECT id_transformation FROM "UserTransformation"
            WHERE id_user = $1
            ORDER BY created_at DESC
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
    console.error(`Error listing published transformations by ${email} with context for ${requestingUserId}.`);
    throw error;
  }
};
