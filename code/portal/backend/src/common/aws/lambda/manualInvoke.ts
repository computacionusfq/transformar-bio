import { Lambda, AWSError } from 'aws-sdk';
import safeJsonStringify from 'safe-json-stringify';
import { HttpError, HttpErrorFactory, InternalServerError } from './error';

const accessKeyId = process.env.AWS_TRANSLATE_ACCESS_KEY_ID!;
const secretAccessKey = process.env.AWS_TRANSLATE_SECRET_ACCESS_KEY!;
const region = process.env.AWS_STACK_REGION!;
const endpoint = process.env.DEVELOPMENT_STAGE === 'local' ?
  'http://localhost:3002' :
  `https://lambda.${region}.amazonaws.com`;

const lambda = new Lambda({ accessKeyId, secretAccessKey, region, endpoint });

export interface ManualInvokeResponse<T> {
  success: boolean
  error?: {
    name: string,
    message: string
  }
  result?: T
}

export const createLambdaInvoke = <E extends object, R>(name: string) => (event: E): Promise<R> => {
  return new Promise((resolve, reject) => {
    const params: Lambda.Types.InvocationRequest = {
      FunctionName: name,
      InvocationType: 'RequestResponse',
      LogType: 'Tail',
      Payload: safeJsonStringify(event)
    };

    lambda.invoke(params, (error: AWSError, response: Lambda.Types.InvocationResponse) => {
      if (error) {
        return reject(error);
      }

      const payload = JSON.parse(response.Payload as string) as ManualInvokeResponse<R>;

      if (!payload.success) {
        return reject(HttpErrorFactory.get(payload.error!.name, payload.error!.message));
      }

      return resolve(payload.result!);
    });
  });
};

export const createManualInvokeResponse = <T>(result: T): ManualInvokeResponse<T> => {
  return {
    success: true,
    result
  };
};

export const createManualInvokeError = (error: HttpError): ManualInvokeResponse<never> => {
  return {
    success: false,
    error: {
      name: error.name,
      message: error.message
    }
  };
};

export const safeLambda = <T extends object>(lambda: (event: T) => Promise<ManualInvokeResponse<unknown>>) => async (event: T) => {
  try {
    return await lambda(event);
  } catch (error) {
    return createManualInvokeError(new InternalServerError((error as Error).message));
  }
};
