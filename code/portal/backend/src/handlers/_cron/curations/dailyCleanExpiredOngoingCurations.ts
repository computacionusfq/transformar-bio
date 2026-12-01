import dailyCleanExpiredOngoingCurations from '@functions/_cron/dailyCleanExpiredOngoingCurations';

export const handler = async () => {
  return await dailyCleanExpiredOngoingCurations();
};
