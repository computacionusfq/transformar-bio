import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/applications/curator',
  method: 'get',
  summary: 'Get all curator applications for the requesting user.',
  description: `Get all curator applications for the requesting user ordered by latest. Only one curator application can be active at a time.
    This responds with the history of past applications in case they have been denied previously.`,
  throws: [
    new UnauthorizedRequestError(),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedCuratorApplicationNoUserSchema'
  },
  queryParams: [
    {
      name: 'page',
      description: 'The page of curator applications to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
