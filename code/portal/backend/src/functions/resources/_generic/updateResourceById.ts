import { Schema } from 'joi';
import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ModelValidationError, ResourceNotFoundError, BadRequestError } from '@common/aws/lambda/error';
import { validate } from '@common/utils/schema';
import { capitalize } from '@common/utils/string';

type UpdateResourceFunction<T> = (id: string, lang: string, model: T) => Promise<T | null>;

const createHandler = <T extends object>(updateResourceFunction: UpdateResourceFunction<T>, UpdateSchema: Schema, singularName: string): HttpRequestHandlerWithUserFunction => {
  return async (req) => {
    const id = req.pathParams!.id!;
    const lang = req.queryParams?.lang;

    if (!lang) {
      throw new BadRequestError('lang query parameter is required.');
    }

    let validatedResource: T;
    try {
      validatedResource = validate(req.body as T, UpdateSchema);
    } catch (error) {
      throw new ModelValidationError((error as Error).message);
    }

    const model = await updateResourceFunction(id, lang, validatedResource);
    if (!model) {
      throw new ResourceNotFoundError(`${capitalize(singularName)} ${id} with language ${lang} does not exist.`);
    }

    return new LambdaResponseBuilder()
      .withData(model)
      .build();
  };
};

export default createHandler;
