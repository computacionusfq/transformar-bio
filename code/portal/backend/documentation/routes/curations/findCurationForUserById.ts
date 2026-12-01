import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import {
  ResourceNotFoundError,
  ForbiddenRequestError,
  UnauthorizedRequestError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/curations/:id',
  method: 'get',
  summary: 'Get a specific curation by ID.',
  description: `Get a specific curation by ID for the requesting user. The requesting user must be an \`EXPERT\`.`,
  throws: [
    new ResourceNotFoundError(''),
    new ForbiddenRequestError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'AggregatedCurationForUserTransformationOBJSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the curation to get.`,
      type: 'string'
    }
  ],
  tokenRequired: true
};

export default data;
