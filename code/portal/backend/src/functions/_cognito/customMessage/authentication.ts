import { CustomMessageAuthenticationTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import { createAuthenticationMessage } from '@common/aws/ses/templates/cognito';

const handler = async (event: CustomMessageAuthenticationTriggerEvent) => {
  event.response.emailSubject = 'Your MFA code';
  event.response.emailMessage = createAuthenticationMessage({
    VERIFICATION_CODE: event.request.codeParameter
  });

  return event;
};

export default handler;
