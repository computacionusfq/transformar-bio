import db, { pgp } from '@common/aws/rds/rdsPostgresClient';
import { TransformationCurationModel, TransformationStatus, AggregatedCurationForUserTransformationOBJModel } from '@models/TransformationModel';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';
import { TransformationCurationUpdateSchema } from '@schemas/CurationSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const curationColumnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(TransformationCurationUpdateSchema).map((key) => {
  return optional(key);
}));

export const deleteOngoingCurationForUserById = async (curatorEmail: string, curationId: string): Promise<TransformationCurationModel | null> => {
  console.info(`Deleting ongoing curation ${curationId} for curator ${curatorEmail}...`);

  try {
    return await db.tx(async (t) => {
      const curationDeleteQuery = 'DELETE FROM "TransformationOBJCuration" WHERE id = $1 AND id_curator = $2 AND NOT committed RETURNING *';
      const curation = await t.oneOrNone(curationDeleteQuery, [curationId, curatorEmail]);
      if (!curation) {
        return null;
      }

      const newTransformationStatus: TransformationStatus = 'AWAITING_CURATION';
      const transformationUpdateQuery = 'UPDATE "UserTransformationOBJ" SET status = $2 WHERE id_transformation = $1';
      await t.none(transformationUpdateQuery, [curation.id_transformation, newTransformationStatus]);

      return curation;
    });
  } catch (error) {
    console.error(`Error deleting ongoing curation ${curationId} for curator ${curatorEmail}.`);
    throw error;
  }
};

export const listOngoingCurationsForUser = async (curatorEmail: string, paginationRequest: PaginationRequest): Promise<WithPagination<AggregatedCurationForUserTransformationOBJModel[]>> => {
  console.info(`Listing ongoing curations for curator ${curatorEmail}...`);

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "TransformationOBJCuration" WHERE id_curator = $1 AND NOT committed';
      const count = await t.one(countQuery, [curatorEmail]);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const curationQuery = 'SELECT result FROM "AggregatedCurationForUserTransformationOBJ" WHERE id_curator = $1 AND NOT committed';
      const curations = await t.manyOrNone(curationQuery, [curatorEmail]);

      return {
        result: curations.map(({ result }) => result),
        pagination
      };
    });
  } catch (error) {
    console.error(`Error listing ongoing curations for curator ${curatorEmail}.`);
    throw error;
  }
};

export const updateOngoingCurationForUserById = async (curatorEmail: string, curationId: string, curation: Partial<TransformationCurationModel>): Promise<TransformationCurationModel | null> => {
  console.info(`Updating ongoing curation ${curationId} for curator ${curatorEmail}...`);

  const query = `${pgp.helpers.update(curation, curationColumnSet, 'TransformationOBJCuration')} WHERE id = $1 AND id_curator = $2 AND NOT committed RETURNING *`;
  try {
    return await db.oneOrNone(query, [curationId, curatorEmail]);
  } catch (error) {
    console.error(`Error updating ongoing curation ${curationId} for curator ${curatorEmail}.`);
    throw error;
  }
};

export const deleteExpiredOngoingCurations = async (maxAgeSeconds: number): Promise<TransformationCurationModel[]> => {
  console.info(`Listing expired ongoing curations older than ${maxAgeSeconds} seconds...`);

  const query = 'SELECT * FROM delete_expired_ongoing_curations($1);';
  try {
    return await db.tx(async (t) => {
      return await t.manyOrNone<TransformationCurationModel>(query, [maxAgeSeconds]);
    });
  } catch (error) {
    console.info(`Error listing expired ongoing curations older than ${maxAgeSeconds}ms.`);
    throw error;
  }
};
