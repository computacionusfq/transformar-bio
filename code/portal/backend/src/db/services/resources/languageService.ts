import db from '@common/aws/rds/rdsPostgresClient';
import { LanguageModel } from '@models/ResourceModel';

export const listLanguages = async (): Promise<LanguageModel[]> => {
  console.info('Listing all languages...');

  const query = 'SELECT * FROM "Language"';
  try {
    return await db.manyOrNone(query);
  } catch (error) {
    console.error('Error listing all languages.');
    throw error;
  }
};

export const findLanguageByShortName = async (shortName: string): Promise<LanguageModel | null> => {
  console.info(`Finding language ${shortName}...`);

  const query = 'SELECT * FROM "Language" WHERE short_name = $1';
  try {
    return await db.oneOrNone(query, [shortName]);
  } catch (error) {
    console.error(`Error finding language ${shortName}.`);
    throw error;
  }
};
