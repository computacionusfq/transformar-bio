import { MAX_CURATION_AGE_SECONDS } from '@common/constants/curations';
import { deleteExpiredOngoingCurations } from '@services/curations/ongoingCurationService';

const handler = async () => {
  console.info(`Will delete curations older than ${MAX_CURATION_AGE_SECONDS} seconds...`);

  const deletedCurations = await deleteExpiredOngoingCurations(MAX_CURATION_AGE_SECONDS);

  if (deletedCurations.length > 0) {
    const curationIdentifiers = deletedCurations.map((curation) => `${curation.id}:${curation.id_transformation}:${curation.id_curator}`);

    console.info('Deleted the following curations:\n Curation ID - Transformation ID - Curator Email\n\n');
    console.info(curationIdentifiers.join('\n'));
  } else {
    console.info(`No expired curations found, nothing has been removed.`);
  }

  return deletedCurations;
};

export default handler;
