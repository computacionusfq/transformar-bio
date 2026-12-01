import {
  createLambdaInvoke,
  createManualInvokeResponse,
  ManualInvokeResponse,
  safeLambda
} from '@common/aws/lambda/manualInvoke';
import { stage } from '@common/constants/app';
import { getNotifiableCuratorsWithTransformationCount } from '@services/users/userCurationService';

export type GetInvocationEvent = never

export type GetInvocationResult = [string[], number]

// Lambda name should be the same as specified in the serverless.yml lambda information.
const lambdaName = `${process.env.APP_STACK_NAME}-${stage}-manGetNotifCurators`;

// Execute the lambda below by calling this.
export const notifiableCuratorsGetInvoke = createLambdaInvoke<GetInvocationEvent, GetInvocationResult>(lambdaName);

// This function is included in serverless.yml, it should not be called directly, use the invoker above.
export const lambda = safeLambda(async (): Promise<ManualInvokeResponse<GetInvocationResult>> => {
  return createManualInvokeResponse(await getNotifiableCuratorsWithTransformationCount());
});
