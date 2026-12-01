import db from '@common/aws/rds/rdsPostgresClient';
import { CrowdSourcingLikeType, UserTransformationCrowdSourcingLikeModel } from '@models/TransformationModel';
import { isErrorAlreadyExists, isErrorForeignKey } from '@db/errorHandling';
import { BadRequestError, ResourceNotFoundError } from '@common/aws/lambda/error';

export const createLikeByTypeForTransformationForUser = async (type: CrowdSourcingLikeType, transformationId: string, userEmail: string): Promise<UserTransformationCrowdSourcingLikeModel> => {
  console.info(`Creating like ${type} for transformation ${transformationId} by user ${userEmail}...`);

  try {
    return await db.tx(async (t) => {
      const likeQuery = 'SELECT type FROM "CrowdSourcingLike" WHERE name = $1';
      const { type: likeType } = await t.one(likeQuery, [type]);

      const insertQuery = 'INSERT INTO "UserTransformationCrowdSourcingLike"($1:name) VALUES($1:csv) RETURNING *';

      return await t.one(insertQuery, [{
        type: likeType,
        id_user: userEmail,
        id_transformation: transformationId,
        created_at: new Date()
      }]);
    });
  } catch (error) {
    if (isErrorAlreadyExists(error)) {
      throw new BadRequestError('You have already liked this transformation.');
    }
    if (isErrorForeignKey(error)) {
      throw new ResourceNotFoundError(`Transformation ${transformationId} does not exist.`);
    }

    console.error(`Error creating like ${type} for transformation ${transformationId} by user ${userEmail}.`);
    throw error;
  }
};

export const deleteLikeByTypeForTransformationForUser = async (type: CrowdSourcingLikeType, transformationId: string, userEmail: string): Promise<UserTransformationCrowdSourcingLikeModel | null> => {
  console.info(`Deleting like ${type} for transformation ${transformationId} by user ${userEmail}...`);

  try {
    return await db.tx(async (t) => {
      const likeQuery = 'SELECT type FROM "CrowdSourcingLike" WHERE name = $1';
      const { type: likeType } = await t.one(likeQuery, [type]);

      const deleteQuery = 'DELETE FROM "UserTransformationCrowdSourcingLike" WHERE type = $1 AND id_transformation = $2 AND id_user = $3 RETURNING *';
      return await t.oneOrNone(deleteQuery, [likeType, transformationId, userEmail]);
    });
  } catch (error) {
    console.error(`Error deleting like ${type} for transformation ${transformationId} by user ${userEmail}.`);
    throw error;
  }
};
