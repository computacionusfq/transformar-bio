import {
  createLambdaInvoke,
  createManualInvokeError, createManualInvokeResponse,
  ManualInvokeResponse,
  safeLambda
} from '@common/aws/lambda/manualInvoke';
import { stage } from '@common/constants/app';
import { PartialUserModel } from '@models/UserModel';
import { AggregatedCurationForUserTransformationOBJModel } from '@models/TransformationModel';
import { ForbiddenRequestError, ResourceNotFoundError } from '@common/aws/lambda/error';
import { findPartialUserBySub } from '@services/users/userService';
import { findCurationForUserById } from '@services/curations/curationService';

export type GetInvocationEvent = {
  curationId: string,
  requestingUserId: string
}

export type GetInvocationResult = AggregatedCurationForUserTransformationOBJModel & {
  requestingUser: PartialUserModel
}

// Lambda name should be the same as specified in the serverless.yml lambda information.
const lambdaName = `${process.env.APP_STACK_NAME}-${stage}-manGetOngoingCuration`;

// Execute the lambda below by calling this.
export const curationGetInvoke = createLambdaInvoke<GetInvocationEvent, GetInvocationResult>(lambdaName);

// This function is included in serverless.yml, it should not be called directly, use the invoker above.
export const lambda = safeLambda(async (event: GetInvocationEvent): Promise<ManualInvokeResponse<GetInvocationResult>> => {
  const requestingUser = await findPartialUserBySub(event.requestingUserId);
  if (!requestingUser || (requestingUser.role !== 'EXPERT' && requestingUser.role !== 'ADMINISTRATOR')) {
    return createManualInvokeError(new ForbiddenRequestError('You cannot commit a curation, you lack the EXPERT role.'));
  }

  const aggregatedCuration = await findCurationForUserById(requestingUser.email, event.curationId);
  if (!aggregatedCuration || aggregatedCuration.curation.committed) {
    return createManualInvokeError(new ResourceNotFoundError(`Ongoing curation ${event.curationId} does not exist or it has already been committed.`));
  }

  return createManualInvokeResponse({
    requestingUser,
    ...aggregatedCuration
  });
});
