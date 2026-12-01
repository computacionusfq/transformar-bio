import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { listAllResources } from '@services/resources/resourcesService';
import { BadRequestError } from '@common/aws/lambda/error';

const handler: HttpRequestHandlerFunction = async (req) => {
  const lang = req.queryParams?.lang;
  if (!lang) {
    throw new BadRequestError('lang query parameter is required.');
  }

  const model = await listAllResources(lang);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
