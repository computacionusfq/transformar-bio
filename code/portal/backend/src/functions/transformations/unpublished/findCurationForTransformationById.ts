import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError, BadRequestError } from '@common/aws/lambda/error';
import { findCurationForTransformationById } from '@services/transformations/curationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;
  const limitParam = req.queryParams?.limit ?? 'NaN';
  const limit = parseInt(limitParam, 10);

  if (isNaN(limit) || limit < 1) {
    throw new BadRequestError('Limit parameter must be a number greater than 1.');
  }

  const model = await findCurationForTransformationById(req.user.email, id, { limit });
  if (!model) {
    throw new ResourceNotFoundError(`Transformation ${id} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
