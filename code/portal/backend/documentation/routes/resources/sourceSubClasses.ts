import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'source-sub-class';
const pluralName = 'source-sub-classes';
const responseSchema = 'SourceSubClassResponseSchema';
const createSchema = 'SourceSubClassCreateSchema';
const createResponseSchema = 'SourceSubClassCreateResponseSchema';
const updateSchema = 'SourceSubClassUpdateSchema';

export const listSourceSubClasses = createListResourceData(singularName, pluralName, responseSchema);
export const createSourceSubClass = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateSourceSubClassById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteSourceSubClassById = createDeleteResourceById(singularName, pluralName, responseSchema);
