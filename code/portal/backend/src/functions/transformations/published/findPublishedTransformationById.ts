import { HttpRequestHandlerWithOptionalUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { BadRequestError, ResourceNotFoundError } from '@common/aws/lambda/error';
import { findPublishedTransformationById } from '@services/transformations/publishedTransformationService';

const handler: HttpRequestHandlerWithOptionalUserFunction = async (req) => {
  const id = req.pathParams!.id!;
  const lang = req.queryParams?.lang;
  const requestingUserId = req.user?.email ?? null;

  if (!lang) {
    throw new BadRequestError('lang query parameter is required.');
  }

  const model = await findPublishedTransformationById(id, lang, requestingUserId);
  if (!model) {
    throw new ResourceNotFoundError(`Published transformation ${id} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
