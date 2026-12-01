import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { findPublicUserByUsername } from '@services/users/userService';

const handler: HttpRequestHandlerFunction = async (req) => {
  const username = req.pathParams!.username!;
  const model = await findPublicUserByUsername(username);
  if (!model) {
    throw new ResourceNotFoundError(`User ${username} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
