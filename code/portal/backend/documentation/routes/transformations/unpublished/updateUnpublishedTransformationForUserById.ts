import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import {
  ResourceNotFoundError,
  UnauthorizedRequestError,
  BodyRequiredError,
  ModelValidationError,
  BadRequestError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/unpublished/{id}',
  method: 'patch',
  summary: 'Update a particular unpublished transformation by its ID.',
  description: `Update a particular unpublished transformation by its ID for the requesting user.
    The resulting object will be shallow merged, meaning that newer top level objects will be included in the final object without taking into account nested properties.
    The transformation must be in \`DRAFT\` or \`CHANGES_REQUESTED\` status to be updated.`,
  throws: [
    new UnauthorizedRequestError(),
    new ResourceNotFoundError(''),
    new BodyRequiredError(),
    new ModelValidationError(''),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'UserTransformationObjectSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the unpublished transformation to update.`,
      type: 'string'
    }
  ],
  bodySchema: 'TransformationObjectSchema',
  tokenRequired: true
};

export default data;
