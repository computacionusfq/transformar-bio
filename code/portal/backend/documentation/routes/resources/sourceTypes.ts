import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'source-type';
const pluralName = 'source-types';
const responseSchema = 'SourceTypeResponseSchema';
const createSchema = 'SourceTypeCreateSchema';
const createResponseSchema = 'SourceTypeCreateResponseSchema';
const updateSchema = 'SourceTypeUpdateSchema';

export const listSourceTypes = createListResourceData(singularName, pluralName, responseSchema);
export const createSourceType = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateSourceTypeById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteSourceTypeById = createDeleteResourceById(singularName, pluralName, responseSchema);
