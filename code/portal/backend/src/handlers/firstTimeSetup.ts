import firstTimeSetup from '@functions/firstTimeSetup';

export const handler = async () => {
  await firstTimeSetup();
  return 'Database first time setup completed.';
};
