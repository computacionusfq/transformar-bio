import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import { ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/users/me',
  method: 'get',
  summary: 'Get the current user.',
  description: 'Get the user that is currently accessing this resource through the bearer token.',
  throws: [
    new ResourceNotFoundError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'UserSchema'
  },
  tokenRequired: true
};

export default data;
