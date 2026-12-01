import { HttpRequestHandlerWithPagination, LambdaHttpRequestWithUser } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { listAwaitingCurationTransformations } from '@services/transformations/awaitingCurationTransformationService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequestWithUser> = async (req) => {
  const model = await listAwaitingCurationTransformations(req.pagination);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
