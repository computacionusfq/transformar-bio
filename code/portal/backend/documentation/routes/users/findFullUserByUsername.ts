import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import { ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';
import { TRANSFORMATION_COUNT_IN_FULL_USER } from '@common/constants/user';

const data: RouteData = {
  path: '/users/{username}/full',
  method: 'get',
  summary: 'Get a particular full user by their username.',
  description: `Get a particular full user by their username specified in the path parameters.
  
  This object contains the latest ${TRANSFORMATION_COUNT_IN_FULL_USER} transformations authored by this user and
  the latest ${TRANSFORMATION_COUNT_IN_FULL_USER} published transformations curated by this user sorted by latest.`,
  throws: [
    new ResourceNotFoundError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'FullPublicUserSchema'
  },
  pathParams: [
    {
      name: 'username',
      description: 'The username of the user to get.',
      type: 'string'
    }
  ],
  queryParams: [
    {
      name: 'lang',
      description: 'The language of the transformations for the user to get. Supported values are: `en`, `es` and `pt`. Defaults to `en` if nothing provided.',
      type: 'string',
      isArray: false,
      required: false
    }
  ],
  tokenRequired: 'optional'
};

export default data;
