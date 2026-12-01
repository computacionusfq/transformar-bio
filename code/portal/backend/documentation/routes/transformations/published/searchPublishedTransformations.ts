import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/published/search',
  method: 'get',
  summary: 'Search published transformations.',
  description: `Search published transformations that satisfy a query ordered by bookmarks.`,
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
    },
    {
      name: 'query',
      description: 'A text query to use for searching. If nothing is provided then then endpoint will return all transformations ordered by latest.',
      type: 'string',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: 'optional'
};

export default data;
