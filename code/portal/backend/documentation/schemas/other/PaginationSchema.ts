import Joi from 'joi';
import { Pagination, WithPagination } from '@common/utils/pagination';

const PaginationSchema = Joi.object<Pagination>({
  currentIndex: Joi.number().integer().positive().required(),
  total: Joi.number().integer().positive().required(),
  currentPage: Joi.number().integer().positive().required(),
  totalPages: Joi.number().integer().positive().required(),
  previousStart: Joi.number().integer().positive().required(),
  nextStart: Joi.number().integer().positive().required(),
  isFirstPage: Joi.boolean().required(),
  isLastPage: Joi.boolean().required()
});

export const createSchemaWithPagination = <T>(Schema: Joi.Schema<T>) => {
  return Joi.object<WithPagination<T>>({
    result: Joi.array().items(Schema).required(),
    pagination: PaginationSchema.required()
  });
};
