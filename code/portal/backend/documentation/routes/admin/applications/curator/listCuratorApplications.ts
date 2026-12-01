import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../../types';
import { UnauthorizedRequestError, ForbiddenRequestError, BadRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/admin/applications/curator',
  method: 'get',
  summary: 'Get all curator applications.',
  description: 'Get all curator applications ordered by latest. The requesting user must be an administrator. Pass the `active=true` query parameter to return only unprocessed applications.',
  throws: [
    new UnauthorizedRequestError(),
    new ForbiddenRequestError(''),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedAggregatedCuratorApplicationSchema'
  },
  queryParams: [
    {
      name: 'page',
      description: 'The page of curator applications to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    },
    {
      name: 'active',
      description: 'Use `true` to return only unprocessed applications. Any other value, or omission of this parameter returns all applications.',
      type: 'boolean',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
