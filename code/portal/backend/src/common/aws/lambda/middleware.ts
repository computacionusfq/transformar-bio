import {
  GenericHttpRequestHandlerFunction,
  HttpRequestHandlerFunction, HttpRequestHandlerWithOptionalUserFunction,
  HttpRequestHandlerWithPagination,
  HttpRequestHandlerWithUserFunction
} from '@common/aws/lambda/types';
import { BodyRequiredError, ForbiddenRequestError, UnauthorizedRequestError } from '@common/aws/lambda/error';
import { findPartialUserBySub } from '@services/users/userService';
import { UserRole } from '@models/UserModel';
import { LambdaHttpRequest } from '@common/aws/lambda/httpWrapper';
import { GUEST_PRINCIPAL_ID } from '@common/constants/app';

// Middleware must return a HttpRequestHandlerFunction or derivative, this means the returning
// handler MUST be async or return a Promise, otherwise error handling will not work.
// If using middleware in composition, the outer middleware must return a HttpRequestHandlerFunction.

// No need to use this one if withUser is used.
export const withAuth = (handler: HttpRequestHandlerFunction): HttpRequestHandlerFunction => {
  return async (req) => {
    if (!req.sub) {
      throw new UnauthorizedRequestError();
    }

    return handler(req);
  };
};

export const withRequestBody = (handler: HttpRequestHandlerFunction): HttpRequestHandlerFunction => {
  return async (req) => {
    if (!req.body || Object.keys(req.body).length < 1) {
      throw new BodyRequiredError();
    }

    return handler(req);
  };
};

export const withUser = (handler: HttpRequestHandlerWithUserFunction): HttpRequestHandlerFunction => {
  return async (req) => {
    if (!req.sub) {
      throw new UnauthorizedRequestError();
    }

    const requestingUser = await findPartialUserBySub(req.sub);
    if (!requestingUser) {
      throw new UnauthorizedRequestError();
    }

    return handler({
      ...req,
      user: requestingUser
    });
  };
};

// This middleware should be used for routes that use the optionalAuthorizer.
export const withOptionalUser = (handler: HttpRequestHandlerWithOptionalUserFunction): HttpRequestHandlerFunction => {
  return async (req) => {
    const user = req.sub && req.sub !== GUEST_PRINCIPAL_ID ?
      await findPartialUserBySub(req.sub) :
      null;

    return handler({
      ...req,
      user
    });
  };
};

// This middleware must be composed with withUser() and should be called inside it.
export const withUserRole = (handler: HttpRequestHandlerWithUserFunction, roles: UserRole | UserRole[]): HttpRequestHandlerWithUserFunction => {
  return async (req) => {
    if (Array.isArray(roles)) {
      if (!roles.some((role) => req.user.role === role)) {
        throw new ForbiddenRequestError(`Insufficient permissions.`);
      }
    } else {
      if (req.user.role !== roles) {
        throw new ForbiddenRequestError(`Insufficient permissions.`);
      }
    }

    return handler(req);
  };
};

// This middleware should probably be composed last since the returning function is generic.
// The real handler function should have an explicit type on the request object, so it can differentiate
// between the multiple HttpRequestHandlerFunction types.
export const withPagination = <T extends LambdaHttpRequest>(handler: HttpRequestHandlerWithPagination<T>, limit: number): GenericHttpRequestHandlerFunction<T> => {
  return async (req) => {
    const pageParam = req.queryParams?.page ?? '';
    const page = Math.max(pageParam ? parseInt(pageParam, 10) : 1, 1);

    const start = (page - 1) * limit;

    return handler({
      ...req,
      pagination: {
        page,
        limit,
        start
      }
    });
  };
};
