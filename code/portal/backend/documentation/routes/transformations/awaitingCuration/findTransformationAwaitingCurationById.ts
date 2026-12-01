import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { UnauthorizedRequestError, ResourceNotFoundError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/awaiting-curation/{id}',
  method: 'get',
  summary: 'Get a particular transformation that needs to be curated.',
  description: `Get a particular transformation that needs to be curated. The requesting user must be a curator.
    Curator users have the \`EXPERT\` role.`,
  throws: [
    new UnauthorizedRequestError(),
    new ResourceNotFoundError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'AggregatedUserTransformationObjectSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the unpublished transformation in need of curation to find.`,
      type: 'string'
    }
  ],
  tokenRequired: true
};

export default data;
