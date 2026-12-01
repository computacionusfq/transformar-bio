import { HttpRequestHandlerWithPagination } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { LambdaHttpRequest } from '@common/aws/lambda/httpWrapper';
import { listPartialUsers } from '@services/users/userService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequest> = async (req) => {
  const model = await listPartialUsers(req.pagination);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
