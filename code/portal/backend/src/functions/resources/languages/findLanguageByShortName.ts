import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { findLanguageByShortName } from '@services/resources/languageService';
import { ResourceNotFoundError } from '@common/aws/lambda/error';

const handler: HttpRequestHandlerFunction = async (req) => {
  const shortName = req.pathParams!.shortName!;
  const model = await findLanguageByShortName(shortName);
  if (!model) {
    throw new ResourceNotFoundError(`Language ${shortName} does not exist.`);
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
