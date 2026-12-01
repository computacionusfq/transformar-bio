import pkg from '../package.json';
import { DocumentationMetadata, DocumentationInfo } from './types';

// Transformations
import createTransformation from './routes/transformations/createTransformation';

// Unpublished Transformations
import listUnpublishedTransformationsForUser from './routes/transformations/unpublished/listUnpublishedTransformationsForUser';
import findUnpublishedTransformationForUserById from './routes/transformations/unpublished/findUnpublishedTransformationForUserById';
import updateUnpublishedTransformationForUserById from './routes/transformations/unpublished/updateUnpublishedTransformationForUserById';
import updateTransformationMetadataForUserById from './routes/transformations/unpublished/metadata/updateTransformationMetadataForUserById';
import deleteUnpublishedTransformationForUserById from './routes/transformations/unpublished/deleteUnpublishedTransformationForUserById';
import requestCurationForTransformationForUserById from './routes/transformations/unpublished/requestCurationForTransformationForUserById';
import findCurationForTransformationById from './routes/transformations/unpublished/findCurationForTransformationById';

// Awaiting Curation Transformations
import listAwaitingCurationTransformations from './routes/transformations/awaitingCuration/listAwaitingCurationTransformations';
import findTransformationAwaitingCurationById from './routes/transformations/awaitingCuration/findTransformationAwaitingCurationById';

// Published Transformations
import findPublishedTransformationById from './routes/transformations/published/findPublishedTransformationById';
import listPublishedTransformations from './routes/transformations/published/listPublishedTransformations';
import searchPublishedTransformations from './routes/transformations/published/searchPublishedTransformations';

// Published Transformations CrowdSourcing
import likePublishedTransformationById from './routes/transformations/published/likePublishedTransformationById';
import unlikePublishedTransformationById from './routes/transformations/published/unlikePublishedTransformationById';

// Curations
import createCurationForUser from './routes/curations/createCurationForUser';
import findCurationForUserById from './routes/curations/findCurationForUserById';
import listOngoingCurationsForUser from './routes/curations/ongoing/listOngoingCurationsForUser';
import updateOngoingCurationForUserById from './routes/curations/ongoing/updateOngoingCurationForUserById';
import commitOngoingCurationForUserById from './routes/curations/ongoing/commitOngoingCurationForUserById';
import deleteOngoingCurationForUserById from './routes/curations/ongoing/deleteOngoingCurationForUserById';

// Users
import listUsers from './routes/users/listUsers';
import getCurrentUser from './routes/users/getCurrentUser';
import findUserByUsername from './routes/users/findUserByUsername';
import findFullUserByUsername from './routes/users/findFullUserByUsername';
import updateCurrentUser from './routes/users/updateCurrentUser';
import listPublishedTransformationsByUser from './routes/users/transformations/listPublishedTransformationsByUser';
import listPublishedCuratedTransformationsByUser from './routes/users/curations/listPublishedCuratedTransformationsByUser';

// Role Applications
import createCuratorApplicationForUser from './routes/applications/curator/createCuratorApplicationForUser';
import listCuratorApplicationsForUser from './routes/applications/curator/listCuratorApplicationsForUser';
import getActiveCuratorApplicationForUser from './routes/applications/curator/getActiveCuratorApplicationForUser';

// Resources
import listAllResources from './routes/resources/listAllResources';
import listLanguages from './routes/resources/languages/listLanguages';
import findLanguageByShortName from './routes/resources/languages/findLanguageByShortName';
import { listClimates, createClimate, updateClimateById, deleteClimateById } from './routes/resources/climates';
import { listCurrencies, createCurrency, updateCurrencyById, deleteCurrencyById } from './routes/resources/currencies';
import { listLocations, createLocation, updateLocationById, deleteLocationById } from './routes/resources/locations';
import { listSourceClasses, createSourceClass, updateSourceClassById, deleteSourceClassById } from './routes/resources/sourceClasses';
import { listSourceSubClasses, createSourceSubClass, updateSourceSubClassById, deleteSourceSubClassById } from './routes/resources/sourceSubClasses';
import { listSourceTypes, createSourceType, updateSourceTypeById, deleteSourceTypeById } from './routes/resources/sourceTypes';
import { listTRLEU, createTRLEU, updateTRLEUById, deleteTRLEUById } from './routes/resources/technologyReadinessLevel';
import { listSustainableDevelopmentGoal, createSustainableDevelopmentGoal, updateSustainableDevelopmentGoalById, deleteSustainableDevelopmentGoalById } from './routes/resources/sustainableDevelopmentGoal';

