import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { BadRequestError, ResourceNotFoundError } from '@common/aws/lambda/error';
import { processCuratorApplicationById } from '@services/applications/curatorApplicationService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;
  const accept = req.queryParams?.accept;

  if (accept !== 'true' && accept !== 'false') {
    throw new BadRequestError('accept query parameter must be either true or false.');
  }

  const model = await processCuratorApplicationById(id, accept === 'true');
  if (!model) {
    throw new ResourceNotFoundError(`Curator application ${id} does not exist or has been already processed.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
