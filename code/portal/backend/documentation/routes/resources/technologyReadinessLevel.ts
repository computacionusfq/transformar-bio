import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'trl-eu';
const pluralName = 'trl-eu';
const responseSchema = 'TechnologyReadinessLevelResponseSchema';
const createSchema = 'TechnologyReadinessLevelCreateSchema';
const createResponseSchema = 'TechnologyReadinessLevelCreateResponseSchema';
const updateSchema = 'TechnologyReadinessLevelUpdateSchema';

export const listTRLEU = createListResourceData(singularName, pluralName, responseSchema);
export const createTRLEU = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateTRLEUById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteTRLEUById = createDeleteResourceById(singularName, pluralName, responseSchema);
