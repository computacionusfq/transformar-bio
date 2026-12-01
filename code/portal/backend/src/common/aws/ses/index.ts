import { SES } from 'aws-sdk';

const FROM_EMAIL_ADDRESS = 'no-reply@transformar.bio';
const DEFAULT_CHARSET = 'UTF-8';

const accessKeyId = process.env.AWS_SES_ACCESS_KEY_ID!;
const secretAccessKey = process.env.AWS_SES_SECRET_ACCESS_KEY!;
const region = process.env.AWS_STACK_REGION!;

const sesApiVersion: SES.Types.apiVersion = '2010-12-01';

const ses = new SES({ accessKeyId, secretAccessKey, region, apiVersion: sesApiVersion });

export type EmailAddress = string | string[];
export type EmailPayload = {
  toAddress: EmailAddress,
  ccAddress?: EmailAddress,
  bccAddress?: EmailAddress,
  replyToAddress?: EmailAddress,
  subject: string
  htmlMessage: string
  textMessage: string
}

export const sendEmail = (payload: EmailPayload) => {
  const params: SES.Types.SendEmailRequest = {
    Source: FROM_EMAIL_ADDRESS,
    Destination: {
      ToAddresses: Array.isArray(payload.toAddress) ? payload.toAddress : [payload.toAddress],
      CcAddresses: payload.ccAddress ? (Array.isArray(payload.ccAddress) ? payload.ccAddress : [payload.ccAddress]) : [],
      BccAddresses: payload.bccAddress ? (Array.isArray(payload.bccAddress) ? payload.bccAddress : [payload.bccAddress]) : []
    },
    ReplyToAddresses: payload.replyToAddress ? (Array.isArray(payload.replyToAddress) ? payload.replyToAddress : [payload.replyToAddress]) : [],
    Message: {
      Subject: {
        Charset: DEFAULT_CHARSET,
        Data: payload.subject
      },
      Body: {
        Html: {
          Charset: DEFAULT_CHARSET,
          Data: payload.htmlMessage
        },
        Text: {
          Charset: DEFAULT_CHARSET,
          Data: payload.textMessage
        }
      }
    }
  };

  return ses.sendEmail(params).promise();
};
