import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { ClimateModel } from '@models/ResourceModel';
import { ClimateUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'climate';
const pluralName = 'climates';
const table = 'Climate';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(ClimateUpdateSchema).map((key) => {
  return optional(key);
}));

export const listClimates = createListResourceFunction<ClimateModel>(pluralName, table);
export const createClimate = createCreateResourceFunction<ClimateModel>(singularName, table);
export const updateClimateById = createUpdateResourceByIdFunction<ClimateModel>(singularName, columnSet, table);
export const deleteClimateById = createDeleteResourceByIdFunction<ClimateModel>(singularName, table);
