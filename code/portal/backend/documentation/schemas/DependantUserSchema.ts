import Joi from 'joi';
import { FullPublicUser } from '@models/UserModel';
import { AggregatedPartialPublishedTransformationSchema } from './TransformationSchema';
import { PublicUserSchema } from './UserSchema';

// This file exists for the sole reason of avoiding a circular dependency by importing AggregatedPartialPublishedTransformationSchema
// because that schema makes use of PublicUserSchema.

export const FullPublicUserSchema = Joi.object<FullPublicUser>({
  user: PublicUserSchema.required(),
  transformations: Joi.array().items(AggregatedPartialPublishedTransformationSchema).required(),
  curations: Joi.array().items(AggregatedPartialPublishedTransformationSchema).required()
});
