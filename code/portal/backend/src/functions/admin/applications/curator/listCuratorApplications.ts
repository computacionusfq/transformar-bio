import { HttpRequestHandlerWithPagination, LambdaHttpRequestWithUser } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { listCuratorApplications, listActiveCuratorApplications } from '@services/applications/curatorApplicationService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequestWithUser> = async (req) => {
  const active = req.queryParams?.active === 'true';

  const model = active ?
    await listActiveCuratorApplications(req.pagination) :
    await listCuratorApplications(req.pagination);

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
