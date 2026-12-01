import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { BadRequestError, ModelValidationError, ResourceNotFoundError } from '@common/aws/lambda/error';
import { updateUnpublishedTransformationForUserById, findUnpublishedTransformationForUserById } from '@services/transformations/unpublishedTransformationService';
import { TransformationObjectModel } from '@models/TransformationModel';
import { TransformationObjectSchema } from '@schemas/TransformationSchema';
import { validate } from '@common/utils/schema';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;

  const transformation = await findUnpublishedTransformationForUserById(req.user.email, id);
  if (!transformation) {
    throw new ResourceNotFoundError(`Transformation ${id} does not exist.`);
  }

  if (transformation.status !== 'DRAFT' && transformation.status !== 'CHANGES_REQUESTED') {
    throw new BadRequestError("Transformations can only be updated if they're drafts or if changes have been requested by a curator.");
  }

  let validatedData: TransformationObjectModel;
  try {
    validatedData = validate(req.body as TransformationObjectModel, TransformationObjectSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  const model = await updateUnpublishedTransformationForUserById(req.user.email, id, validatedData);
  return new LambdaResponseBuilder()
    .withData(model!)
    .build();
};

export default handler;
