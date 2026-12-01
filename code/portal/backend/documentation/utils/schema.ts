import { Description, ObjectSchema } from 'joi';

const extractKeysFromDescription = (description: Description, keyPrefix = '', keys: string[] = []): string[] => {
  if (typeof description === 'object' && 'keys' in description) {
    keys.push(...Object.keys(description.keys).map((k) => (keyPrefix.length > 1 ? `${keyPrefix}.${k}` : k)));

    Object.keys(description.keys).forEach((key) => {
      if (typeof description.keys === 'object' && key in description.keys) {
        let newKeyPrefix = `${keyPrefix}.${key}`;
        if (newKeyPrefix.startsWith('.')) {
          newKeyPrefix = newKeyPrefix.slice(1);
        }
        extractKeysFromDescription(description.keys[key], newKeyPrefix, keys);
      }
    });
  }

  return keys;
};

export const getKeysDeepFromSchema = (schema: ObjectSchema): string[] => {
  const description = schema.describe();
  if (description.type !== 'object') {
    return [];
  }

  return extractKeysFromDescription(description);
};

export const getFullRequiredSchema = (schema: ObjectSchema): ObjectSchema => {
  return schema.fork(getKeysDeepFromSchema(schema), (s) => s.required());
};
