import { APIGatewayProxyEventV2WithJWTAuthorizer } from 'aws-lambda/trigger/api-gateway-proxy';
import { LambdaHttpRequest } from './httpWrapper';
import { LambdaResponse } from './response';
import { PartialUserModel } from '@models/UserModel';
import { PaginationRequest } from '@common/utils/pagination';

export interface LambdaHttpRequestWithUser extends LambdaHttpRequest {
  user: PartialUserModel
}
export interface LambdaHttpRequestWithOptionalUser extends LambdaHttpRequest {
  user: PartialUserModel | null
}
export type RequestWithPagination<T extends LambdaHttpRequest> = T & {
  pagination: PaginationRequest
}

export type APIGatewayV2InputEvent = APIGatewayProxyEventV2WithJWTAuthorizer;

export type LambdaEventHeaderValue = string | boolean | undefined;
export interface LambdaEventHeaders {
  [name: string]: LambdaEventHeaderValue
}

export type ValidHttpPromiseParameter = LambdaResponse | string;
export type ValidHttpPromise = Promise<ValidHttpPromiseParameter>;

export type GenericHttpRequestHandlerFunction<T extends LambdaHttpRequest> = (req: T) => ValidHttpPromise;
export type HttpRequestHandlerFunction = GenericHttpRequestHandlerFunction<LambdaHttpRequest>;
export type HttpRequestHandlerWithUserFunction = GenericHttpRequestHandlerFunction<LambdaHttpRequestWithUser>;
export type HttpRequestHandlerWithOptionalUserFunction = GenericHttpRequestHandlerFunction<LambdaHttpRequestWithOptionalUser>;
export type HttpRequestHandlerWithPagination<T extends LambdaHttpRequest> = GenericHttpRequestHandlerFunction<RequestWithPagination<T>>;

export type HttpRequestTransformFunction = (event: APIGatewayV2InputEvent) => LambdaHttpRequest;
