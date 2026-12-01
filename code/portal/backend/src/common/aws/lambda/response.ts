/* eslint-disable no-use-before-define */
import HttpStatus from 'http-status-codes';
import safeJsonStringify from 'safe-json-stringify';
import { LambdaEventHeaders, LambdaEventHeaderValue } from './types';
import { HttpError } from './error';

const FIRST_UNSUCCESSFUL_STATUS_CODE = 400;

export interface CommonBody {
  status: number,
  success: boolean
}

export interface DataBody extends CommonBody {
  data: object | string | null
}

export interface ErrorBody extends CommonBody {
  error: {
    name: string,
    description: string,
    message: string
  }
}

export class LambdaResponse {
  public statusCode: number;
  public headers: LambdaEventHeaders | undefined;
  public body: string;

  constructor(builder: LambdaResponseBuilder) {
    this.statusCode = builder.statusCode;

    if (Object.keys(builder.headers).length) {
      this.headers = builder.headers;
    }

    this.body = safeJsonStringify(builder.body);
  }
}

export class LambdaResponseBuilder {
  private _statusCode: number;
  private readonly _headers: LambdaEventHeaders;
  private readonly _body: CommonBody;

  constructor() {
    this._statusCode = HttpStatus.OK;
    this._headers = {};
    this._body = {
      success: true,
      status: this._statusCode
    };

    this.addHeader('Content-Type', 'application/json; charset=utf-8');
  }

  addHeader(key: string, value: LambdaEventHeaderValue): this {
    this._headers[key] = value;
    return this;
  }

  withStatusCode(statusCode: number): this {
    this._statusCode = statusCode;
    this._body.status = statusCode;
    return this;
  }

  withError(error: HttpError): this {
    (this._body as ErrorBody).error = {
      name: error.name,
      description: error.description,
      message: error.message
    };
    return this.withStatusCode(error.statusCode);
  }

  withData(data: object | string): this {
    (this._body as DataBody).data = data;
    return this;
  }

  build(): LambdaResponse {
    this.body.success = this.statusCode < FIRST_UNSUCCESSFUL_STATUS_CODE;

    if (!('data' in this.body) && !('error' in this.body)) {
      (this.body as DataBody).data = null;
    }

    return new LambdaResponse(this);
  }

  get statusCode() {
    return this._statusCode;
  }

  get headers() {
    return this._headers;
  }

  get body() {
    return this._body;
  }
}
