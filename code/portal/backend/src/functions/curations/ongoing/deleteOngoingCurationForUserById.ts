import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { deleteOngoingCurationForUserById } from '@services/curations/ongoingCurationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const curationId = req.pathParams!.id!;
  const requestingUserId = req.user.email;

  const model = await deleteOngoingCurationForUserById(requestingUserId, curationId);
  if (!model) {
    throw new ResourceNotFoundError(`Curation ${curationId} does not exist or cannot be deleted.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
