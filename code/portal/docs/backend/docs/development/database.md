# Database

Below you will find some information regarding the project's database structure.

## Entity Relationship Diagram

### Tables ERD

![Tables ERD](../assets/img/ERD_TABLES.png)

### Views ERD

![Views ERD](../assets/img/ERD_VIEWS.png)

## Tables

The following tables exist in the database.

### `User`

This table contains all the information related to a user in the platform. It contains profile information as well as some settings such as whether they should receive email notifications or not. This table contains both public and private information related to the user.

### `Language`

This table contains rows for each of the supported languages in the platform, which at the time of writing are English, Spanish, and Portuguese. These rows are used with foreign keys in other tables.

### `TransformationMetadata`

This table contains metadata for each transformation (such as the thumbnail image). Whenever a transformation is created (whether it is published or in draft) a row in this table is created.

### `Transformation`

This table contains the base information of published transformations. This table is populated whenever a transformation is normalized, translated and published.

### `TransformationLanguage`

This table contains information regarding what language is the transformation in. Since every transformation is translated to all languages, there is a row for each language for each transformation. This table also has information regarding the original language the transformation was written in.

### `UserTransformation`

This table represents a relationship between Transformation and User and it's used to determine transformation ownership.

### `UserTransformationOBJ`

This table contains JSON objects of the transformations for a user. Since transformation creation is a process that can take a long time for a user, progress saving is necessary. Given the nature of this creation process, the transformation information is saved as a JSON object in this table when the transformation is still in an unpublished state. Once it is published, it will be normalized with the transformation data in their respective tables. This table will still keep the JSON of the transformation even when published.

### `TransformationOBJCuration`

This table contains curations for any transformation that has been curated. Curations are the ones responsible of a transformation's publishing or changes requesting. This keeps track of the comments that a curator may leave to the transformation's author. When a curation is created a row is created here, however the existence of a row does not mean that the curation is done since its creation has a similar nature as the creation of a transformation, meaning that it can be done over a long period of time and thus supports progress saving. Curations are only "done" when their `committed` column is set to `true`.

### `Climate`

This is a catalog table that contains climate information that is used by transformations.

### `Currency`

This is a catalog table that contains currency information that is used by transformations.

### `Location`

This is a catalog table that contains location (countries) information that is used by transformations.

### `SourceClass`

This is a catalog table that contains source class information that is used by transformations.

### `SourceSubClass`

This is a catalog table that contains source sub class information that is used by transformations.

### `SourceType`

This is a catalog table that contains source type information that is used by transformations.

### `TechnologyReadinessLevel`

This is a catalog table that contains TRL information that is used by transformations.

### `SustainableDevelopmentGoal`

This is a catalog table that contains Sustainable Development Goals information that is used by transformations.

### `BasicInformation`

This table contains the basic information section for a given published transformation in each of the supported languages.

### `TransformationProcess`

This table contains the transformation process section for a given published transformation in each of the supported languages.

### `DocumentaryEvidence`

This table contains the documentary evidence sub section for a given transformation process row in each of the supported languages.

### `Scalability`

This table contains the scalability section for a given published transformation in each of the supported languages.

### `Sustainability`

This table contains the sustainability section for a given published transformation in each of the supported languages.

### `SustainabilityDevelopmentGoal`

This table contains the sustainability development goals sub section for a given sustainability row.

### `Market`

This table contains the market section for a given published transformation in each of the supported languages.

### `Regulations`

This table contains the regulations section for a given published transformation in each of the supported languages.

### `CuratorApplication`

This table contains application requests that users can create in order to become a curator. Administrator users are the ones that have access to accept or deny these requests. Users may only have one active application. An application is "active" if the `accepted` column is `NULL`.

### `CrowdSourcingLike`

This table contains predefined information of the types of likes a user can give to a transformation.

### `UserTransformationCrowdSourcingLike`

This table creates a relationship between a user, a transformation, and a crowd sourcing like. It keeps track of who likes what transformation (and what kind of like is give). A user can give any type of like to any transformation.

## Views

The following views exist in the database.

### `PublicUser`

This view returns publicly visible information for a user.

### `PartialUser`

This view returns a small version of a user object that is generally used in API authentication/authorization and to be aggregated to entities that need information of their author.

### `AggregatedBasicInformation`

This view returns a ready-to-go JSON object of the basic information section of a transformation with the catalog data aggregated in it.

### `AggregatedTransformationProcess`

This view returns a ready-to-go JSON object of the transformation process section of a transformation with the catalog data aggregated in it.

### `AggregatedScalability`

This view returns a ready-to-go JSON object of the scalability section of a transformation with the catalog data aggregated in it.

### `AggregatedSustainability`

This view returns a ready-to-go JSON object of the sustainability section of a transformation with the catalog data aggregated in it.

### `AggregatedMarket`

This view returns a ready-to-go JSON object of the market section of a transformation with the catalog data aggregated in it.

### `AggregatedRegulations`

This view returns a ready-to-go JSON object of the regulations section of a transformation with the catalog data aggregated in it.

### `PublishedTransformation`

This view returns a ready-to-go JSON object of a complete published transformation with the data of each section, with its metadata and other information.

### `PartialPublishedTransformation`

This view returns a reduced version of a published transformation. This is generally used in endpoints that need to return multiple published transformations (such as search, listing, etc...) in order to return a smaller payload with only the important information.

### `AggregatedPartialPublishedTransformation`

This view returns a JSON object with the reduced version of a published transformation with the reduced version of the user that authored that transformation.

### `AggregatedPublishedTransformationModel`

This view returns a JSON object with the complete version of a published transformation with the reduced version of the user that authored that transformation.

### `AggregatedUserTransformationOBJ`

This view returns a JSON object with the data of an unpublished transformation along its metadata with the reduced version of the user that authored that transformation.

### `AggregatedCuratorApplication`

This view returns a JSON object with the curator application data with the reduced version of the user that authored that application.

### `AggregatedCurationForUserTransformationOBJ`

This view returns a JSON object with a curation with its related transformation and the reduced version of the user that authored that transformation.

## Functions

The following functions exist in the database.

### `get_transformation_likes(INT) -> jsonb`

This function accepts a transformation ID as a parameter and returns a JSON object with the amount of likes that the given transformation has by type of like. Counts are initialized at 0.

### `get_transformation_user_liked(INT, VARCHAR(256)) -> jsonb`

This function accepts a transformation ID and the email of a user and returns a JSON object with boolean values of whether the given user has liked the given transformation by type of like. Likes are initialized as `false`.

### `delete_expired_ongoing_curations(INT) -> SETOF "TransformationOBJCuration"`

This function accepts the max age for curations in seconds as parameter and returns the rows of the `TransformationOBJCuration` for curations that are older than the given max age in seconds. This function **deletes** these rows from the `TransformationOBJCuration` table which means that this function **should be called inside of a transaction**.

## Full-Text Search

Currently, the API supports search for published transformations. Since transformations exist in multiple languages and across multiple tables and relations, full-text search is accomplished without a pre-existing index and instead is done on-request with a `simple` parser. This means that searching is *inefficient* currently, although it does not pose any sort of problem given the small quantity of rows that need to be searched.

## Up Next

* [Check out how you can deploy this application on AWS](../deployment/aws-deploy.md).
