import { PostConfirmationTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import { UserModel } from '@models/UserModel';
import { updateUserBySub } from '@services/users/userService';

const handler = async (event: PostConfirmationTriggerEvent) => {
  const sub = event.userName;
  console.info(`Received PostSignUp request for ${sub}`);

  await updateUserBySub(sub, {
    email_verified: true
  } as UserModel);

  console.info(`Completed PostSignUp request for ${sub}`);
};

export default handler;
