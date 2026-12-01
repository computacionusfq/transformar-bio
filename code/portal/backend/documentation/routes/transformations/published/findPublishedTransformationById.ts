import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/transformations/published/{id}',
  method: 'get',
  summary: 'Get a particular published transformation.',
  description: `Get a particular published transformation. Pass the required \`lang\` query parameter to get
  the transformation in a specific language.`,
  throws: [
    new ResourceNotFoundError(''),
    new BadRequestError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'AggregatedPublishedTransformationSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: 'The ID of the published transformation to get.',
      type: 'string'
    }
  ],
  queryParams: [
    {
      name: 'lang',
      description: 'The language of the transformation to get. Supported values are: `en`, `es` and `pt`.',
      type: 'string',
      isArray: false,
      required: true
    }
  ],
  tokenRequired: 'optional'
};

export default data;
