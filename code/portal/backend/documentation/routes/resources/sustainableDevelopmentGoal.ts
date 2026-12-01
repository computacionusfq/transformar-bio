import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'sustainable-development-goal';
const pluralName = 'sustainable-development-goals';
const responseSchema = 'SustainableDevelopmentGoalResponseSchema';
const createSchema = 'SustainableDevelopmentGoalCreateSchema';
const createResponseSchema = 'SustainableDevelopmentGoalCreateResponseSchema';
const updateSchema = 'SustainableDevelopmentGoalUpdateSchema';

export const listSustainableDevelopmentGoal = createListResourceData(singularName, pluralName, responseSchema);
export const createSustainableDevelopmentGoal = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateSustainableDevelopmentGoalById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteSustainableDevelopmentGoalById = createDeleteResourceById(singularName, pluralName, responseSchema);
