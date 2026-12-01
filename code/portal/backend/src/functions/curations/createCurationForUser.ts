import HttpStatus from 'http-status-codes';
import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError, BadRequestError } from '@common/aws/lambda/error';
import { createCurationForUser } from '@services/curations/curationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const transformationId = req.queryParams?.transformation;
  const requestingUserId = req.user.email;

  if (!transformationId) {
    throw new BadRequestError(`Specify the transformation ID in the transformation query parameter!`);
  }

  const model = await createCurationForUser(requestingUserId, transformationId);
  if (!model) {
    throw new ResourceNotFoundError(`Transformation ${transformationId} does not exist or cannot be curated.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .withStatusCode(HttpStatus.CREATED)
    .build();
};

export default handler;
