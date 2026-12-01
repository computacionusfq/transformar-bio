import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import {
  ResourceNotFoundError,
  ForbiddenRequestError,
  UnauthorizedRequestError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/curations/ongoing/:id',
  method: 'delete',
  summary: 'Delete an ongoing curation for an unpublished transformation.',
  description: `Delete an ongoing curation for an unpublished transformation in the \`IN_CURATION\` state. Requesting user must have an \`EXPERT\` role.
    Curations can only be deleted when their related Transformation is in the \`IN_CURATION\` state.`,
  throws: [
    new ResourceNotFoundError(''),
    new ForbiddenRequestError(''),
    new UnauthorizedRequestError()
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'TransformationCurationCreateSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the curation to delete.`,
      type: 'string'
    }
  ],
  tokenRequired: true
};

export default data;
