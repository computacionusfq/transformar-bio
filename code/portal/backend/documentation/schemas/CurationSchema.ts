import Joi from 'joi';
import { TransformationCurationModel, AggregatedCurationForUserTransformationOBJModel } from '@models/TransformationModel';
import { AggregatedUserTransformationObjectSchema } from './TransformationSchema';
import { createSchemaWithPagination } from './other/PaginationSchema';

export {
  TransformationCurationUpdateSchema,
  TransformationCurationCommitSchema
} from '@db/schemas/CurationSchema';

export const TransformationCurationCreateSchema = Joi.object<TransformationCurationModel>({
  id: Joi.number().integer().required(),
  id_transformation: Joi.number().integer().required(),
  id_curator: Joi.string().email().required(),
  created_at: Joi.string().isoDate().required(),
  comment_basic_information: Joi.string().default(''),
  comment_transformation_process: Joi.string().default(''),
  comment_scalability: Joi.string().default(''),
  comment_sustainability: Joi.string().default(''),
  comment_market: Joi.string().default(''),
  comment_regulations: Joi.string().default(''),
  publish: Joi.boolean().default(null),
  committed: Joi.boolean().default(false).required()
});

export const AggregatedCurationForUserTransformationOBJSchema = Joi.object<AggregatedCurationForUserTransformationOBJModel>({
  curation: TransformationCurationCreateSchema,
  transformation: AggregatedUserTransformationObjectSchema
});

export const PaginatedAggregatedCurationForUserTransformationOBJSchema = createSchemaWithPagination(AggregatedCurationForUserTransformationOBJSchema);
