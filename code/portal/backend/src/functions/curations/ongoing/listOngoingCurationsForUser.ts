import { HttpRequestHandlerWithPagination, LambdaHttpRequestWithUser } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { listOngoingCurationsForUser } from '@services/curations/ongoingCurationService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequestWithUser> = async (req) => {
  const requestingUserId = req.user.email;

  const model = await listOngoingCurationsForUser(requestingUserId, req.pagination);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
