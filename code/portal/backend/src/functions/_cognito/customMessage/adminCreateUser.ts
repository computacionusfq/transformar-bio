import { CustomMessageAdminCreateUserTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import { createAdminCreateUserMessage } from '@common/aws/ses/templates/cognito';

const handler = async (event: CustomMessageAdminCreateUserTriggerEvent) => {
  event.response.emailSubject = 'Welcome to Transformar';
  event.response.emailMessage = createAdminCreateUserMessage({
    USERNAME: event.request.usernameParameter!,
    PASSWORD: event.request.codeParameter
  });

  return event;
};

export default handler;
