import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/unpublished/{id}/curations',
  method: 'get',
  summary: 'Get curations for a particular transformation by its ID for the requesting user.',
  description: `Get curations for a particular transformation by its ID for the requesting user.
  The curations are sorted by creation date where the first one is the latest curation created.
  
  Control the number of curations requested by changing the \`limit\` query parameter. `,
  throws: [
    new UnauthorizedRequestError(),
    new ResourceNotFoundError(''),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'TransformationCurationCommitSchema',
    isArray: true
  },
  pathParams: [
    {
      name: 'id',
      description: 'The ID of the unpublished transformation to get the curations for.',
      type: 'string'
    }
  ],
  queryParams: [
    {
      name: 'limit',
      description: 'The number of curations to get for this transformation.',
      type: 'number',
      isArray: false,
      required: true
    }
  ],
  tokenRequired: true
};

export default data;
