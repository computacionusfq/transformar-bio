import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import { BadRequestError, ResourceNotFoundError, UnauthorizedRequestError } from '@common/aws/lambda/error';
import { VALID_CROWD_SOURCING_LIKE_TYPES } from '@common/constants/transformations';

const data: RouteData = {
  path: '/transformations/published/{id}/like',
  method: 'post',
  summary: 'Like a particular published transformation.',
  description: `Like a particular published transformation. Pass the required \`type\` query parameter to create
  a like of a particular type.`,
  throws: [
    new ResourceNotFoundError(''),
    new BadRequestError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.CREATED,
    schema: 'UserTransformationCrowdSourcingLikeSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: 'The ID of the published transformation to like.',
      type: 'string'
    }
  ],
  queryParams: [
    {
      name: 'type',
      description: `The type of like to create. Supported values are: ${VALID_CROWD_SOURCING_LIKE_TYPES.map((like) => `\`${like}\``).join(', ')}.`,
      type: 'string',
      isArray: false,
      required: true
    }
  ],
  tokenRequired: true
};

export default data;
