import db from '@common/aws/rds/rdsPostgresClient';
import { TransformationCurationModel } from '@models/TransformationModel';

export const findCurationForTransformationById = async (email: string, transformationId: string, options: { limit?: number }): Promise<TransformationCurationModel[] | null> => {
  console.info(`Finding latest curation for transformation ${transformationId} by ${email}.`);

  const query = `
SELECT "TransformationOBJCuration".* FROM "TransformationOBJCuration" JOIN "UserTransformationOBJ"
  ON "TransformationOBJCuration".id_transformation = "UserTransformationOBJ".id_transformation
  WHERE "UserTransformationOBJ".id_user = $1
    AND "TransformationOBJCuration".id_transformation = $2
  ORDER BY "TransformationOBJCuration".created_at DESC
  LIMIT $3
`;
  try {
    return await db.manyOrNone(query, [email, transformationId, options.limit]);
  } catch (error) {
    console.error(`Error finding latest curation for transformation ${transformationId} by ${email}.`);
    throw error;
  }
};
