import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { TechnologyReadinessLevelModel } from '@models/ResourceModel';
import { TechnologyReadinessLevelUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'trl-eu';
const pluralName = 'trl-eu';
const table = 'TechnologyReadinessLevel';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(TechnologyReadinessLevelUpdateSchema).map((key) => {
  return optional(key);
}));

export const listTRLEU = createListResourceFunction<TechnologyReadinessLevelModel>(pluralName, table);
export const createTRLEU = createCreateResourceFunction<TechnologyReadinessLevelModel>(singularName, table);
export const updateTRLEUById = createUpdateResourceByIdFunction<TechnologyReadinessLevelModel>(singularName, columnSet, table);
export const deleteTRLEUById = createDeleteResourceByIdFunction<TechnologyReadinessLevelModel>(singularName, table);
