import { applyTemplate } from '@common/aws/ses/templating';
import base from './html/base.html';

export type BaseTemplateValuesComplete = {
  CONTENT: string,
  CC_YEAR: number
};

export type BaseTemplateValues = Omit<BaseTemplateValuesComplete, 'CC_YEAR'>;

export const applyBaseTemplate = (values: BaseTemplateValues) => {
  return applyTemplate(base, { ...values, CC_YEAR: new Date().getFullYear() });
};

export type TemplateMessageResult = {
  text: string,
  html: string
}
