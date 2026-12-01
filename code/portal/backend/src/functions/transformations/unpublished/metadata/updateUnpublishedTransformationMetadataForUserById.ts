import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ModelValidationError, ResourceNotFoundError } from '@common/aws/lambda/error';
import { updateTransformationMetadataForUserById } from '@services/transformations/metadataService';
import { TransformationMetadataModel } from '@models/TransformationModel';
import { TransformationMetadataUpdateSchema } from '@schemas/TransformationSchema';
import { validate } from '@common/utils/schema';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;

  let validatedData: TransformationMetadataModel;
  try {
    validatedData = validate(req.body as TransformationMetadataModel, TransformationMetadataUpdateSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  const model = await updateTransformationMetadataForUserById(req.user.email, id, validatedData);
  if (!model) {
    throw new ResourceNotFoundError(`Transformation ${id} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model!)
    .build();
};

export default handler;
