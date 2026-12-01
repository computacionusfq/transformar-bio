import { ObjectSchema, Schema, ValidationOptions } from 'joi';

const defaultValidationOptions: ValidationOptions = {
  convert: true
};

export const validate = <T>(obj: T, schema: Schema, options: ValidationOptions = defaultValidationOptions): T => {
  const { error: validationError, value: validatedData } = schema.validate(obj, options);

  if (validationError) {
    throw validationError;
  }

  return validatedData;
};

export const getKeysFromSchema = (schema: ObjectSchema): string[] => {
  const description = schema.describe();
  if (description.type !== 'object') {
    return [];
  }

  return Object.keys(description.keys);
};
