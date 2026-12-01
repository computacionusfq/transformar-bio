import db from '@common/aws/rds/rdsPostgresClient';
import tables from '../sql/tables.sql';
import initData from '../sql/init_data.sql';
import views from '../sql/views.sql';
import functions from '../sql/functions.sql';

export const firstTimeSetup = async (): Promise<void> => {
  return await db.tx(async (t) => {
    try {
      console.info('Creating schema...');
      await t.none(tables);
      console.info('Finished creating schema.');

      console.info('Populating with initial data...');
      await t.none(initData);
      console.info('Finished populating initial data.');

      console.info('Creating views...');
      await t.none(views);
      console.info('Finished creating views.');

      console.info('Creating functions...');
      await t.none(functions);
      console.info('Finished creating functions.');
    } catch (error) {
      console.error('Error in database initialization task.');
      throw error;
    }
  });
};
