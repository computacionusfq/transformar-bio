import {
  createLambdaInvoke,
  createManualInvokeResponse,
  ManualInvokeResponse,
  safeLambda
} from '@common/aws/lambda/manualInvoke';
import { stage } from '@common/constants/app';
import { TransformationCurationModel, TransformationObjectModel } from '@models/TransformationModel';
import { PartialUserModel } from '@models/UserModel';
import { ForEachLocale, SupportedLocale } from '@common/aws/translate';
import {
  curateTransformationNoPublish,
  curateTransformationPublish
} from '@services/transformations/awaitingCurationTransformationService';

export type PublishInvocationEvent = {
  transformationId: string,
  curation: TransformationCurationModel,
  requestingUser: PartialUserModel,
  translated?: ForEachLocale<TransformationObjectModel>
  sourceLang?: SupportedLocale
};

export type PublishInvocationResult = TransformationCurationModel;

// Lambda name should be the same as specified in the serverless.yml lambda information.
const lambdaName = `${process.env.APP_STACK_NAME}-${stage}-manPublishTransformationAwCur`;

// Execute the lambda below by calling this.
export const transformationPublishInvoke = createLambdaInvoke<PublishInvocationEvent, PublishInvocationResult>(lambdaName);

// This function is included in serverless.yml, it should not be called directly, use the invoker above.
export const lambda = safeLambda(async (event: PublishInvocationEvent): Promise<ManualInvokeResponse<PublishInvocationResult>> => {
  if (event.curation.publish) {
    return createManualInvokeResponse(
      await curateTransformationPublish({
        transformationId: event.transformationId,
        curatorEmail: event.requestingUser.email,
        curation: event.curation,
        translatedTransformations: event.translated!,
        sourceLang: event.sourceLang!
      })
    );
  }

  return createManualInvokeResponse(
    await curateTransformationNoPublish({
      transformationId: event.transformationId,
      curatorEmail: event.requestingUser.email,
      curation: event.curation
    })
  );
});
