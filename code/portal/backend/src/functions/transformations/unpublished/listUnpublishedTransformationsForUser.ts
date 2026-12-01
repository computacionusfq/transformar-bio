import { HttpRequestHandlerWithPagination, LambdaHttpRequestWithUser } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { listUnpublishedTransformationsForUser } from '@services/transformations/unpublishedTransformationService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequestWithUser> = async (req) => {
  const model = await listUnpublishedTransformationsForUser(req.user.email, req.pagination);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
