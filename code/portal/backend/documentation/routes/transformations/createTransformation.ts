import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import { UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations',
  method: 'post',
  summary: 'Create a new unpublished transformation.',
  description: `Create a new unpublished transformations for the requesting user.
    This transformation will not be public until it is manually published. Publishing transformations requires checking that all information is correctly filled.`,
  throws: [
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.CREATED,
    schema: 'UserTransformationObjectSchema'
  },
  tokenRequired: true
};

export default data;
