import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import {
  BadRequestError,
  ModelValidationError,
  ResourceNotFoundError,
  UnauthorizedRequestError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/unpublished/{id}/request-curation',
  method: 'post',
  summary: 'Request curation for a particular unpublished transformation by its ID.',
  description: `Request curation for a particular unpublished transformation by its ID for the requesting user.
    The transformation must be in \`DRAFT\` or \`CHANGES_REQUESTED\` status.
    The transformation must also comply with the required attributes before requesting curation.`,
  throws: [
    new UnauthorizedRequestError(),
    new ResourceNotFoundError(''),
    new BadRequestError(''),
    new ModelValidationError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'UserTransformationObjectSchema'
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
