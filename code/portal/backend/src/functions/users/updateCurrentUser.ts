import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { UserModel } from '@models/UserModel';
import { SelfUserUpdateSchema } from '@schemas/UserSchema';
import { validate } from '@common/utils/schema';
import { ModelValidationError } from '@common/aws/lambda/error';
import { updateUserBySub } from '@services/users/userService';

const handler: HttpRequestHandlerFunction = async (req) => {
  let validatedUser: UserModel;
  try {
    validatedUser = validate(req.body as UserModel, SelfUserUpdateSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  const model = await updateUserBySub(req.sub!, validatedUser);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
