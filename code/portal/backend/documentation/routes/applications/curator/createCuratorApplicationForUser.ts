import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { UnauthorizedRequestError, ForbiddenRequestError, BodyRequiredError, ModelValidationError, BadRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/applications/curator',
  method: 'post',
  summary: 'Create a new application to become a curator.',
  description: 'Create a new application to become a curator. The requesting user must be a contributor.',
  throws: [
    new UnauthorizedRequestError(),
    new ForbiddenRequestError(''),
    new BodyRequiredError(),
    new ModelValidationError(''),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.CREATED,
    schema: 'CuratorApplicationNoUserSchema'
  },
  bodySchema: 'CuratorApplicationCreateSchema',
  tokenRequired: true
};

export default data;
