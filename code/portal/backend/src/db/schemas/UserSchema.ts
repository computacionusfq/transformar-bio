import Joi from 'joi';
import { UserModel } from '@models/UserModel';
import { USER_ROLES, VALID_USERNAME_REGEX, FORBIDDEN_USERNAMES, PHONE_E164_REGEX } from '@common/constants/user';
import { SUPPORTED_LOCALES } from '@common/aws/translate';

export const UserCreateSchema = Joi.object<UserModel>({
  email: Joi.string().email().max(256).trim().required(),
  sub: Joi.string().max(256).required(),
  username: Joi.string().min(3).max(20).disallow(...FORBIDDEN_USERNAMES).pattern(VALID_USERNAME_REGEX).lowercase().trim().required(),
  given_name: Joi.string().min(1).max(45).trim().required(),
  family_name: Joi.string().min(1).max(45).trim().required(),
  locale: Joi.string().allow(...SUPPORTED_LOCALES).max(5).required(),
  role: Joi.string().allow(...USER_ROLES).max(45).required(),
  picture: Joi.string().uri().max(256).trim().required(),
  created_at: Joi.string().isoDate().required(),
  email_verified: Joi.boolean().required(),
  email_notifications_enabled: Joi.boolean().required(),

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

export const SelfUserUpdateSchema = Joi.object<UserModel>({
  email: Joi.forbidden(),
  sub: Joi.forbidden(),
  username: Joi.string().min(3).max(20).disallow(...FORBIDDEN_USERNAMES).pattern(VALID_USERNAME_REGEX).lowercase().trim(),
  given_name: Joi.string().min(1).max(45).trim(),
  family_name: Joi.string().min(1).max(45).trim(),
  locale: Joi.string().allow(...SUPPORTED_LOCALES).max(5),
  role: Joi.forbidden(),
  picture: Joi.string().uri().max(256).trim(),
  created_at: Joi.forbidden(),
  email_verified: Joi.forbidden(),
  email_notifications_enabled: Joi.boolean(),

  institution_name: Joi.string().max(256),
  institution_position: Joi.string().max(256),
  professional_affiliation: Joi.string().max(256),
  location_country: Joi.string().max(256),
  location_province: Joi.string().max(256),
  location_city: Joi.string().max(256),

  phone: Joi.string().pattern(PHONE_E164_REGEX).allow(null).allow(''),
  socials_website: Joi.string().uri().max(256).allow(null).allow(''),
  socials_facebook: Joi.string().max(256).allow(null).allow(''),
  socials_instagram: Joi.string().max(256).allow(null).allow(''),
  socials_twitter: Joi.string().max(256).allow(null).allow(''),
  socials_linkedin: Joi.string().max(256).allow(null).allow(''),
  bio: Joi.string().max(1000).allow(null).allow('')
});

export const AdminUserUpdateSchema = SelfUserUpdateSchema.keys({
  role: Joi.string().allow(...USER_ROLES).max(45)
});
