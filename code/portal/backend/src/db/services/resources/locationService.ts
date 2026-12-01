import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { LocationModel } from '@models/ResourceModel';
import { LocationUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'location';
const pluralName = 'locations';
const table = 'Location';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(LocationUpdateSchema).map((key) => {
  return optional(key);
}));

export const listLocations = createListResourceFunction<LocationModel>(pluralName, table);
export const createLocation = createCreateResourceFunction<LocationModel>(singularName, table);
export const updateLocationById = createUpdateResourceByIdFunction<LocationModel>(singularName, columnSet, table);
export const deleteLocationById = createDeleteResourceByIdFunction<LocationModel>(singularName, table);
