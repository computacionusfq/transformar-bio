import { applyTemplate } from '@common/aws/ses/templating';
import { applyBaseTemplate, TemplateMessageResult } from '@common/aws/ses/templates/base';
import curatedNoPublish from './html/curation/curated_nopublish.content.html';
import curatedPublish from './html/curation/curated_publish.content.html';
import notificationCurate from './html/curation/notification_curate.content.html';

export type CuratedNoPublishMessageValues = {
  TRANSFORMATION_NAME: string,
  TRANSFORMATION_ID: string | number,
  WEBSITE_URL: string,
};

export const createCuratedNoPublishMessage = (values: CuratedNoPublishMessageValues): TemplateMessageResult => {
  const rawTextSummary = `
One of our curators has curated your transformation %%TRANSFORMATION_NAME%%.
Your transformation is not ready to be published and needs some modifications before it can go live.
Please check your transformation to see what the curator had to say about your transformation, and edit it accordingly.
  `.trim();

  const contentTemplate = applyTemplate(curatedNoPublish, values);
  return {
    html: applyBaseTemplate({ CONTENT: contentTemplate }),
    text: applyTemplate(rawTextSummary, values)
  };
};

export type CuratedPublishMessageValues = {
  TRANSFORMATION_NAME: string,
  TRANSFORMATION_ID: string | number,
  WEBSITE_URL: string,
};

export const createCuratedPublishMessage = (values: CuratedPublishMessageValues): TemplateMessageResult => {
  const rawTextSummary = `
Congratulations!
One of our curators has curated your transformation %%TRANSFORMATION_NAME%%.
Your transformation has been published!
You can check out your published transformation here.
Thank you for participating as a Transformar contributor, we hope to see more from you in the future!
  `.trim();

  const contentTemplate = applyTemplate(curatedPublish, values);
  return {
    html: applyBaseTemplate({ CONTENT: contentTemplate }),
    text: applyTemplate(rawTextSummary, values)
  };
};

export type CurateNotificationMessageValues = {
  COUNT: number,
  WEBSITE_URL: string,
};

export const createCurateNotificationMessage = (values: CurateNotificationMessageValues): TemplateMessageResult => {
  const rawTextSummary = `
Dear curator,
There are currently %%COUNT%% transformations in need of curation. We would appreciate if you could help curating any of these transformations here.
Thank you for participating as a Transformar curator, your input is highly valuable to us and the Transformar community!
  `.trim();

  const contentTemplate = applyTemplate(notificationCurate, values);
  return {
    html: applyBaseTemplate({ CONTENT: contentTemplate }),
    text: applyTemplate(rawTextSummary, values)
  };
};
