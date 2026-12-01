import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/users/{username}/transformations/published',
  method: 'get',
  summary: 'List all published transformations authored by a particular user.',
  description: 'List all published transformations authored by a particular user by their username ordered by latest.',
  throws: [
    new BadRequestError(''),
    new ResourceNotFoundError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedAggregatedPartialPublishedTransformationSchema'
  },
  pathParams: [
    {
      name: 'username',
      description: 'The username of the author of the published transformations to get.',
      type: 'string'
    }
  ],
  queryParams: [
    {
      name: 'lang',
      description: 'The language of the transformations to get. Supported values are: `en`, `es` and `pt`. Defaults to `en` if nothing provided.',
      type: 'string',
      isArray: false,
      required: false
    },
    {
      name: 'page',
      description: 'The page of transformations to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: 'optional'
};

export default data;
