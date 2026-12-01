import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { UnauthorizedRequestError, ForbiddenRequestError, BadRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/awaiting-curation',
  method: 'get',
  summary: 'Get all unpublished transformations that need to be curated.',
  description: `Get all unpublished transformations that need to be curated ordered by latest. The requesting user must be a curator.
    Curator users have the \`EXPERT\` role.`,
  throws: [
    new UnauthorizedRequestError(),
    new ForbiddenRequestError(''),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedAggregatedUserTransformationObjectSchema'
  },
  queryParams: [
    {
      name: 'page',
      description: 'The page of unpublished transformations in need of curation to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
