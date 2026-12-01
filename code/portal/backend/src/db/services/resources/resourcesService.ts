import db from '@common/aws/rds/rdsPostgresClient';
import { AllResourcesModel } from '@models/ResourceModel';

export const listAllResources = async (lang: string): Promise<AllResourcesModel> => {
  const createQuery = (table: string) => {
    return `SELECT * FROM "${table}" WHERE id_language IN (SELECT id_language FROM "Language" WHERE short_name = $1)`;
  };

  return await db.task(async (t) => {
    return {
      climates: await t.manyOrNone(createQuery('Climate'), [lang]),
      currencies: await t.manyOrNone(createQuery('Currency'), [lang]),
      locations: await t.manyOrNone(createQuery('Location'), [lang]),
      source_classes: await t.manyOrNone(createQuery('SourceClass'), [lang]),
      source_sub_classes: await t.manyOrNone(createQuery('SourceSubClass'), [lang]),
      source_types: await t.manyOrNone(createQuery('SourceType'), [lang]),
      trl_eu: await t.manyOrNone(createQuery('TechnologyReadinessLevel'), [lang]),
      sustainable_development_goals: await t.manyOrNone(createQuery('SustainableDevelopmentGoal'), [lang])
    };
  });
};
