import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import { BadRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/users',
  method: 'get',
  summary: 'List all users.',
  description: 'Get a list of all the users registered in the platform ordered by username.',
  throws: [
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedPartialUserSchema'
  },
  queryParams: [
    {
      name: 'page',
      description: 'The page of users to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: false
};

export default data;
