import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../../types';
import {
  UnauthorizedRequestError,
  ForbiddenRequestError,
  ResourceNotFoundError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/admin/applications/curator/{id}',
  method: 'get',
  summary: 'Get a particular curator application by its ID.',
  description: 'Get a particular curator application by its ID. The requesting user must be an administrator.',
  throws: [
    new UnauthorizedRequestError(),
    new ForbiddenRequestError(''),
    new ResourceNotFoundError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'AggregatedCuratorApplicationSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the curator application to get.`,
      type: 'string'
    }
  ],
  tokenRequired: true
};

export default data;
