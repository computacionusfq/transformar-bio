import db from '@common/aws/rds/rdsPostgresClient';
import {
  AggregatedCurationForUserTransformationOBJModel,
  TransformationCurationModel,
  TransformationStatus
} from '@models/TransformationModel';

export const createCurationForUser = async (curatorEmail: string, transformationId: string): Promise<TransformationCurationModel | null> => {
  console.info(`Creating a new curation for transformation ${transformationId} for curator ${curatorEmail}...`);

  try {
    return await db.tx(async (t) => {
      const currentTransformationStatus: TransformationStatus = 'AWAITING_CURATION';
      const transformationGetQuery = 'SELECT id_transformation FROM "UserTransformationOBJ" WHERE id_transformation = $1 AND status = $2';
      const transformation = await t.oneOrNone(transformationGetQuery, [transformationId, currentTransformationStatus]);

      if (!transformation) {
        return null;
      }

      const curationQuery = 'INSERT INTO "TransformationOBJCuration"($1:name) VALUES($1:csv) RETURNING *';
      const curation = await t.one<TransformationCurationModel>(curationQuery, [{
        id_transformation: transformationId,
        id_curator: curatorEmail,
        committed: false
      }]);

      const newTransformationStatus: TransformationStatus = 'IN_CURATION';
      const transformationUpdateQuery = 'UPDATE "UserTransformationOBJ" SET status = $2 WHERE id_transformation = $1';
      await t.none(transformationUpdateQuery, [transformationId, newTransformationStatus]);

      return curation;
    });
  } catch (error) {
    console.error(`Error creating a new curation for transformation ${transformationId} for curator ${curatorEmail}.`);
    throw error;
  }
};

export const findCurationForUserById = async (curatorEmail: string, curationId: string): Promise<AggregatedCurationForUserTransformationOBJModel | null> => {
  console.info(`Finding ongoing curation ${curationId} for curator ${curatorEmail}...`);

  const query = 'SELECT * FROM "AggregatedCurationForUserTransformationOBJ" WHERE id = $1 AND id_curator = $2';
  try {
    return (await db.oneOrNone(query, [curationId, curatorEmail]))?.result ?? null;
  } catch (error) {
    console.error(`Error finding ongoing curation ${curationId} for curator ${curatorEmail}.`);
    throw error;
  }
};
