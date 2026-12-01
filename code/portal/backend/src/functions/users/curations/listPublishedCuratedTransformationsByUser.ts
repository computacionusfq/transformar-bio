import { HttpRequestHandlerWithPagination, LambdaHttpRequestWithOptionalUser } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { findPublicUserByUsername } from '@services/users/userService';
import { listPublishedCuratedTransformationsByUser } from '@services/users/userCurationService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequestWithOptionalUser> = async (req) => {
  const username = req.pathParams!.username!;
  const lang = req.queryParams?.lang ?? 'en';
  const requestingUserId = req.user?.email ?? null;

  const user = await findPublicUserByUsername(username);
  if (!user) {
    throw new ResourceNotFoundError(`User ${username} does not exist.`);
  }

  const model = await listPublishedCuratedTransformationsByUser(lang, user.email, req.pagination, requestingUserId);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
