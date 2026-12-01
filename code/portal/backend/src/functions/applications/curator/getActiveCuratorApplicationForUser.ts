import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { getActiveCuratorApplicationForUser } from '@services/applications/curatorApplicationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const model = await getActiveCuratorApplicationForUser(req.user.email);
  if (!model) {
    throw new ResourceNotFoundError('There is no active curator application for this user.');
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
