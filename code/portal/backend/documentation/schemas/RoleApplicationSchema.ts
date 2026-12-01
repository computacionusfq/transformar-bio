import Joi from 'joi';
import { CuratorApplicationModel, AggregatedCuratorApplicationModel } from '@models/RoleApplicationModel';
import { PartialUserSchema } from './UserSchema';
import { createSchemaWithPagination } from './other/PaginationSchema';

export { CuratorApplicationCreateSchema } from '@db/schemas/RoleApplicationSchema';

export const CuratorApplicationNoUserSchema = Joi.object<CuratorApplicationModel>({
  id: Joi.number().integer().required(),
  id_applicant: Joi.string().email().required(),
  created_at: Joi.string().isoDate().required(),
  description: Joi.string().min(100).max(512).required(),
  accepted: Joi.boolean().allow(null)
});

export const PaginatedCuratorApplicationNoUserSchema = createSchemaWithPagination(CuratorApplicationNoUserSchema);

export const AggregatedCuratorApplicationSchema = Joi.object<AggregatedCuratorApplicationModel>({
  id: Joi.number().integer().required(),
  id_applicant: Joi.string().email().required(),
  created_at: Joi.string().isoDate().required(),
  description: Joi.string().min(100).max(512).required(),
  accepted: Joi.boolean().allow(null),
  applicant: PartialUserSchema.required()
});

export const PaginatedAggregatedCuratorApplicationSchema = createSchemaWithPagination(AggregatedCuratorApplicationSchema);
