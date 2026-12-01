import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { SourceSubClassModel } from '@models/ResourceModel';
import { SourceSubClassUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'source subclass';
const pluralName = 'source subclasses';
const table = 'SourceSubClass';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(SourceSubClassUpdateSchema).map((key) => {
  return optional(key);
}));

export const listSourceSubClasses = createListResourceFunction<SourceSubClassModel>(pluralName, table);
export const createSourceSubClass = createCreateResourceFunction<SourceSubClassModel>(singularName, table);
export const updateSourceSubClassById = createUpdateResourceByIdFunction<SourceSubClassModel>(singularName, columnSet, table);
export const deleteSourceSubClassById = createDeleteResourceByIdFunction<SourceSubClassModel>(singularName, table);
