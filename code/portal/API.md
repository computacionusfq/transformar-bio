# Contrato de la API del portal

> Generado por `scripts/repo/importar_portal.py` desde [`backend/serverless.yml`](backend/serverless.yml) y [`webapp/src/services/api/`](webapp/src/services/api/). No editar a mano.

API HTTP de Amazon API Gateway (v2), una función Lambda por ruta (Node.js, TypeScript). **Autorización:** *sesión* exige `Authorization: Bearer <token de Cognito>`; *opcional* admite además `Bearer GUEST` sin sesión (autorizador `optionalAuthorizer`); *pública*, ninguna. Las respuestas envuelven el contenido en `data`; los listados paginan con `?page=N` y devuelven `data.result` y `data.pagination.isLastPage`. La documentación de cada ruta, con sus esquemas, está en [`backend/documentation/`](backend/documentation/) y en [`docs/backend/`](docs/backend/).

## Rutas (70)

| Ruta | Método | Autorización | Función | Descripción | Usada por el frontend |
|---|---|---|---|---|---|
| `/admin/applications/curator` | GET | sesión | [`listCuratorApplications`](backend/src/handlers/admin/applications/curator/listCuratorApplications.ts) | List all curator applications. | `ApplicationService.getAllCuratorApplications` |
| `/admin/applications/curator/{id}` | GET | sesión | [`findCuratorApplicationById`](backend/src/handlers/admin/applications/curator/findCuratorApplicationById.ts) | Get a particular curator application by its ID. | `ApplicationService.getCuratorApplicationById` |
| `/admin/applications/curator/{id}/process` | POST | sesión | [`processCuratorApplicationById`](backend/src/handlers/admin/applications/curator/processCuratorApplicationById.ts) | Process a particular curator application by its ID. | `ApplicationService.processCuratorApplicationById` |
| `/admin/users/{username}` | PATCH | sesión | [`updateUser`](backend/src/handlers/admin/users/updateUser.ts) | Update another user. Requires ADMINISTRATOR role. | — |
| `/applications/curator` | GET | sesión | [`listCuratorApplicationsForUser`](backend/src/handlers/applications/curator/listCuratorApplicationsForUser.ts) | List all applications for the requesting user. | `ApplicationService.getAllCuratorApplicationsForUser` |
| `/applications/curator` | POST | sesión | [`createCuratorApplicationForUser`](backend/src/handlers/applications/curator/createCuratorApplicationForUser.ts) | Create a new application to become a curator. | `ApplicationService.postApplicationToBecomeCurator` |
| `/applications/curator/active` | GET | sesión | [`getActiveCuratorApplicationForUser`](backend/src/handlers/applications/curator/getActiveCuratorApplicationForUser.ts) | Get the active curator application for the requesting user. | `ApplicationService.getActiveCuratorApplicationForUser` |
| `/curations` | POST | sesión | [`createCurationForUser`](backend/src/handlers/curations/createCurationForUser.ts) | Create a curation for an unpublished transformation in AWAITING_CURATION state. | `CurationService.postCuration` |
| `/curations/ongoing` | GET | sesión | [`listOngoingCurForUser`](backend/src/handlers/curations/ongoing/listOngoingCurationsForUser.ts) | List ongoing curations for the requesting user. | `CurationService.listOngoingCurations` |
| `/curations/ongoing/{id}` | DELETE | sesión | [`deleteOngoingCurForUserById`](backend/src/handlers/curations/ongoing/deleteOngoingCurationForUserById.ts) | Delete a curation for an unpublished transformation in IN_CURATION state. | `CurationService.deleteOngoingCuration` |
| `/curations/ongoing/{id}` | PUT | sesión | [`updateOngoingCurForUserById`](backend/src/handlers/curations/ongoing/updateOngoingCurationForUserById.ts) | Update an ongoing curation for an unpublished transformation in IN_CURATION state. | `CurationService.putOngoingCuration` |
| `/curations/ongoing/{id}/commit` | POST | sesión | [`commitOngCurForUserById`](backend/src/handlers/curations/ongoing/commitOngoingCurationForUserById.ts) | Commit an ongoing curation for an unpublished transformation in IN_CURATION state. | `CurationService.commitOngoingCuration` |
| `/curations/{id}` | GET | sesión | [`findCurationForUserById`](backend/src/handlers/curations/findCurationForUserById.ts) | Get a specific curation by its ID. | `CurationService.getCuration` |
| `/resources` | GET | sesión | [`listAllResources`](backend/src/handlers/resources/listAllResources.ts) | List all resources. | `ResourceService.getAllResources` |
| `/resources/climates` | GET | sesión | [`listClimates`](backend/src/handlers/resources/climates/listClimates.ts) | List all climate resources. | — |
| `/resources/climates` | POST | sesión | [`createClimate`](backend/src/handlers/resources/climates/createClimate.ts) | Create a new climate. | `ResourceService.postClimate` |
| `/resources/climates/{id}` | DELETE | sesión | [`deleteClimateById`](backend/src/handlers/resources/climates/deleteClimateById.ts) | Delete a climate by its ID. | — |
| `/resources/climates/{id}` | PATCH | sesión | [`updateClimateById`](backend/src/handlers/resources/climates/updateClimateById.ts) | Update a climate by its ID. | `ResourceService.updateClimateByID` |
| `/resources/currencies` | GET | sesión | [`listCurrencies`](backend/src/handlers/resources/currencies/listCurrencies.ts) | List all currency resources. | — |
| `/resources/currencies` | POST | sesión | [`createCurrency`](backend/src/handlers/resources/currencies/createCurrency.ts) | Create a new currency. | `ResourceService.postCurrency` |
| `/resources/currencies/{id}` | DELETE | sesión | [`deleteCurrencyById`](backend/src/handlers/resources/currencies/deleteCurrencyById.ts) | Delete a currency by its ID. | — |
| `/resources/currencies/{id}` | PATCH | sesión | [`updateCurrencyById`](backend/src/handlers/resources/currencies/updateCurrencyById.ts) | Update a currency by its ID. | `ResourceService.updateCurrencyByID` |
| `/resources/languages` | GET | sesión | [`listLanguages`](backend/src/handlers/resources/languages/listLanguages.ts) | List all language resources. | `ResourceService.getAllLanguages` |
| `/resources/languages/{shortName}` | GET | sesión | [`findLanguageByShortName`](backend/src/handlers/resources/languages/findLanguageByShortName.ts) | Get a language by its short name. | — |
| `/resources/locations` | GET | sesión | [`listLocations`](backend/src/handlers/resources/locations/listLocations.ts) | List all location resources. | — |
| `/resources/locations` | POST | sesión | [`createLocation`](backend/src/handlers/resources/locations/createLocation.ts) | Create a new location. | `ResourceService.postLocation` |
| `/resources/locations/{id}` | DELETE | sesión | [`deleteLocationById`](backend/src/handlers/resources/locations/deleteLocationById.ts) | Delete a location by its ID. | — |
| `/resources/locations/{id}` | PATCH | sesión | [`updateLocationById`](backend/src/handlers/resources/locations/updateLocationById.ts) | Update a location by its ID. | `ResourceService.updateLocationByID` |
| `/resources/source-classes` | GET | sesión | [`listSourceClasses`](backend/src/handlers/resources/source-classes/listSourceClasses.ts) | List all source class resources. | — |
| `/resources/source-classes` | POST | sesión | [`createSourceClass`](backend/src/handlers/resources/source-classes/createSourceClass.ts) | Create a new source class. | `ResourceService.postSourceClass` |
| `/resources/source-classes/{id}` | DELETE | sesión | [`deleteSourceClassById`](backend/src/handlers/resources/source-classes/deleteSourceClassById.ts) | Delete a source class by its ID. | — |
| `/resources/source-classes/{id}` | PATCH | sesión | [`updateSourceClassById`](backend/src/handlers/resources/source-classes/updateSourceClassById.ts) | Update a source class by its ID. | `ResourceService.updateSourceClassByID` |
| `/resources/source-sub-classes` | GET | sesión | [`listSourceSubClasses`](backend/src/handlers/resources/source-sub-classes/listSourceSubClasses.ts) | List all source sub class resources. | — |
| `/resources/source-sub-classes` | POST | sesión | [`createSourceSubClass`](backend/src/handlers/resources/source-sub-classes/createSourceSubClass.ts) | Create a new source sub class. | `ResourceService.postSourceSubClass` |
| `/resources/source-sub-classes/{id}` | DELETE | sesión | [`deleteSourceSubClassById`](backend/src/handlers/resources/source-sub-classes/deleteSourceSubClassById.ts) | Delete a source sub class by its ID. | — |
| `/resources/source-sub-classes/{id}` | PATCH | sesión | [`updateSourceSubClassById`](backend/src/handlers/resources/source-sub-classes/updateSourceSubClassById.ts) | Update a source sub class by its ID. | `ResourceService.updateSourceSubClassByID` |
| `/resources/source-types` | GET | sesión | [`listSourceTypes`](backend/src/handlers/resources/source-types/listSourceTypes.ts) | List all source type resources. | — |
| `/resources/source-types` | POST | sesión | [`createSourceType`](backend/src/handlers/resources/source-types/createSourceType.ts) | Create a new source type. | — |
| `/resources/source-types/{id}` | DELETE | sesión | [`deleteSourceTypeById`](backend/src/handlers/resources/source-types/deleteSourceTypeById.ts) | Delete a source type by its ID. | — |
| `/resources/source-types/{id}` | PATCH | sesión | [`updateSourceTypeById`](backend/src/handlers/resources/source-types/updateSourceTypeById.ts) | Update a source type by its ID. | `ResourceService.updateSourceTypeByID` |
| `/resources/sustainable-development-goals` | GET | sesión | [`listSusDevGoals`](backend/src/handlers/resources/sustainable-development-goals/listSustainableDevelopmentGoal.ts) | List all sustainable development goal resources. | — |
| `/resources/sustainable-development-goals` | POST | sesión | [`createSusDevGoal`](backend/src/handlers/resources/sustainable-development-goals/createSustainableDevelopmentGoal.ts) | Create a new sustainable development goal. | `ResourceService.postSustainableDevelopmentGoal` |
| `/resources/sustainable-development-goals/{id}` | DELETE | sesión | [`deleteSusDevGoalById`](backend/src/handlers/resources/sustainable-development-goals/deleteSustainableDevelopmentGoalById.ts) | Delete a sustainable development goal by its ID. | — |
| `/resources/sustainable-development-goals/{id}` | PATCH | sesión | [`updateSusDevGoalById`](backend/src/handlers/resources/sustainable-development-goals/updateSustainableDevelopmentGoalById.ts) | Update a sustainable development goal by its ID. | `ResourceService.updateSustainableDevelopmentGoalByID` |
| `/resources/trl-eu` | GET | sesión | [`listTRLEU`](backend/src/handlers/resources/trl-eu/listTRLEU.ts) | List all TRL-EU resources. | — |
| `/resources/trl-eu` | POST | sesión | [`createTRLEU`](backend/src/handlers/resources/trl-eu/createTRLEU.ts) | Create a new TRL-EU. | `ResourceService.postTRL` |
| `/resources/trl-eu/{id}` | DELETE | sesión | [`deleteTRLEUById`](backend/src/handlers/resources/trl-eu/deleteTRLEUById.ts) | Delete a TRL-EU by its ID. | — |
| `/resources/trl-eu/{id}` | PATCH | sesión | [`updateTRLEUById`](backend/src/handlers/resources/trl-eu/updateTRLEUById.ts) | Update a TRL-EU by its ID. | `ResourceService.updateTRLByID` |
| `/transformations` | POST | sesión | [`createTransformation`](backend/src/handlers/transformations/createTransformation.ts) | Create a new transformation for the requesting user. | `TransformationService.postUnpublishedTransformation` |
| `/transformations/awaiting-curation` | GET | sesión | [`listAwaitingCurationTransformations`](backend/src/handlers/transformations/awaitingCuration/listAwaitingCurationTransformations.ts) | List all unpublished transformations in AWAITING_CURATION state. | `TransformationService.getAllUnpublishedTransformationsAwaitingCuration` |
| `/transformations/awaiting-curation/{id}` | GET | sesión | [`findTransformationAwCurById`](backend/src/handlers/transformations/awaitingCuration/findTransformationAwaitingCurationById.ts) | Get a particular transformation in need of curation. | `TransformationService.getTransformationAwaitingCurationById` |
| `/transformations/published` | GET | opcional | [`listPublishedTransformations`](backend/src/handlers/transformations/published/listPublishedTransformations.ts) | List published transformations. | `TransformationService.listPublishedTransformations` |
| `/transformations/published/search` | GET | opcional | [`searchPublishedTransformations`](backend/src/handlers/transformations/published/searchPublishedTransformations.ts) | Search published transformations. | `TransformationService.searchPublishedTransformations` |
| `/transformations/published/{id}` | GET | opcional | [`findPubTransformationById`](backend/src/handlers/transformations/published/findPublishedTransformationById.ts) | Get a particular published transformation. | `TransformationService.getPublishedTransformation` |
| `/transformations/published/{id}/like` | DELETE | sesión | [`unlikePublishedTransformationById`](backend/src/handlers/transformations/published/unlikePublishedTransformationById.ts) | Unlike a published transformation by its ID. | `TransformationService.unlikePublishedTransformation` |
| `/transformations/published/{id}/like` | POST | sesión | [`likePublishedTransformationById`](backend/src/handlers/transformations/published/likePublishedTransformationById.ts) | Like a published transformation by its ID. | `TransformationService.likePublishedTransformation` |
| `/transformations/unpublished` | GET | sesión | [`listUnpublishedTransformationsForUser`](backend/src/handlers/transformations/unpublished/listUnpublishedTransformationsForUser.ts) | List all unpublished transformations for user. | `TransformationService.getAllUnpublishedTransformations` |
| `/transformations/unpublished/{id}` | DELETE | sesión | [`deleteUnpublishedTransformationForUserById`](backend/src/handlers/transformations/unpublished/deleteUnpublishedTransformationForUserById.ts) | Delete an unpublished transformation for user by id. | `TransformationService.deleteUnpublishedTransformation` |
| `/transformations/unpublished/{id}` | GET | sesión | [`findUnpublishedTransformationForUserById`](backend/src/handlers/transformations/unpublished/findUnpublishedTransformationForUserById.ts) | Get an unpublished transformation for user by id. | `TransformationService.getUnpublishedTransformationById` |
| `/transformations/unpublished/{id}` | PATCH | sesión | [`updateUnpublishedTransformationForUserById`](backend/src/handlers/transformations/unpublished/updateUnpublishedTransformationForUserById.ts) | Update an unpublished transformation for user by id. | `TransformationService.patchUnpublishedTransformation` |
| `/transformations/unpublished/{id}/curations` | GET | sesión | [`findCurationForTransformationById`](backend/src/handlers/transformations/unpublished/findCurationForTransformationById.ts) | Find a curation for a user's tranformation by its ID. | `TransformationService.getCurationsForUnpublishedTransformationById` |
| `/transformations/unpublished/{id}/metadata` | PATCH | sesión | [`updateUnpubTransMetadataForUserById`](backend/src/handlers/transformations/unpublished/metadata/updateUnpublishedTransformationMetadataForUserById.ts) | Update the metadata of an unpublished transformation for user by id. | `TransformationService.patchUnpublishedTransformationMetadataByID` |
| `/transformations/unpublished/{id}/request-curation` | POST | sesión | [`requestCurationForTransformationForUserById`](backend/src/handlers/transformations/unpublished/requestCurationForTransformationForUserById.ts) | Request curation for an unpublished transformation for user by id. | `TransformationService.postRequestCuration` |
| `/users` | GET | pública | [`listUsers`](backend/src/handlers/users/listUsers.ts) | List all users. | — |
| `/users/me` | GET | sesión | [`getCurrentUser`](backend/src/handlers/users/getCurrentUser.ts) | Get the current user. | `UserService.getCurrentUser` |
| `/users/me` | PATCH | sesión | [`updateCurrentUser`](backend/src/handlers/users/updateCurrentUser.ts) | Update the current user. | `UserService.patchCurrentUser` |
| `/users/{username}` | GET | pública | [`findUserByUsername`](backend/src/handlers/users/findUserByUsername.ts) | Get a user by its username. | `UserService.getUser` |
| `/users/{username}/curations/published` | GET | opcional | [`listPubCurTransByUser`](backend/src/handlers/users/curations/listPublishedCuratedTransformationsByUser.ts) | List all published transformations curated by a user by their username. | — |
| `/users/{username}/full` | GET | opcional | [`findFullUserByUsername`](backend/src/handlers/users/findFullUserByUsername.ts) | Get a full user by its username. | `UserService.getFullUser` |
| `/users/{username}/transformations/published` | GET | opcional | [`listPubTransByUser`](backend/src/handlers/users/transformations/listPublishedTransformationsByUser.ts) | List all published transformations authored by a user by their username. | — |

