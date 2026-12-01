import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { SourceClassModel } from '@models/ResourceModel';
import { SourceClassUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'source class';
const pluralName = 'source classes';
const table = 'SourceClass';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(SourceClassUpdateSchema).map((key) => {
  return optional(key);
}));

export const listSourceClasses = createListResourceFunction<SourceClassModel>(pluralName, table);
export const createSourceClass = createCreateResourceFunction<SourceClassModel>(singularName, table);
export const updateSourceClassById = createUpdateResourceByIdFunction<SourceClassModel>(singularName, columnSet, table);
export const deleteSourceClassById = createDeleteResourceByIdFunction<SourceClassModel>(singularName, table);
