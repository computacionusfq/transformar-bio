import {
  APIGatewayProxyEventHeaders,
  APIGatewayProxyEventPathParameters,
  APIGatewayProxyEventQueryStringParameters
} from 'aws-lambda/trigger/api-gateway-proxy';
import { LambdaResponse, LambdaResponseBuilder } from './response';
import { APIGatewayV2InputEvent, HttpRequestHandlerFunction, HttpRequestTransformFunction, ValidHttpPromise, ValidHttpPromiseParameter } from './types';
import { HttpError, InternalServerError, MalformedEventError } from './error';

export interface LambdaHttpRequest {
  path: string,
  method: string,
  headers: APIGatewayProxyEventHeaders,
  queryParams: APIGatewayProxyEventQueryStringParameters | null,
  pathParams: APIGatewayProxyEventPathParameters | null,
  body: object,
  rawBody: string,
  requestPath: string
  origin: string,
  sub: string | null
}

const resolveError = (_req: LambdaHttpRequest, e: Error): LambdaResponse => {
  const error = e instanceof HttpError ? e : new InternalServerError(e.message);
  return new LambdaResponseBuilder()
    .withError(error)
    .build();
};

const sanitizeErrorHandlerResponse = (_req: LambdaHttpRequest, res: ValidHttpPromiseParameter) => {
  if (res instanceof LambdaResponse) {
    return res;
  }
  return new LambdaResponseBuilder()
    .withData(res)
    .build();
};

const errorHandlerWrapper = (handler: HttpRequestHandlerFunction, event: APIGatewayV2InputEvent, transformEvent: HttpRequestTransformFunction): ValidHttpPromise => {
  let transformedEvent : LambdaHttpRequest;
  try {
    transformedEvent = transformEvent(event);
  } catch (e) {
    console.error('Error transforming event using http errorHandlerWrapper');
    console.error(e);
    return Promise.resolve(resolveError(transformedEvent!, new MalformedEventError((e as Error).message)));
  }
  return handler(transformedEvent)
    .then((result) => sanitizeErrorHandlerResponse(transformedEvent, result))
    .catch((e) => {
      console.error(e);
      return resolveError(transformedEvent, e);
    });
};

const normalizeHeaders = (headers: APIGatewayProxyEventHeaders) => {
  const normalizedHeaders: APIGatewayProxyEventHeaders = {};
  if (headers) {
    Object.keys(headers).forEach((key) => {
      normalizedHeaders[key.toLowerCase()] = headers[key];
    });
  }
  return normalizedHeaders;
};

const transformEvent = (event: APIGatewayV2InputEvent) : LambdaHttpRequest => {
  const { requestContext, queryStringParameters, pathParameters, body } = event;
  const { path, method } = requestContext.http;

  const headers = normalizeHeaders(event.headers);
  return {
    path,
    method,
    headers,
    queryParams: queryStringParameters || null,
    pathParams: pathParameters || null,
    body: body ? JSON.parse(body) : {},
    rawBody: body || '',
    origin: headers.origin || '',
    requestPath: `${headers['x-forwarded-proto']}://${headers.host}/${process.env.DEVELOPMENT_STAGE}${path}`,
    sub: event.requestContext?.authorizer?.principalId || (event.requestContext.authorizer as any)?.lambda?.principalId || event.requestContext.authorizer?.jwt?.claims?.sub as string || null
  };
};

const wrap = (handler: HttpRequestHandlerFunction, event : APIGatewayV2InputEvent) : ValidHttpPromise => {
  return errorHandlerWrapper(handler, event, transformEvent);
};

export default wrap;
