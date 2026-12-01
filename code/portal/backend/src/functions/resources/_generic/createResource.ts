import HttpStatus from 'http-status-codes';
import { Schema } from 'joi';
import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { validate } from '@common/utils/schema';
import { ModelValidationError } from '@common/aws/lambda/error';

type CreateResourceFunctionType<T> = (model: T) => Promise<T>;

const createHandler = <T extends object>(createResourceFunction: CreateResourceFunctionType<T>, CreateSchema: Schema): HttpRequestHandlerWithUserFunction => {
  return async (req) => {
    let validatedResource: T;
    try {
      validatedResource = validate(req.body as T, CreateSchema);
    } catch (error) {
      throw new ModelValidationError((error as Error).message);
    }

    const model = await createResourceFunction(validatedResource);
    return new LambdaResponseBuilder()
      .withStatusCode(HttpStatus.CREATED)
      .withData(model)
      .build();
  };
};

export default createHandler;
