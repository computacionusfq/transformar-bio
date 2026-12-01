import db from '@common/aws/rds/rdsPostgresClient';
import {
  AggregatedUserTransformationObjectModel,
  TransformationObjectModel,
  TransformationStatus,
  UserTransformationObjectModel
} from '@models/TransformationModel';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';

export const listUnpublishedTransformationsForUser = async (email: string, paginationRequest: PaginationRequest): Promise<WithPagination<AggregatedUserTransformationObjectModel[]>> => {
  console.info(`Listing all unpublished transformations for ${email}...`);

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "UserTransformationOBJ" WHERE id_user = $1';
      const count = await t.one(countQuery, [email]);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const query = 'SELECT result FROM "AggregatedUserTransformationOBJ" WHERE id_user = $1 ORDER BY created_at DESC OFFSET $2 LIMIT $3';
      const transformations = await t.manyOrNone(query, [email, pagination.currentIndex, paginationRequest.limit]);

      return {
        result: transformations ? transformations.map(({ result }) => result) : [],
        pagination
      };
    });
  } catch (error) {
    console.error(`Error listing all unpublished transformations for ${email}.`);
    throw error;
  }
};

export const findUnpublishedTransformationForUserById = async (email: string, id: string): Promise<AggregatedUserTransformationObjectModel | null> => {
  console.info(`Finding unpublished transformation ${id} for ${email}...`);

  const query = 'SELECT result FROM "AggregatedUserTransformationOBJ" WHERE id_user = $1 AND id_transformation = $2';
  try {
    const transformation = await db.oneOrNone(query, [email, id]);
    return transformation ? transformation.result : null;
  } catch (error) {
    console.error(`Error finding unpublished transformation ${id} for ${email}.`);
    throw error;
  }
};

export const updateUnpublishedTransformationForUserById = async (email: string, id: string, data: TransformationObjectModel): Promise<UserTransformationObjectModel | null> => {
  console.info(`Updating unpublished transformation ${id} for ${email}...`);

  try {
    return await db.tx(async (t) => {
      const findQuery = 'SELECT * FROM "UserTransformationOBJ" WHERE id_user = $1 AND id_transformation = $2';
      const storedTransformation = await t.oneOrNone(findQuery, [email, id]) as UserTransformationObjectModel;

      if (!storedTransformation) {
        return null;
      }

      const newTransformationObject = {
        ...storedTransformation.transformation_obj,
        ...data
      };

      const updateQuery = 'UPDATE "UserTransformationOBJ" SET transformation_obj = $1 WHERE id_user = $2 AND id_transformation = $3 RETURNING *';
      return t.one(updateQuery, [newTransformationObject, email, id]);
    });
  } catch (error) {
    console.error(`Error updating unpublished transformation ${id} for ${email}.`);
    throw error;
  }
};

export const deleteUnpublishedTransformationForUserById = async (email: string, id: string): Promise<UserTransformationObjectModel | null> => {
  console.info(`Deleting unpublished transformation ${id} for ${email}...`);

  try {
    return db.tx(async (t) => {
      const curationQuery = 'DELETE FROM "TransformationOBJCuration" WHERE id_transformation = $1';
      await t.none(curationQuery, [id]);

      const transformationQuery = 'DELETE FROM "UserTransformationOBJ" WHERE id_user = $1 AND id_transformation = $2 RETURNING *';
      const deletedTransformation = await t.oneOrNone<UserTransformationObjectModel>(transformationQuery, [email, id]);
      if (!deletedTransformation) {
        return null;
      }

      const metadataQuery = 'DELETE FROM "TransformationMetadata" WHERE id = $1';
      await t.none(metadataQuery, [deletedTransformation.id_metadata]);

      return deletedTransformation;
    });
  } catch (error) {
    console.error(`Error deleting unpublished transformation ${id} for ${email}.`);
    throw error;
  }
};

export const requestCurationForTransformationForUserById = async (email: string, id: string): Promise<UserTransformationObjectModel | null> => {
  console.info(`Finishing unpublished transformation ${id} for ${email}...`);

  const status: TransformationStatus = 'AWAITING_CURATION';
  const query = 'UPDATE "UserTransformationOBJ" SET status = $1 WHERE id_user = $2 AND id_transformation = $3 RETURNING *';
  try {
    return await db.oneOrNone(query, [status, email, id]);
  } catch (error) {
    console.error(`Error finishing unpublished transformation ${id} for ${email}.`);
    throw error;
  }
};
