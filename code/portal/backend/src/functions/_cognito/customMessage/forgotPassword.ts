import { CustomMessageForgotPasswordTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import { createForgotPasswordMessage } from '@common/aws/ses/templates/cognito';

const handler = async (event: CustomMessageForgotPasswordTriggerEvent) => {
  event.response.emailSubject = 'Reset your password';
  event.response.emailMessage = createForgotPasswordMessage({
    VERIFICATION_CODE: event.request.codeParameter
  });

  return event;
};

export default handler;