// User Management
import updateUser from './routes/admin/users/updateUser';

// Role Application Management
import listCuratorApplications from './routes/admin/applications/curator/listCuratorApplications';
import findCuratorApplicationById from './routes/admin/applications/curator/findCuratorApplicationById';
import processCuratorApplicationById from './routes/admin/applications/curator/processCuratorApplicationById';

const metadata: DocumentationMetadata = {
  openapi: '3.0.2',
  servers: [
    { url: 'https://$API_URL' }
  ]
};

const info: DocumentationInfo = {
  title: 'USFQ - BID / Biomass Portal API',
  description: `
# Introduction

This site contains the documentation of the available routes for the Biomass Portal API.
  `,
  version: pkg.version
};

const groups: Record<string, string[]> = {
  Transformations: ['Transformations', 'Unpublished Transformations', 'Awaiting Curation Transformations', 'Published Transformations', 'Published Transformations CrowdSourcing'],
  Curations: ['Curations', 'Ongoing Curations'],
  Users: ['Users', 'Role Applications'],
  Resources: ['Resources', 'Languages', 'Climates', 'Currencies', 'Locations', 'Source Classes', 'Source Sub Classes', 'Source Types', 'TRL-EU', 'Sustainable Development Goals'],
  Administrator: ['User Management', 'Role Application Management']
};

const documentationData = {
  metadata,
  info,
  groups,
  paths: {
    // Group: Transformations
    Transformations: {
      createTransformation
    },

    'Unpublished Transformations': {
      listUnpublishedTransformationsForUser,
      findUnpublishedTransformationForUserById,
      updateUnpublishedTransformationForUserById,
      updateTransformationMetadataForUserById,
      deleteUnpublishedTransformationForUserById,
      requestCurationForTransformationForUserById,
      findCurationForTransformationById
    },

    'Awaiting Curation Transformations': {
      listAwaitingCurationTransformations,
      findTransformationAwaitingCurationById
    },

    'Published Transformations': {
      findPublishedTransformationById,
      listPublishedTransformations,
      searchPublishedTransformations
    },

    'Published Transformations CrowdSourcing': {
      likePublishedTransformationById,
      unlikePublishedTransformationById
    },

    // Group: Curations
    Curations: {
      createCurationForUser,
      findCurationForUserById
    },

    'Ongoing Curations': {
      listOngoingCurationsForUser,
      updateOngoingCurationForUserById,
      commitOngoingCurationForUserById,
      deleteOngoingCurationForUserById
    },

    // Group: Users
    Users: {
      listUsers,
      getCurrentUser,
      findUserByUsername,
      findFullUserByUsername,
      updateCurrentUser,
      listPublishedTransformationsByUser,
      listPublishedCuratedTransformationsByUser
    },

    'Role Applications': {
      createCuratorApplicationForUser,
      listCuratorApplicationsForUser,
      getActiveCuratorApplicationForUser
    },

    // Group: Resources
    Resources: {
      listAllResources
    },

    Languages: {
      listLanguages,
      findLanguageByShortName
    },

    Climates: {
      listClimates,
      createClimate,
      updateClimateById,
      deleteClimateById
    },

    Currencies: {
      listCurrencies,
      createCurrency,
      updateCurrencyById,
      deleteCurrencyById
    },

    Locations: {
      listLocations,
      createLocation,
      updateLocationById,
      deleteLocationById
    },

    'Source Classes': {
      listSourceClasses,
      createSourceClass,
      updateSourceClassById,
      deleteSourceClassById
    },

    'Source Sub Classes': {
      listSourceSubClasses,
      createSourceSubClass,
      updateSourceSubClassById,
      deleteSourceSubClassById
    },

    'Source Types': {
      listSourceTypes,
      createSourceType,
      updateSourceTypeById,
      deleteSourceTypeById
    },

    'TRL-EU': {
      listTRLEU,
      createTRLEU,
      updateTRLEUById,
      deleteTRLEUById
    },

    'Sustainable Development Goals': {
      listSustainableDevelopmentGoal,
      createSustainableDevelopmentGoal,
      updateSustainableDevelopmentGoalById,
      deleteSustainableDevelopmentGoalById
    },

    // Group: Administrator
    'User Management': {
      updateUser
    },

    'Role Application Management': {
      listCuratorApplications,
      findCuratorApplicationById,
      processCuratorApplicationById
    }
  }
};

export default documentationData;
export type DocumentationData = typeof documentationData;
