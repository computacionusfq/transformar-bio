/* eslint-disable max-params */
import HttpStatus from 'http-status-codes';

export class HttpError extends Error {
  private readonly _statusCode: number;
  private readonly _description: string;

  constructor(name: string, statusCode: number, description: string, message: string) {
    super(message);
    this.name = name;
    this._description = description;
    this._statusCode = statusCode;
  }

  get statusCode() {
    return this._statusCode;
  }

  get description() {
    return this._description;
  }
}

export class InternalServerError extends HttpError {
  public static NAME = 'InternalServerError';

  constructor(message: string) {
    super(InternalServerError.NAME, HttpStatus.INTERNAL_SERVER_ERROR, 'Something unexpected happened when handling your request.', message);
  }
}

export class MalformedEventError extends HttpError {
  public static NAME = 'MalformedEventError';

  constructor(message: string) {
    super(MalformedEventError.NAME, HttpStatus.BAD_REQUEST, 'A malformed event from your request has been received by the server.', message);
  }
}

export class ResourceNotFoundError extends HttpError {
  public static NAME = 'ResourceNotFoundError';

  constructor(message: string) {
    super(ResourceNotFoundError.NAME, HttpStatus.NOT_FOUND, 'The requested resource was not found by the server.', message);
  }
}

export class UnauthorizedRequestError extends HttpError {
  public static NAME = 'UnauthorizedRequestError';

  constructor() {
    super(
      UnauthorizedRequestError.NAME,
      HttpStatus.UNAUTHORIZED,
      'A bearer token is required to access this endpoint.',
      'Please check that you have passed the correct bearer token inside the Authentication header.'
    );
  }
}

export class ModelValidationError extends HttpError {
  public static NAME = 'ModelValidationError';

  constructor(message: string) {
    super(ModelValidationError.NAME, HttpStatus.BAD_REQUEST, 'The data you have provided does not conform with the requirements.', message);
  }
}

export class ForbiddenRequestError extends HttpError {
  public static NAME = 'ForbiddenRequestError';

  constructor(message: string) {
    super(ForbiddenRequestError.NAME, HttpStatus.FORBIDDEN, 'You do not have access to this endpoint.', message);
  }
}

export class BodyRequiredError extends HttpError {
  public static NAME = 'BodyRequiredError';

  constructor() {
    super(
      BodyRequiredError.NAME,
      HttpStatus.BAD_REQUEST,
      'This endpoint requires that your request includes a JSON body.',
      'A JSON body is required.'
    );
  }
}

export class BadRequestError extends HttpError {
  public static NAME = 'BadRequestError';

  constructor(message: string) {
    super(BadRequestError.NAME, HttpStatus.BAD_REQUEST, 'The server could not understand your request.', message);
  }
}

export class NotAcceptableError extends HttpError {
  public static NAME = 'NotAcceptableError';

  constructor(message: string) {
    super(NotAcceptableError.NAME, HttpStatus.NOT_ACCEPTABLE, 'The server could not accept your request because of a server-side negotiation has failed.', message);
  }
}

export class HttpErrorFactory {
  public static get(name: string, message?: string): HttpError {
    switch (name) {
      case InternalServerError.NAME:
        return new InternalServerError(message!);

      case MalformedEventError.NAME:
        return new MalformedEventError(message!);

      case ResourceNotFoundError.NAME:
        return new ResourceNotFoundError(message!);

      case UnauthorizedRequestError.NAME:
        return new UnauthorizedRequestError();

      case ModelValidationError.NAME:
        return new ModelValidationError(message!);

      case ForbiddenRequestError.NAME:
        return new ForbiddenRequestError(message!);

      case BodyRequiredError.NAME:
        return new BodyRequiredError();

      case BadRequestError.NAME:
        return new BadRequestError(message!);

      case NotAcceptableError.NAME:
        return new NotAcceptableError(message!);

      default:
        return new InternalServerError(message!);
    }
  }
}
