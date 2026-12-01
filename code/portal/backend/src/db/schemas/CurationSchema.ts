import Joi from 'joi';
import { TransformationCurationModel } from '@models/TransformationModel';

export const TransformationCurationUpdateSchema = Joi.object<TransformationCurationModel>({
  comment_basic_information: Joi.string().default('').allow('').allow(null),
  comment_transformation_process: Joi.string().default('').allow('').allow(null),
  comment_scalability: Joi.string().default('').allow('').allow(null),
  comment_sustainability: Joi.string().default('').allow('').allow(null),
  comment_market: Joi.string().default('').allow('').allow(null),
  comment_regulations: Joi.string().default('').allow('').allow(null),
  publish: Joi.boolean().default(null).allow(null),
  committed: Joi.boolean().forbidden()
});

// Do not use this schema for user validation. This is for internal validation only.
export const TransformationCurationCommitSchema = Joi.object<TransformationCurationModel>({
  id: Joi.number().integer().positive().required(),
  id_transformation: Joi.number().integer().positive().required(),
  id_curator: Joi.string().email().required(),
  created_at: Joi.date().required(),
  comment_basic_information: Joi.string().allow('').allow(null),
  comment_transformation_process: Joi.string().allow('').allow(null),
  comment_scalability: Joi.string().allow('').allow(null),
  comment_sustainability: Joi.string().allow('').allow(null),
  comment_market: Joi.string().allow('').allow(null),
  comment_regulations: Joi.string().allow('').allow(null),
  publish: Joi.boolean().required(),
  committed: Joi.boolean().required()
});
