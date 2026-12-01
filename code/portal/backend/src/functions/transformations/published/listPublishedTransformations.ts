import { HttpRequestHandlerWithPagination, LambdaHttpRequestWithOptionalUser } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { listPublishedTransformations } from '@services/transformations/publishedTransformationService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequestWithOptionalUser> = async (req) => {
  const lang = req.queryParams?.lang ?? 'en';
  const requestingUserId = req.user?.email ?? null;

  const model = await listPublishedTransformations(lang, req.pagination, requestingUserId);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
