import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { listLanguages } from '@services/resources/languageService';

const handler: HttpRequestHandlerFunction = async () => {
  const model = await listLanguages();
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
