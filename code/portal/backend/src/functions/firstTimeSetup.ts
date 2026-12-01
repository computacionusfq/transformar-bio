import HttpStatus from 'http-status-codes';
import { LambdaResponse, LambdaResponseBuilder } from '@common/aws/lambda/response';
import { firstTimeSetup } from '@services/generalService';

const handler = async (): Promise<LambdaResponse> => {
  await firstTimeSetup();
  return new LambdaResponseBuilder()
    .withStatusCode(HttpStatus.NO_CONTENT)
    .build();
};

export default handler;
