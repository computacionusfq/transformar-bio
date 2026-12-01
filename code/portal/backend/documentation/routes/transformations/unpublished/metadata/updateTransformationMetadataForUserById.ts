import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../../types';
import {
  UnauthorizedRequestError,
  BodyRequiredError,
  ResourceNotFoundError,
  ModelValidationError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/unpublished/{id}/metadata',
  method: 'patch',
  summary: 'Update the metadata of a particular unpublished transformation by its ID.',
  description: `Update the metadata of a particular unpublished transformation by its ID for the requesting user.
    The resulting object will be shallow merged, meaning that newer top level objects will be included in the final object without taking into account nested properties.`,
  throws: [
    new UnauthorizedRequestError(),
    new ResourceNotFoundError(''),
    new BodyRequiredError(),
    new ModelValidationError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'TransformationMetadataUpdateSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the unpublished transformation to update.`,
      type: 'string'
    }
  ],
  bodySchema: 'TransformationMetadataSchema',
  tokenRequired: true
};

export default data;
