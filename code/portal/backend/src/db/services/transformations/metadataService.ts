import { ITask } from 'pg-promise';
import db, { pgp } from '@common/aws/rds/rdsPostgresClient';
import { TransformationMetadataModel, UserTransformationObjectModel } from '@models/TransformationModel';
import { TransformationMetadataUpdateSchema } from '@schemas/TransformationSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const metadataColumnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(TransformationMetadataUpdateSchema).map((key) => {
  return optional(key);
}));

const getRawUserTransformationObjectWithTask = (t: ITask<unknown>, email: string, id: string): Promise<UserTransformationObjectModel | null> => {
  const query = 'SELECT * FROM "UserTransformationOBJ" WHERE id_user = $1 AND id_transformation = $2';
  return t.oneOrNone<UserTransformationObjectModel>(query, [email, id]);
};

export const updateTransformationMetadataForUserById = async (userId: string, transformationId: string, metadata: Partial<TransformationMetadataModel>): Promise<TransformationMetadataModel | null> => {
  console.info(`Updating transformation metadata for ${transformationId} by ${userId}...`);

  try {
    return await db.tx(async (t) => {
      const transformation = await getRawUserTransformationObjectWithTask(t, userId, transformationId);
      if (!transformation) {
        return null;
      }

      const updateQuery = `${pgp.helpers.update(metadata, metadataColumnSet, 'TransformationMetadata')} WHERE id = $1 RETURNING picture`;
      return t.one<TransformationMetadataModel>(updateQuery, [transformation.id_metadata]);
    });
  } catch (error) {
    console.error(`Error updating transformation metadata for ${transformationId} by ${userId}.`);
    throw error;
  }
};
