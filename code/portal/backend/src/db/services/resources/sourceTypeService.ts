import { pgp } from '@common/aws/rds/rdsPostgresClient';
import {
  createListResourceFunction,
  createCreateResourceFunction,
  createUpdateResourceByIdFunction,
  createDeleteResourceByIdFunction
} from './genericResourcesService';
import { SourceTypeModel } from '@models/ResourceModel';
import { SourceTypeUpdateSchema } from '@schemas/ResourceSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const singularName = 'source type';
const pluralName = 'source types';
const table = 'SourceType';

const columnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(SourceTypeUpdateSchema).map((key) => {
  return optional(key);
}));

export const listSourceTypes = createListResourceFunction<SourceTypeModel>(pluralName, table);
export const createSourceType = createCreateResourceFunction<SourceTypeModel>(singularName, table);
export const updateSourceTypeById = createUpdateResourceByIdFunction<SourceTypeModel>(singularName, columnSet, table);
export const deleteSourceTypeById = createDeleteResourceByIdFunction<SourceTypeModel>(singularName, table);
