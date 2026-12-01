import {
  CustomMessageTriggerEvent,
  CustomMessageSignUpTriggerEvent,
  CustomMessageAdminCreateUserTriggerEvent,
  CustomMessageResendCodeTriggerEvent,
  CustomMessageForgotPasswordTriggerEvent,
  CustomMessageAuthenticationTriggerEvent
} from 'aws-lambda/trigger/cognito-user-pool-trigger';
import signUp from '@functions/_cognito/customMessage/signUp';
import adminCreateUser from '@functions/_cognito/customMessage/adminCreateUser';
import resendCode from '@functions/_cognito/customMessage/resendCode';
import forgotPassword from '@functions/_cognito/customMessage/forgotPassword';
import authentication from '@functions/_cognito/customMessage/authentication';
import { CUSTOM_MESSAGE } from '@common/aws/cognito/triggers';

export const handler = async (event: CustomMessageTriggerEvent) => {
  try {
    if (event.triggerSource === CUSTOM_MESSAGE.SIGN_UP) {
      return await signUp(event as CustomMessageSignUpTriggerEvent);
    }

    if (event.triggerSource === CUSTOM_MESSAGE.ADMIN_CREATE_USER) {
      return await adminCreateUser(event as CustomMessageAdminCreateUserTriggerEvent);
    }

    if (event.triggerSource === CUSTOM_MESSAGE.RESEND_CODE) {
      return await resendCode(event as CustomMessageResendCodeTriggerEvent);
    }

    if (event.triggerSource === CUSTOM_MESSAGE.FORGOT_PASSWORD) {
      return await forgotPassword(event as CustomMessageForgotPasswordTriggerEvent);
    }

    if (event.triggerSource === CUSTOM_MESSAGE.AUTHENTICATION) {
      return await authentication(event as CustomMessageAuthenticationTriggerEvent);
    }

    return event;
  } catch (error) {
    console.error(error);
    throw error;
  }
};
