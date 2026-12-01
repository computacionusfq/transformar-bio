import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import {
  ModelValidationError,
  ResourceNotFoundError,
  ForbiddenRequestError,
  UnauthorizedRequestError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/curations/ongoing/:id',
  method: 'put',
  summary: 'Update an ongoing curation for an unpublished transformation.',
  description: `Update an ongoing curation for an unpublished transformation in the \`IN_CURATION\` state. Requesting user must have an \`EXPERT\` role.
    Curations can only be updated when their related Transformation is in the \`IN_CURATION\` state.
    Updating a curation will **REPLACE** the entire curation object instead of merging it. This means that you should always send a complete version of the curation.`,
  throws: [
    new ModelValidationError(''),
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
      description: `The ID of the curation to update.`,
      type: 'string'
    }
  ],
  bodySchema: 'TransformationCurationUpdateSchema',
  tokenRequired: true
};

export default data;
