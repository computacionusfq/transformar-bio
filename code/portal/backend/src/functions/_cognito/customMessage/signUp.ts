import { CustomMessageSignUpTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import { createSignUpMessage } from '@common/aws/ses/templates/cognito';

const handler = async (event: CustomMessageSignUpTriggerEvent) => {
  event.response.emailSubject = 'Please verify your email';
  event.response.emailMessage = createSignUpMessage({
    VERIFICATION_LINK: '{##Verify Your Email##}'
  });

  return event;
};

export default handler;
