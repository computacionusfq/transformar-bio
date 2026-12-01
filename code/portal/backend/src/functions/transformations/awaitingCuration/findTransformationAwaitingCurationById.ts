import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { findTransformationAwaitingCurationById } from '@services/transformations/awaitingCurationTransformationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;
  const model = await findTransformationAwaitingCurationById(id);
  if (!model) {
    throw new ResourceNotFoundError(`Transformation ${id} does not exist or it does not need to be cured.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
