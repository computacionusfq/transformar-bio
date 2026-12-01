import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../types';
import {
  BodyRequiredError,
  ModelValidationError,
  ResourceNotFoundError,
  ForbiddenRequestError,
  UnauthorizedRequestError,
  NotAcceptableError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/curations/ongoing/{id}/commit',
  method: 'post',
  summary: 'Commit an ongoing curation.',
  description: `Commit an ongoing curation for an unpublished transformation in the \`IN_CURATION\` state. Requesting user must have an \`EXPERT\` role.
    Curations can only be committed when their related transformation is in the \`IN_CURATION\` state.
    At least one comment is required if \`published\` is set to false in the curation object.
    
In order to curate a transformation, you should:
    
1. [Create a curation for a transformation](#tag/Curations/operation/createCurationForUser).
2. [Update the curation with an appropriate request body](#tag/Ongoing-Curations/operation/updateOngoingCurationForUserById).
3. Commit the curation (with this request).`,
  throws: [
    new UnauthorizedRequestError(),
    new ForbiddenRequestError(''),
    new BodyRequiredError(),
    new ModelValidationError(''),
    new ResourceNotFoundError(''),
    new NotAcceptableError('')
  ],
  success: {
    code: HttpStatus.CREATED,
    schema: 'TransformationCurationCommitSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the ongoing curation to commit.`,
      type: 'string'
    }
  ],
  tokenRequired: true
};

export default data;
