import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { UnauthorizedRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/resources/languages',
  method: 'get',
  summary: 'List all language resources.',
  description: 'Get a full list of all language resources available.',
  throws: [
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'LanguageSchema',
    isArray: true
  },
  tokenRequired: true
};

export default data;
