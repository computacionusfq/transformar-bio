import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { BadRequestError } from '@common/aws/lambda/error';

type ListResourceFunctionType<T> = (lang: string) => Promise<T[]>;

const createHandler = <T extends object>(listResourceFunction: ListResourceFunctionType<T>): HttpRequestHandlerFunction => {
  return async (req) => {
    const lang = req.queryParams?.lang;
    if (!lang) {
      throw new BadRequestError('lang query parameter is required.');
    }

    const model = await listResourceFunction(lang);
    return new LambdaResponseBuilder()
      .withData(model)
      .build();
  };
};

export default createHandler;
