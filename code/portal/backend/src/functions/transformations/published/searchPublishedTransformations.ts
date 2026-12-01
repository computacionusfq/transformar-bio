import { HttpRequestHandlerWithPagination, LambdaHttpRequestWithOptionalUser } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { searchPublishedTransformations, listPublishedTransformations } from '@services/transformations/publishedTransformationService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequestWithOptionalUser> = async (req) => {
  const lang = req.queryParams?.lang ?? 'en';
  const query = req.queryParams?.query;
  const requestingUserId = req.user?.email ?? null;

  const model = query ?
    await searchPublishedTransformations(lang, query, req.pagination, requestingUserId) :
    await listPublishedTransformations(lang, req.pagination, requestingUserId);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
