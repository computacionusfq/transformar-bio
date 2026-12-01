import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import {
  BadRequestError,
  ResourceNotFoundError,
  ForbiddenRequestError,
  UnauthorizedRequestError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/curations',
  method: 'post',
  summary: 'Create a curation for an unpublished transformation.',
  description: `Create a curation for an unpublished transformation in the \`AWAITING_CURATION\` state. Requesting user must have an \`EXPERT\` role.
    Transformations can only be curated when they are in the \`AWAITING_CURATION\` state. The ID of the transformation to curate should be specified
    as a \`transformation\` query parameter.`,
  throws: [
    new BadRequestError(''),
    new ResourceNotFoundError(''),
    new ForbiddenRequestError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.CREATED,
    schema: 'TransformationCurationCreateSchema'
  },
  queryParams: [
    {
      name: 'transformation',
      description: `The ID of the unpublished transformation to curate.`,
      type: 'string',
      required: true,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
