import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'source-class';
const pluralName = 'source-classes';
const responseSchema = 'SourceClassResponseSchema';
const createSchema = 'SourceClassCreateSchema';
const createResponseSchema = 'SourceClassCreateResponseSchema';
const updateSchema = 'SourceClassUpdateSchema';

export const listSourceClasses = createListResourceData(singularName, pluralName, responseSchema);
export const createSourceClass = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateSourceClassById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteSourceClassById = createDeleteResourceById(singularName, pluralName, responseSchema);
