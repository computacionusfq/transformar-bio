import HttpStatus from 'http-status-codes';
import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { createTransformationObjectForUser } from '@services/transformations/transformationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const model = await createTransformationObjectForUser(req.user.email);
  return new LambdaResponseBuilder()
    .withStatusCode(HttpStatus.CREATED)
    .withData(model)
    .build();
};

export default handler;
