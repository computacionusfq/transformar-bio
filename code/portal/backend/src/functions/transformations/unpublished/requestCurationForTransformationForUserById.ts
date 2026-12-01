import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError, BadRequestError, ModelValidationError } from '@common/aws/lambda/error';
import { findUnpublishedTransformationForUserById, requestCurationForTransformationForUserById } from '@services/transformations/unpublishedTransformationService';
import { TransformationObjectFinalSchema } from '@schemas/TransformationSchema';
import { validate } from '@common/utils/schema';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;

  const transformation = await findUnpublishedTransformationForUserById(req.user.email, id);
  if (!transformation) {
    throw new ResourceNotFoundError(`Transformation ${id} does not exist.`);
  }

  if (transformation.status !== 'DRAFT' && transformation.status !== 'CHANGES_REQUESTED') {
    throw new BadRequestError("Transformations can only request curation if they're drafts or if changes have been requested by a curator already.");
  }

  try {
    validate(transformation.transformation_obj, TransformationObjectFinalSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  const model = await requestCurationForTransformationForUserById(req.user.email, id);
  return new LambdaResponseBuilder()
    .withData(model!)
    .build();
};

export default handler;
