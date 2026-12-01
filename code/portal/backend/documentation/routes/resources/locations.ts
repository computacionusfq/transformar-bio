import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'location';
const pluralName = 'locations';
const responseSchema = 'LocationResponseSchema';
const createSchema = 'LocationCreateSchema';
const createResponseSchema = 'LocationCreateResponseSchema';
const updateSchema = 'LocationUpdateSchema';

export const listLocations = createListResourceData(singularName, pluralName, responseSchema);
export const createLocation = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateLocationById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteLocationById = createDeleteResourceById(singularName, pluralName, responseSchema);
