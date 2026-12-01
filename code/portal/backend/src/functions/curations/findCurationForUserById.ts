import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { findCurationForUserById } from '@services/curations/curationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const curationId = req.pathParams!.id!;
  const requestingUserId = req.user.email;

  const model = await findCurationForUserById(requestingUserId, curationId);
  if (!model) {
    throw new ResourceNotFoundError(`Curation ${curationId} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
