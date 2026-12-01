/* eslint-disable max-params */
import HttpStatus from 'http-status-codes';
import { RouteData, SchemaName } from '../../types';
import {
  BodyRequiredError,
  ForbiddenRequestError,
  ModelValidationError,
  ResourceNotFoundError,
  UnauthorizedRequestError,
  BadRequestError
} from '@common/aws/lambda/error';

export const createListResourceData = (singularName: string, pluralName: string, responseSchema: SchemaName): RouteData => {
  return {
    path: `/resources/${pluralName}`,
    method: 'get',
    summary: `List all ${singularName} resources.`,
    description: `Get a full list of all ${singularName} resources available.`,
    throws: [
      new UnauthorizedRequestError(),
      new BadRequestError('')
    ],
    success: {
      code: HttpStatus.OK,
      schema: responseSchema,
      isArray: true
    },
    queryParams: [
      {
        name: 'lang',
        description: `The language short name of the ${singularName} to get.`,
        type: 'string',
        required: true,
        isArray: false
      }
    ],
    tokenRequired: true
  };
};

export const createCreateResourceData = (singularName: string, pluralName: string, createSchema: SchemaName, createResponseSchema: SchemaName): RouteData => {
  return {
    path: `/resources/${pluralName}`,
    method: 'post',
    summary: `Create a new ${singularName} resource.`,
    description: `Create a new ${singularName} resource. The calling user must be an administrator.`,
    throws: [
      new ForbiddenRequestError(''),
      new ModelValidationError(''),
      new UnauthorizedRequestError(),
      new BodyRequiredError()
    ],
    success: {
      code: HttpStatus.CREATED,
      schema: createResponseSchema
    },
    bodySchema: createSchema,
    tokenRequired: true
  };
};

export const createUpdateResourceById = (singularName: string, pluralName: string, updateSchema: SchemaName, responseSchema: SchemaName): RouteData => {
  return {
    path: `/resources/${pluralName}/{id}`,
    method: 'patch',
    summary: `Update the information of a particular ${singularName} by its ID.`,
    description: `Update the information of a particular ${singularName} by its ID specified in the path parameters. The calling user must be an administrator.`,
    throws: [
      new ResourceNotFoundError(''),
      new ForbiddenRequestError(''),
      new ModelValidationError(''),
      new UnauthorizedRequestError(),
      new BodyRequiredError(),
      new BadRequestError('')
    ],
    success: {
      code: HttpStatus.OK,
      schema: responseSchema
    },
    pathParams: [
      {
        name: 'id',
        description: `The ID of the ${singularName} to update.`,
        type: 'string'
      }
    ],
    queryParams: [
      {
        name: 'lang',
        description: `The language short name of the ${singularName} to get.`,
        type: 'string',
        required: true,
        isArray: false
      }
    ],
    bodySchema: updateSchema,
    tokenRequired: true
  };
};

export const createDeleteResourceById = (singularName: string, pluralName: string, responseSchema: SchemaName): RouteData => {
  return {
    path: `/resources/${pluralName}/{id}`,
    method: 'delete',
    summary: `Delete a particular ${singularName} by its ID.`,
    description: `Delete a particular ${singularName} by its ID specified in the path parameters. The calling user must be an administrator.`,
    throws: [
      new ForbiddenRequestError(''),
      new ResourceNotFoundError(''),
      new UnauthorizedRequestError()
    ],
    success: {
      code: HttpStatus.OK,
      schema: responseSchema,
      isArray: true
    },
    pathParams: [
      {
        name: 'id',
        description: `The ID of the ${singularName} to delete.`,
        type: 'string'
      }
    ],
    tokenRequired: true
  };
};
