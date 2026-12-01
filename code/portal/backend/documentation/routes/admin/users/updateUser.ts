import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import {
  ResourceNotFoundError,
  ForbiddenRequestError,
  ModelValidationError,
  UnauthorizedRequestError,
  BodyRequiredError
} from '@common/aws/lambda/error';


const data: RouteData = {
  path: '/admin/users/{username}',
  method: 'patch',
  summary: 'Update the information of a particular user by their username.',
  description: 'Update the information of a particular user by their username. The calling user must be an administrator.',
  throws: [
    new ResourceNotFoundError(''),
    new ForbiddenRequestError(''),
    new ModelValidationError(''),
    new UnauthorizedRequestError(),
    new BodyRequiredError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'UserSchema'
  },
  pathParams: [
    {
      name: 'username',
      description: 'The username of the user to update.',
      type: 'string'
    }
  ],
  bodySchema: 'AdminUserUpdateSchema',
  tokenRequired: true
};

export default data;
