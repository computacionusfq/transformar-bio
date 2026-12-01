import HttpStatus from 'http-status-codes';
import { RouteData } from '../../../../types';
import {
  UnauthorizedRequestError,
  ForbiddenRequestError,
  BadRequestError,
  ResourceNotFoundError
} from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/admin/applications/curator/{id}/process',
  method: 'post',
  summary: 'Process a particular curator application by its ID.',
  description: `Process a particular curator application by its ID. The requesting user must be an administrator.
    Pass \`accept\` query parameter with \`true\` or \`false\` to accept or deny the application.
    Accepting the application will update the role of the applicant to \`EXPERT\`.`,
  throws: [
    new UnauthorizedRequestError(),
    new ForbiddenRequestError(''),
    new ResourceNotFoundError(''),
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'AggregatedCuratorApplicationSchema'
  },
  pathParams: [
    {
      name: 'id',
      description: `The ID of the curator application to get.`,
      type: 'string'
    }
  ],
  queryParams: [
    {
      name: 'accept',
      description: `Whether the application is accepted or denied.`,
      type: 'boolean',
      required: true,
      isArray: false
    }
  ],
  tokenRequired: true
};

export default data;
