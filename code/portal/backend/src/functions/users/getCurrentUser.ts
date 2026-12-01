import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { findUserBySub } from '@services/users/userService';

const handler: HttpRequestHandlerFunction = async (req) => {
  const model = await findUserBySub(req.sub!);
  if (!model) {
    throw new ResourceNotFoundError('Your user could not be found by the server.');
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
