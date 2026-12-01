import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { UserModel } from '@models/UserModel';
import { AdminUserUpdateSchema } from '@schemas/UserSchema';
import { validate } from '@common/utils/schema';
import { ModelValidationError, ResourceNotFoundError } from '@common/aws/lambda/error';
import { updateUserByEmail, findPublicUserByUsername } from '@services/users/userService';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  let validatedUser: UserModel;
  try {
    validatedUser = validate(req.body as UserModel, AdminUserUpdateSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  const editedUserUsername = req.pathParams!.username!;
  const editedUser = await findPublicUserByUsername(editedUserUsername);
  if (!editedUser) {
    throw new ResourceNotFoundError(`User ${editedUserUsername} does not exist.`);
  }

  const model = await updateUserByEmail(editedUser.email, validatedUser);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
