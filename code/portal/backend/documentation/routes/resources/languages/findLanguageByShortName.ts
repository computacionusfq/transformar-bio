import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/resources/languages/{shortName}',
  method: 'get',
  summary: 'Get a particular language by its short name.',
  description: 'Get a particular language by its short name specified in the path parameters.',
  throws: [
    new ResourceNotFoundError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'LanguageSchema'
  },
  pathParams: [
    {
      name: 'shortName',
      description: 'The short name of the language to get.',
      type: 'string'
    }
  ],
  tokenRequired: true
};

export default data;
