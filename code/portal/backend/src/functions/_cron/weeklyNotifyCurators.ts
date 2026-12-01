import { notifiableCuratorsGetInvoke } from '@functions/_manuallyInvoked/users/getNotifiableCuratorsWithTransformationCount';
import { sendEmail } from '@common/aws/ses';
import { createCurateNotificationMessage } from '@common/aws/ses/templates/curation';
import { WEBSITE_URL } from '@common/constants/app';

const handler = async () => {
  const [curators, count] = await notifiableCuratorsGetInvoke(null as never);
  if (!count || !curators.length) {
    return;
  }

  console.info(`Will notify ${curators.length} curators about ${count} transformations`);

  const emailSubject = `[Call to Action] - ${count} transformations in need of curation`;
  const emailNotification = createCurateNotificationMessage({
    COUNT: count,
    WEBSITE_URL
  });

  await Promise.all(curators.map((email) => {
    return sendEmail({
      toAddress: email,
      subject: emailSubject,
      htmlMessage: emailNotification.html,
      textMessage: emailNotification.text
    });
  }));
};

export default handler;
