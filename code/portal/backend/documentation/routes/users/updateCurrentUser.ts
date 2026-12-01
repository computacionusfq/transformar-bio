import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import {
  ResourceNotFoundError,
  ModelValidationError,
  BodyRequiredError,
  UnauthorizedRequestError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/users/me',
  method: 'patch',
  summary: 'Update the information of the current user.',
  description: 'Update the information of the current user that is accessing this resource through the bearer token.',
  throws: [
    new ResourceNotFoundError(''),
    new ModelValidationError(''),
    new BodyRequiredError(),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'UserSchema'
  },
  bodySchema: 'SelfUserUpdateSchema',
  tokenRequired: true
};

export default data;
