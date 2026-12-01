import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { UnauthorizedRequestError, ResourceNotFoundError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/applications/curator/active',
  method: 'get',
  summary: 'Get the active curator request for the requesting user.',
  description: 'Get the active curator request for the requesting user. Only one curator application can be active at a time.',
  throws: [
    new UnauthorizedRequestError(),
    new ResourceNotFoundError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'CuratorApplicationNoUserSchema'
  },
  tokenRequired: true
};

export default data;
