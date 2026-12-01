import db from '@common/aws/rds/rdsPostgresClient';
import { AggregatedPartialPublishedTransformationModel, AggregatedPublishedTransformationModel, RequestingUserId } from '@models/TransformationModel';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';

// TODO: Include the curator approver for the transformation.
export const findPublishedTransformationById = async (id: string, lang: string, requestingUserId: RequestingUserId): Promise<AggregatedPublishedTransformationModel | null> => {
  console.info(`Finding published transformation ${id} with context for ${requestingUserId}...`);

  const query = `
SELECT
    jsonb_concat(result::jsonb, jsonb_build_object(
        'likes', get_transformation_likes(id_transformation),
        'user_liked', get_transformation_user_liked(id_transformation, $3)
    )) AS result
FROM "AggregatedPublishedTransformationModel"
    WHERE id_transformation = $1 AND id_language IN (SELECT id_language FROM "Language" WHERE short_name = $2)
    `;
  try {
    const transformation = await db.oneOrNone(query, [id, lang, requestingUserId]);
    return transformation?.result ?? null;
  } catch (error) {
    console.error(`Error finding published transformation ${id} with context for ${requestingUserId}.`);
    throw error;
  }
};

export const listPublishedTransformations = async (lang: string, paginationRequest: PaginationRequest, requestingUserId: RequestingUserId): Promise<WithPagination<AggregatedPartialPublishedTransformationModel[]>> => {
  console.info(`Listing published transformations with context for ${requestingUserId}...`);

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "Transformation"';
      const count = await t.one(countQuery);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const transformationQuery = `
SELECT
    jsonb_concat(result::jsonb, jsonb_build_object(
        'likes', get_transformation_likes(id_transformation),
        'user_liked', get_transformation_user_liked(id_transformation, $2)
    )) AS result
FROM "AggregatedPartialPublishedTransformation"
    WHERE id_language IN (SELECT id_language FROM "Language" WHERE short_name = $1)
    ORDER BY get_transformation_likes(id_transformation)->'bookmark' DESC
    OFFSET $3 LIMIT $4
      `;
      const transformations = await t.manyOrNone(transformationQuery, [lang, requestingUserId, pagination.currentIndex, paginationRequest.limit]);

      return {
        result: transformations ? transformations.map(({ result }) => result) : [],
        pagination
      };
    });
  } catch (error) {
    console.error(`Error listing published transformations with context for ${requestingUserId}.`);
    throw error;
  }
};

export const searchPublishedTransformations = async (lang: string, query: string, paginationRequest: PaginationRequest, requestingUserId: RequestingUserId): Promise<WithPagination<AggregatedPartialPublishedTransformationModel[]>> => {
  console.info(`Searching published transformations for query ${query} with context for ${requestingUserId}...`);

  const preparedQuery = query.replace(/ /g, ' & ');

  try {
    return await db.task(async (t) => {
      const countQuery = `
SELECT count(*) as total FROM "PartialPublishedTransformation"
    WHERE id_transformation IN (
        SELECT id_transformation FROM "PublishedTransformation"
            WHERE to_tsvector('simple', result) @@ to_tsquery('simple', $1)
            GROUP BY id_transformation
    ) AND id_language IN (SELECT id_language FROM "Language" WHERE short_name = $2)
      `;
      const count = await t.one(countQuery, [preparedQuery, lang]);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      // The double ORDER BY is OK because we need to sort the inner search query and the output of it too.
      // The second ORDER BY will only run on max $LIMIT number of rows.
      const transformationQuery = `
SELECT
    jsonb_concat(result::jsonb, jsonb_build_object(
      'likes', get_transformation_likes(id_transformation),
      'user_liked', get_transformation_user_liked(id_transformation, $3)
    )) AS result
FROM "AggregatedPartialPublishedTransformation"
    WHERE id_transformation IN (
        SELECT id_transformation FROM "PublishedTransformation"
            WHERE to_tsvector('simple', result) @@ to_tsquery('simple', $1)
            ORDER BY get_transformation_likes(id_transformation)->'bookmark' DESC
            OFFSET $4
            LIMIT $5
    ) AND id_language IN (SELECT id_language FROM "Language" WHERE short_name = $2)
    ORDER BY get_transformation_likes(id_transformation)->'bookmark' DESC
      `;
      const transformations = await t.manyOrNone(transformationQuery, [preparedQuery, lang, requestingUserId, pagination.currentIndex, paginationRequest.limit]);

      return {
        result: transformations ? transformations.map(({ result }) => result) : [],
        pagination
      };
    });
  } catch (error) {
    console.error(`Error searching published transformations for query ${query} with context for ${requestingUserId}.`);
    throw error;
  }
};
