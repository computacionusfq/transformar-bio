import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'climate';
const pluralName = 'climates';
const responseSchema = 'ClimateResponseSchema';
const createSchema = 'ClimateCreateSchema';
const createResponseSchema = 'ClimateCreateResponseSchema';
const updateSchema = 'ClimateUpdateSchema';

export const listClimates = createListResourceData(singularName, pluralName, responseSchema);
export const createClimate = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateClimateById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteClimateById = createDeleteResourceById(singularName, pluralName, responseSchema);
