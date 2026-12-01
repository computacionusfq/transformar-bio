import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/published',
  method: 'get',
  summary: 'List published transformations.',
  description: 'Lists all published transformations ordered by number of bookmarks.',
  throws: [
    new BadRequestError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedAggregatedPartialPublishedTransformationSchema'
  },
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