## Funciones sin ruta HTTP (10)

| Función | Tipo | Descripción |
|---|---|---|
| [`optionalAuthorizer`](backend/src/handlers/_auth/optionalAuthorizer.ts) | autorizador de la API | Lambda authorizer that allows unauthenticated requests. |
| [`firstTimeSetup`](backend/src/handlers/firstTimeSetup.ts) | despliegue | Lambda function triggered by Stack changes/deployments |
| [`manGetOngoingCuration`](backend/src/functions/_manuallyInvoked/curations/getOngoingCuration.ts) | invocación manual | Manually invoked lambda for getting an ongoing curation. |
| [`manPublishTransformationAwCur`](backend/src/functions/_manuallyInvoked/transformations/publishTransformationAwaitingCuration.ts) | invocación manual | Manually invoked lambda for publishing a transformation awaiting curation. |
| [`manGetNotifCurators`](backend/src/functions/_manuallyInvoked/users/getNotifiableCuratorsWithTransformationCount.ts) | invocación manual | Manually invoked lambda for getting a notifiable curator emails and transformation count. |
| [`cronWeeklyNotifyCurators`](backend/src/handlers/_cron/users/weeklyNotifyCurators.ts) | programada: `cron(0 15 ? * TUE *)` | Notify curators of awaiting curation transformations weekly. |
| [`cronDailyCleanExpOngCur`](backend/src/handlers/_cron/curations/dailyCleanExpiredOngoingCurations.ts) | programada: `cron(0 9 ? * * *)` | Check for and delete expired ongoing curations daily. |
| [`authPreSignUp`](backend/src/handlers/_cognito/preSignUp.ts) | disparador de Cognito | Validate user data before creating it. |
| [`authPostConfirmation`](backend/src/handlers/_cognito/postConfirmation.ts) | disparador de Cognito | Create a user on RDS when signing up through Cognito. |
| [`authCustomMessage`](backend/src/handlers/_cognito/customMessage.ts) | disparador de Cognito | Send custom Cognito emails. |

## Llamadas del frontend sin ruta en el backend

El frontend las declara, pero el backend no define esa ruta: la llamada fallaría.

| Método y ruta | Función del frontend |
|---|---|
| POST `/resources/source-type` | `ResourceService.postSourceType` |
