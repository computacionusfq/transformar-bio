import {
  createListResourceData,
  createCreateResourceData,
  createUpdateResourceById,
  createDeleteResourceById
} from './_generic';

const singularName = 'currency';
const pluralName = 'currencies';
const responseSchema = 'CurrencyResponseSchema';
const createSchema = 'CurrencyCreateSchema';
const createResponseSchema = 'CurrencyCreateResponseSchema';
const updateSchema = 'CurrencyUpdateSchema';

export const listCurrencies = createListResourceData(singularName, pluralName, responseSchema);
export const createCurrency = createCreateResourceData(singularName, pluralName, createSchema, createResponseSchema);
export const updateCurrencyById = createUpdateResourceById(singularName, pluralName, updateSchema, responseSchema);
export const deleteCurrencyById = createDeleteResourceById(singularName, pluralName, responseSchema);
