import Joi from 'joi';
import { PartialUserModel, PublicUserModel } from '@models/UserModel';
import { FORBIDDEN_USERNAMES, PHONE_E164_REGEX, USER_ROLES, VALID_USERNAME_REGEX } from '@common/constants/user';
import { UserCreateSchema } from '@db/schemas/UserSchema';
import { createSchemaWithPagination } from './other/PaginationSchema';

export {
  SelfUserUpdateSchema,
  AdminUserUpdateSchema
} from '@db/schemas/UserSchema';

export const UserSchema = UserCreateSchema;

export const PartialUserSchema = Joi.object<PartialUserModel>({
  email: Joi.string().email().max(256).trim().required(),
  sub: Joi.string().max(256).required(),
  username: Joi.string().min(3).max(20).disallow(...FORBIDDEN_USERNAMES).pattern(VALID_USERNAME_REGEX).lowercase().trim().required(),
  given_name: Joi.string().min(1).max(45).trim().required(),
  family_name: Joi.string().min(1).max(45).trim().required(),
  role: Joi.string().allow(...USER_ROLES).max(45).required(),
  picture: Joi.string().uri().max(256).trim().required(),
  socials_linkedin: Joi.string().max(256).allow(null).allow('').default(null),
  bio: Joi.string().max(1000).allow(null).allow('').default(null)
});

export const PaginatedPartialUserSchema = createSchemaWithPagination(PartialUserSchema);

export const PublicUserSchema = Joi.object<PublicUserModel>({
  email: Joi.string().email().max(256).trim().required(),
  username: Joi.string().min(3).max(20).disallow(...FORBIDDEN_USERNAMES).pattern(VALID_USERNAME_REGEX).lowercase().trim().required(),
  given_name: Joi.string().min(1).max(45).trim().required(),
  family_name: Joi.string().min(1).max(45).trim().required(),
  role: Joi.string().allow(...USER_ROLES).max(45).required(),
  picture: Joi.string().uri().max(256).trim().required(),
  created_at: Joi.string().isoDate().required(),

  institution_name: Joi.string().max(256).required(),
  institution_position: Joi.string().max(256).required(),
  professional_affiliation: Joi.string().max(256).required(),
  location_country: Joi.string().max(256).required(),
  location_province: Joi.string().max(256).required(),
  location_city: Joi.string().max(256).required(),

  phone: Joi.string().pattern(PHONE_E164_REGEX).allow(null).allow('').default(null),
  socials_website: Joi.string().uri().max(256).allow(null).allow('').default(null),
  socials_facebook: Joi.string().max(256).allow(null).allow('').default(null),
  socials_instagram: Joi.string().max(256).allow(null).allow('').default(null),
  socials_twitter: Joi.string().max(256).allow(null).allow('').default(null),
  socials_linkedin: Joi.string().max(256).allow(null).allow('').default(null),
  bio: Joi.string().max(1000).allow(null).allow('').default(null)
});
