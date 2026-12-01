import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/unpublished/{id}',
  method: 'get',
  summary: 'Get a particular unpublished transformation by its ID.',
  description: 'Get a particular unpublished transformation by its ID for the requesting user.',
  throws: [
    new UnauthorizedRequestError(),
    new ResourceNotFoundError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'AggregatedUserTransformationObjectSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the unpublished transformation to get.`,
      type: 'string'
    }
  ],
  tokenRequired: true
};

export default data;
