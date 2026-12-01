import db, { pgp } from '@common/aws/rds/rdsPostgresClient';
import { PartialUserModel, PublicUserModel, UserModel, FullPublicUser } from '@models/UserModel';
import { RequestingUserId } from '@models/TransformationModel';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';
import { SelfUserUpdateSchema } from '@schemas/UserSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';
import { TRANSFORMATION_COUNT_IN_FULL_USER } from '@common/constants/user';

const userColumnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(SelfUserUpdateSchema).map((key) => {
  return optional(key);
}));

export const listPartialUsers = async (paginationRequest: PaginationRequest): Promise<WithPagination<PartialUserModel[]>> => {
  console.info('Listing partial users...');

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "User"';
      const count = await t.one(countQuery);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const query = 'SELECT * FROM "PartialUser" ORDER BY username ASC OFFSET $1 LIMIT $2';
      return {
        result: await t.manyOrNone(query, [pagination.currentIndex, paginationRequest.limit]),
        pagination
      };
    });
  } catch (error) {
    console.error('Error listing partial users.');
    throw error;
  }
};

export const findPublicUserByUsername = async (username: string): Promise<PublicUserModel | null> => {
  console.info(`Finding public user ${username}...`);

  const query = 'SELECT * FROM "PublicUser" WHERE username = $1';
  try {
    return await db.oneOrNone(query, [username]);
  } catch (error) {
    console.error(`Error finding public user ${username}.`);
    throw error;
  }
};

export const findFullPublicUserByUsername = async (lang: string, username: string, requestingUserId: RequestingUserId): Promise<FullPublicUser | null> => {
  console.info(`Finding full public user ${username} with context for ${requestingUserId}...`);

  try {
    return await db.task(async (t) => {
      const userQuery = 'SELECT * FROM "PublicUser" WHERE username = $1';
      const user = await t.oneOrNone(userQuery, [username]);

      if (!user) {
        return null;
      }

      const transformationsQuery = `
SELECT
    jsonb_concat(result::jsonb, jsonb_build_object(
        'likes', get_transformation_likes(id_transformation),
        'user_liked', get_transformation_user_liked(id_transformation, $3)
    )) AS result
FROM "AggregatedPartialPublishedTransformation"
    WHERE id_transformation IN (
        SELECT UT.id_transformation FROM "UserTransformation" AS UT
            LEFT JOIN "Transformation" AS T ON UT.id_transformation = T.id_transformation
            WHERE id_user = $1
            ORDER BY T.created_at DESC
            LIMIT $4
    ) AND id_language IN (SELECT id_language FROM "Language" WHERE short_name = $2)
      `;
      const transformations = await t.manyOrNone(transformationsQuery, [user.email, lang, requestingUserId, TRANSFORMATION_COUNT_IN_FULL_USER]) ?? [];

      const curationsQuery = `
SELECT
    jsonb_concat(result::jsonb, jsonb_build_object(
        'likes', get_transformation_likes(id_transformation),
        'user_liked', get_transformation_user_liked(id_transformation, $3)
    )) AS result
FROM "AggregatedPartialPublishedTransformation"
    WHERE id_transformation IN (
        SELECT DISTINCT id_transformation FROM (
            SELECT id_transformation FROM "TransformationOBJCuration"
                WHERE id_curator = $1
                ORDER BY created_at DESC
                LIMIT $4
        ) AS id_transformation
    ) AND id_language IN (SELECT id_language FROM "Language" WHERE short_name = $2)
      `;
      const curations = await t.manyOrNone(curationsQuery, [user.email, lang, requestingUserId, TRANSFORMATION_COUNT_IN_FULL_USER]) ?? [];

      return {
        user,
        transformations: transformations.map(({ result }) => result),
        curations: curations.map(({ result }) => result)
      };
    });
  } catch (error) {
    console.error(`Error full finding public user ${username} with context for ${requestingUserId}.`);
    throw error;
  }
};

export const findUserBySub = async (sub: string): Promise<UserModel | null> => {
  console.info(`Finding user ${sub}...`);

  const query = 'SELECT * FROM "User" WHERE sub = $1';
  try {
    return await db.oneOrNone(query, [sub]);
  } catch (error) {
    console.error(`Error finding user ${sub}.`);
    throw error;
  }
};

export const findPartialUserBySub = async (sub: string): Promise<PartialUserModel | null> => {
  console.info(`Finding partial user ${sub}...`);

  const query = 'SELECT * FROM "PartialUser" WHERE sub = $1';
  try {
    return await db.oneOrNone(query, [sub]);
  } catch (error) {
    console.error(`Error finding partial user ${sub}.`);
    throw error;
  }
};

export const createUser = async (user: Partial<UserModel>): Promise<void> => {
  console.info(`Creating user ${user.username}...`);

  const query = 'INSERT INTO "User"($1:name) VALUES($1:csv)';
  try {
    await db.none(query, [user]);
  } catch (error) {
    console.error(`Error creating user ${user.username}.`);
    throw error;
  }
};

export const updateUserBySub = async (sub: string, user: Partial<UserModel>): Promise<UserModel> => {
  console.info(`Updating user ${sub}...`);

  const query = `${pgp.helpers.update(user, userColumnSet, 'User')} WHERE sub = $1 RETURNING *`;
  try {
    return await db.one(query, [sub]);
  } catch (error) {
    console.error(`Error updating user ${sub}.`);
    throw error;
  }
};

export const updateUserByEmail = async (email: string, user: Partial<UserModel>): Promise<UserModel> => {
  console.info(`Updating user ${email}...`);

  const query = `${pgp.helpers.update(user, userColumnSet, 'User')} WHERE email = $1 RETURNING *`;
  try {
    return await db.one(query, [email]);
  } catch (error) {
    console.error(`Error updating user ${email}.`);
    throw error;
  }
};

