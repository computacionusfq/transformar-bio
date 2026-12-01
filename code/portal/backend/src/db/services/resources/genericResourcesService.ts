/* eslint-disable max-statements */
import db, { pgp } from '@common/aws/rds/rdsPostgresClient';
import { ColumnSet } from 'pg-promise';
import { LanguageModel } from '@models/ResourceModel';
import { ForEachLocale } from '@common/aws/translate';
import { BadRequestError } from '@common/aws/lambda/error';

export const createListResourceFunction = <T extends object>(pluralName: string, table: string) => {
  return async (lang: string): Promise<T[]> => {
    console.info(`Listing all ${pluralName}...`);

    const query = `SELECT * FROM "${table}" WHERE id_language IN (SELECT id_language FROM "Language" WHERE short_name = $1)`;
    try {
      return await db.manyOrNone(query, [lang]);
    } catch (error) {
      console.error(`Error listing all ${pluralName}.`);
      throw error;
    }
  };
};

export const createCreateResourceFunction = <T extends object>(singularName: string, table: string) => {
  return async (model: ForEachLocale<T>): Promise<ForEachLocale<T>> => {
    console.info(`Creating ${singularName}...`);

    try {
      return await db.tx(async (t) => {
        const languageQuery = 'SELECT * FROM "Language"';
        const languages: LanguageModel[] = await t.manyOrNone(languageQuery);

        // Check that all translations are provided.
        const modelEntries = Object.entries(model);
        if (modelEntries.length !== languages.length) {
          const languageNames = languages.map((l) => l.short_name).join(', ');
          throw new BadRequestError(`To create a resource please include the translations for all languages: ${languageNames}`);
        }

        // Easy access for language object by short name or id.
        const languageMap = languages.reduce((obj, cur) => {
          obj[cur.short_name] = cur;
          obj[cur.id_language] = cur;
          return obj;
        }, {} as Record<string | number, LanguageModel>);

        const [firstModel, ...restOfModels]: (T & { id_language: number })[] = modelEntries.map(([key, model]) => {
          return {
            ...model,
            id_language: languageMap[key].id_language
          };
        });

        const query = `INSERT INTO "${table}"($1:name) VALUES($1:csv) RETURNING *`;

        // We insert one model first to get the ID it was inserted with.
        const firstModelLanguageShortName = languageMap[firstModel.id_language].short_name;
        const insertedModels = {
          [firstModelLanguageShortName]: await t.one(query, [firstModel])
        };
        const modelId = insertedModels[firstModelLanguageShortName].id;

        // Insert the rest of the translations.
        for (const model of restOfModels) {
          const modelLanguageShortName = languageMap[model.id_language].short_name;
          insertedModels[modelLanguageShortName] = await t.one(query, [{ ...model, id: modelId }]);
        }

        return insertedModels as ForEachLocale<T>;
      });
    } catch (error) {
      console.error(`Error creating ${singularName}.`);
      throw error;
    }
  };
};

export const createUpdateResourceByIdFunction = <T extends object>(singularName: string, columnSet: ColumnSet, table: string) => {
  return async (id: string, lang: string, model: T): Promise<T | null> => {
    console.info(`Updating ${singularName} ${id}...`);

    const query = `${pgp.helpers.update(model, columnSet, table)} WHERE id = $1 AND id_language IN (SELECT id_language FROM "Language" WHERE short_name = $2) RETURNING *`;
    try {
      return await db.oneOrNone(query, [id, lang]);
    } catch (error) {
      console.error(`Error updating ${singularName} ${id}.`);
      throw error;
    }
  };
};

export const createDeleteResourceByIdFunction = <T extends object>(singularName: string, table: string) => {
  return async (id: string): Promise<T[] | null> => {
    console.info(`Deleting ${singularName} ${id}...`);

    const query = `DELETE FROM "${table}" WHERE id = $1 RETURNING *`;
    try {
      return await db.manyOrNone(query, [id]);
    } catch (error) {
      console.error(`Error deleting ${singularName} ${id}.`);
      throw error;
    }
  };
};
