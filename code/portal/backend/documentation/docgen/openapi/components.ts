import Joi from 'joi';
import Felicity from 'felicity';
import convertSchema from 'joi-to-json';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { schemaRef } from './refs';
import { SchemaName } from '../../types';

export const APPLICATION_JSON = 'application/json';

export const SECURITY_JWT_NAME = 'bearer_token';
export const SECURITY_JWT_SCHEME = {
  name: 'JWT Access Token',
  description: 'An access token granted by the server on user login.',
  in: 'header',
  type: 'http',
  scheme: 'Bearer',
  bearerFormat: 'JWT'
};
export const SECURITY_OPTIONAL_JWT_NAME = 'optional_bearer_token';
export const SECURITY_OPTIONAL_JWT_SCHEME = {
  name: 'Optional JWT Access Token',
  description: 'Use your access token or pass in `GUEST` as a token.',
  in: 'header',
  type: 'http',
  scheme: 'Bearer',
  bearerFormat: 'JWT'
};

// Removes forbidden keys from schema.
const deepCleanJsonSchema = (jsonSchema: Record<string, object>) => {
  if (!jsonSchema) {
    return;
  }

  Object.keys(jsonSchema).forEach((key) => {
    if (typeof jsonSchema[key] === 'object') {
      if ('not' in jsonSchema[key]) {
        delete jsonSchema[key];
      } else {
        deepCleanJsonSchema(jsonSchema[key] as Record<string, object>);
      }
    }
  });
};

export const generateSchemaComponents = (Schemas: Record<SchemaName, Joi.Schema>) => {
  return Object.entries(Schemas).reduce((acc: object, [key, Schema]: [string, Joi.Schema]) => {
    const convertedSchema = convertSchema(Schema, 'open-api');
    deepCleanJsonSchema(convertedSchema);

    return {
      ...acc,
      [key]: convertedSchema
    };
  }, {});
};

export const generateRequestBodyDescription = (schemaName: string) => {
  return `Request body for ${schemaName}.`;
};

export const generateRequestBodyComponents = (Schemas: Record<SchemaName, Joi.Schema>) => {
  return Object.keys(Schemas).reduce((acc: object, schemaName: string) => {
    return {
      ...acc,
      [schemaName]: {
        description: generateRequestBodyDescription(schemaName),
        content: {
          [APPLICATION_JSON]: {
            schema: {
              $ref: schemaRef(schemaName)
            }
          }
        }
      }
    };
  }, {});
};

export const generateExampleComponents = (Schemas: Record<SchemaName, Joi.Schema>) => {
  return Object.entries(Schemas).reduce((acc: object, [key, Schema]: [string, Joi.Schema]) => {
    return {
      ...acc,
      [key]: JSON.parse(new LambdaResponseBuilder().withData(Felicity.example(Schema)).build().body),
      [`${key}-arr`]: JSON.parse(new LambdaResponseBuilder().withData([Felicity.example(Schema), Felicity.example(Schema), Felicity.example(Schema)]).build().body)
    };
  }, {});
};

export const generateComponents = (Schemas: Record<SchemaName, Joi.Schema>) => {
  return {
    schemas: generateSchemaComponents(Schemas),
    requestBodies: generateRequestBodyComponents(Schemas),
    examples: generateExampleComponents(Schemas),
    securitySchemes: {
      [SECURITY_JWT_NAME]: SECURITY_JWT_SCHEME,
      [SECURITY_OPTIONAL_JWT_NAME]: SECURITY_OPTIONAL_JWT_SCHEME
    }
  };
};
