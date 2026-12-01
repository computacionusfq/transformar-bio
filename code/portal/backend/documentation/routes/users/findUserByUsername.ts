import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import { ResourceNotFoundError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/users/{username}',
  method: 'get',
  summary: 'Get a particular user by their username.',
  description: 'Get a particular user by their username specified in the path parameters.',
  throws: [
    new ResourceNotFoundError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PublicUserSchema'
  },
  pathParams: [
    {
      name: 'username',
      description: 'The username of the user to get.',
      type: 'string'
    }
  ],
  tokenRequired: false
};

export default data;
