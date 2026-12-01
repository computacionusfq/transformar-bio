import Joi from 'joi';
import { PreSignUpUserAttributes, PreSignUpUserExtras } from './types';
import { VALID_USERNAME_REGEX, FORBIDDEN_USERNAMES } from '@common/constants/user';
import { SUPPORTED_LOCALES } from '../translate';

export const PreSignUpUserAttributesSchema = Joi.object<PreSignUpUserAttributes>({
  preferred_username: Joi.string().min(3).max(20).disallow(...FORBIDDEN_USERNAMES).pattern(VALID_USERNAME_REGEX).lowercase().trim().required(),
  email: Joi.string().email().max(256).trim().required(),
  given_name: Joi.string().min(1).max(45).trim().required(),
  family_name: Joi.string().min(1).max(45).trim().required(),
  locale: Joi.string().allow(...SUPPORTED_LOCALES).max(5).required(),
  picture: Joi.string().uri().max(256).trim().required()
});

export const PreSignUpUserExtrasSchema = Joi.object<PreSignUpUserExtras>({
  institution_name: Joi.string().max(256).required(),
  institution_position: Joi.string().max(256).required(),
  professional_affiliation: Joi.string().max(256).required(),
  location_country: Joi.string().max(256).required(),
  location_province: Joi.string().max(256).required(),
  location_city: Joi.string().max(256).required()
});
