import { CustomMessageResendCodeTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import { createResendCodeMessage } from '@common/aws/ses/templates/cognito';

const handler = async (event: CustomMessageResendCodeTriggerEvent) => {
  event.response.emailSubject = 'Please verify your email';
  event.response.emailMessage = createResendCodeMessage({
    VERIFICATION_LINK: '{##Verify Your Email##}'
  });

  return event;
};

export default handler;
