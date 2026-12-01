import { HttpRequestHandlerWithOptionalUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { findFullPublicUserByUsername } from '@services/users/userService';

const handler: HttpRequestHandlerWithOptionalUserFunction = async (req) => {
  const username = req.pathParams!.username!;
  const lang = req.queryParams?.lang ?? 'en';
  const requestingUserId = req.user?.email ?? null;

  const model = await findFullPublicUserByUsername(lang, username, requestingUserId);
  if (!model) {
    throw new ResourceNotFoundError(`User ${username} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
