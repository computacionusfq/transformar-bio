import weeklyNotifyCurators from '@functions/_cron/weeklyNotifyCurators';

export const handler = async () => {
  await weeklyNotifyCurators();
  return 'Finalized weekly curator notification cronjob.';
};
