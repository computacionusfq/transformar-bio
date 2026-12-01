import Joi from 'joi';
import { CuratorApplicationRequestModel } from '@models/RoleApplicationModel';

export const CuratorApplicationCreateSchema = Joi.object<CuratorApplicationRequestModel>({
  description: Joi.string().min(100).max(512).required()
});
