import { applyTemplate } from '@common/aws/ses/templating';
import { applyBaseTemplate } from '@common/aws/ses/templates/base';
import signup from './html/cognito/signup.content.html';
import adminCreateUser from './html/cognito/adminCreateUser.content.html';
import resendCode from './html/cognito/resendCode.content.html';
import forgotPassword from './html/cognito/forgotPassword.content.html';
import authentication from './html/cognito/authentication.content.html';

export type SignUpMessageValues = {
  VERIFICATION_LINK: string
};

export const createSignUpMessage = (values: SignUpMessageValues): string => {
  const contentTemplate = applyTemplate(signup, values);
  return applyBaseTemplate({ CONTENT: contentTemplate });
};

export type AdminCreateUserMessageValues = {
  USERNAME: string,
  PASSWORD: string
};

export const createAdminCreateUserMessage = (values: AdminCreateUserMessageValues): string => {
  const contentTemplate = applyTemplate(adminCreateUser, values);
  return applyBaseTemplate({ CONTENT: contentTemplate });
};

export type ResendCodeMessageValues = {
  VERIFICATION_LINK: string
};

export const createResendCodeMessage = (values: ResendCodeMessageValues): string => {
  const contentTemplate = applyTemplate(resendCode, values);
  return applyBaseTemplate({ CONTENT: contentTemplate });
};

export type ForgotPasswordMessageValues = {
  VERIFICATION_CODE: string
};

export const createForgotPasswordMessage = (values: ForgotPasswordMessageValues): string => {
  const contentTemplate = applyTemplate(forgotPassword, values);
  return applyBaseTemplate({ CONTENT: contentTemplate });
};

export type AuthenticationMessageValues = {
  VERIFICATION_CODE: string
};

export const createAuthenticationMessage = (values: AuthenticationMessageValues): string => {
  const contentTemplate = applyTemplate(authentication, values);
  return applyBaseTemplate({ CONTENT: contentTemplate });
};
