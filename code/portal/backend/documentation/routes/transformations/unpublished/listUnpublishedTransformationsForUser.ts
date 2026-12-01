import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/unpublished',
  method: 'get',
  summary: 'Get all unpublished transformations.',
  description: 'Get all unpublished transformations for the requesting user ordered by latest.',
  throws: [
    new UnauthorizedRequestError(),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedAggregatedUserTransformationObjectSchema'
  },
  queryParams: [
    {
      name: 'page',
      description: 'The page of unpublished transformations to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
