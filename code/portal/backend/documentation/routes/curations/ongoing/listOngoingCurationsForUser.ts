import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { ForbiddenRequestError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/curations/ongoing',
  method: 'get',
  summary: 'List ongoing curations for the requesting user.',
  description: `List ongoing curations. Requesting user must have an \`EXPERT\` role.`,
  throws: [
    new ForbiddenRequestError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedAggregatedCurationForUserTransformationOBJSchema'
  },
  queryParams: [
    {
      name: 'page',
      description: 'The page of the ongoing curations to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
