import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError, ModelValidationError } from '@common/aws/lambda/error';
import { TransformationCurationModel } from '@models/TransformationModel';
import { TransformationCurationUpdateSchema } from '@schemas/CurationSchema';
import { validate } from '@common/utils/schema';
import { updateOngoingCurationForUserById } from '@services/curations/ongoingCurationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const curationId = req.pathParams!.id!;
  const requestingUserId = req.user.email;

  let validatedCuration: TransformationCurationModel;
  try {
    validatedCuration = validate(req.body as TransformationCurationModel, TransformationCurationUpdateSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  const model = await updateOngoingCurationForUserById(requestingUserId, curationId, validatedCuration);
  if (!model) {
    throw new ResourceNotFoundError(`Curation ${curationId} does not exist or cannot be updated.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
