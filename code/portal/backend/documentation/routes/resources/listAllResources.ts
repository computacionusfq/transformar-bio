import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import { BadRequestError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/resources',
  method: 'get',
  summary: 'List all resources.',
  description: 'Get a full list of all resources available.',
  throws: [
    new UnauthorizedRequestError(),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'AllResourcesSchema'
  },
  queryParams: [
    {
      name: 'lang',
      description: `The language short name of the resources to get.`,
      type: 'string',
      required: true,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
