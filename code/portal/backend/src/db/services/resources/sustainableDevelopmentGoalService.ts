import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { SustainableDevelopmentGoalModel } from '@models/ResourceModel';
import { SustainableDevelopmentGoalUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'sustainable development goal';
const pluralName = 'sustainable development goals';
const table = 'SustainableDevelopmentGoal';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(SustainableDevelopmentGoalUpdateSchema).map((key) => {
  return optional(key);
}));

export const listSustainableDevelopmentGoal = createListResourceFunction<SustainableDevelopmentGoalModel>(pluralName, table);
export const createSustainableDevelopmentGoal = createCreateResourceFunction<SustainableDevelopmentGoalModel>(singularName, table);
export const updateSustainableDevelopmentGoalById = createUpdateResourceByIdFunction<SustainableDevelopmentGoalModel>(singularName, columnSet, table);
export const deleteSustainableDevelopmentGoalById = createDeleteResourceByIdFunction<SustainableDevelopmentGoalModel>(singularName, table);
