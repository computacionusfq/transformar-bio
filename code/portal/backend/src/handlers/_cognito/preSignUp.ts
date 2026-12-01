import { PreSignUpTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import signUp from '@functions/_cognito/preSignUp/signUp';
import { PRE_SIGN_UP } from '@common/aws/cognito/triggers';

export const handler = async (event: PreSignUpTriggerEvent) => {
  try {
    if (event.triggerSource === PRE_SIGN_UP.SIGN_UP) {
      await signUp(event);
    }

    return event;
  } catch (error) {
    console.error(error);
    throw error;
  }
};
