import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { CurrencyModel } from '@models/ResourceModel';
import { CurrencyUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'currency';
const pluralName = 'currencies';
const table = 'Currency';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(CurrencyUpdateSchema).map((key) => {
  return optional(key);
}));

export const listCurrencies = createListResourceFunction<CurrencyModel>(pluralName, table);
export const createCurrency = createCreateResourceFunction<CurrencyModel>(singularName, table);
export const updateCurrencyById = createUpdateResourceByIdFunction<CurrencyModel>(singularName, columnSet, table);
export const deleteCurrencyById = createDeleteResourceByIdFunction<CurrencyModel>(singularName, table);
