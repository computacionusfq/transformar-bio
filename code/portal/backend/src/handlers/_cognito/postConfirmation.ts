import { PostConfirmationTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import confirmSignUp from '@functions/_cognito/postConfirmation/confirmSignUp';
import { POST_CONFIRMATION } from '@common/aws/cognito/triggers';

export const handler = async (event: PostConfirmationTriggerEvent) => {
  try {
    if (event.triggerSource === POST_CONFIRMATION.CONFIRM_SIGN_UP) {
      await confirmSignUp(event);
    }

    return event;
  } catch (error) {
    console.error(error);
    throw error;
  }
};
