import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ResourceNotFoundError } from '@common/aws/lambda/error';
import { capitalize } from '@common/utils/string';

type DeleteResourceFunctionType<T> = (id: string) => Promise<T[] | null>;

const createHandler = <T extends object>(deleteResourceFunction: DeleteResourceFunctionType<T>, singularName: string): HttpRequestHandlerWithUserFunction => {
  return async (req) => {
    const id = req.pathParams!.id!;
    const model = await deleteResourceFunction(id);
    if (!model) {
      throw new ResourceNotFoundError(`${capitalize(singularName)} ${id} does not exist.`);
    }

    return new LambdaResponseBuilder()
      .withData(model)
      .build();
  };
};

export default createHandler;
