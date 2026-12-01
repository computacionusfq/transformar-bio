import db from '@common/aws/rds/rdsPostgresClient';
import { UserTransformationObjectModel, TransformationMetadataModel } from '@models/TransformationModel';
import { getRandomTransformationPicture } from '@common/constants/transformations';

export const createTransformationObjectForUser = async (email: string): Promise<UserTransformationObjectModel> => {
  console.info(`Creating a new transformation object for ${email}...`);

  try {
    return await db.tx(async (t) => {
      const metadataQuery = 'INSERT INTO "TransformationMetadata"($1:name) VALUES($1:csv) RETURNING *';
      const metadata: TransformationMetadataModel = {
        picture: getRandomTransformationPicture()
      };
      const insertedMetadata = await t.one(metadataQuery, [metadata]);

      const query = 'INSERT INTO "UserTransformationOBJ"($1:name) VALUES($1:csv) RETURNING *';
      const transformation: Omit<UserTransformationObjectModel, 'id_transformation'> = {
        id_user: email,
        id_metadata: insertedMetadata.id,
        created_at: new Date().toISOString(),
        transformation_obj: {},
        log_description: null,
        status: 'DRAFT'
      };

      return await t.one(query, [transformation]);
    });
  } catch (error) {
    console.error(`Error creating new transformation object for ${email}.`);
    throw error;
  }
};
