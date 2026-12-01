import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { deleteUnpublishedTransformationForUserById } from '@services/transformations/unpublishedTransformationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;
  const model = await deleteUnpublishedTransformationForUserById(req.user.email, id);
  if (!model) {
    throw new ResourceNotFoundError(`Transformation ${id} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
