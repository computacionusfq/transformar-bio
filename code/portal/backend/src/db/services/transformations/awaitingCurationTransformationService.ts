/* eslint-disable max-statements */
import { ITask } from 'pg-promise';
import db from '@common/aws/rds/rdsPostgresClient';
import {
  TransformationCurationModel,
  TransformationObjectModel,
  TransformationStatus,
  AggregatedUserTransformationObjectModel, UserTransformationObjectModel
} from '@models/TransformationModel';
import { ForEachLocale, SupportedLocale } from '@common/aws/translate';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';
import { LanguageModel } from '@models/ResourceModel';

// TODO: This should probably support some sort of search, if basic at least.
export const listAwaitingCurationTransformations = async (paginationRequest: PaginationRequest): Promise<WithPagination<AggregatedUserTransformationObjectModel[]>> => {
  console.info('Listing all transformations awaiting curation...');

  try {
    return await db.task(async (t) => {
      const status: TransformationStatus = 'AWAITING_CURATION';

      const countQuery = 'SELECT count(*) as total FROM "UserTransformationOBJ" WHERE status = $1';
      const count = await t.one(countQuery, [status]);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const query = 'SELECT result FROM "AggregatedUserTransformationOBJ" WHERE status = $1 ORDER BY created_at DESC OFFSET $2 LIMIT $3';
      const transformations = await t.manyOrNone(query, [status, pagination.currentIndex, paginationRequest.limit]);

      return {
        result: transformations ? transformations.map(({ result }) => result) : [],
        pagination
      };
    });
  } catch (error) {
    console.error('Error listing all transformations awaiting curation.');
    throw error;
  }
};

export const findTransformationAwaitingCurationById = async (id: string): Promise<AggregatedUserTransformationObjectModel | null> => {
  console.info(`Finding transformation awaiting curation ${id}...`);

  const query = 'SELECT result FROM "AggregatedUserTransformationOBJ" WHERE id_transformation = $1 AND status = $2';
  const status: TransformationStatus = 'AWAITING_CURATION';
  try {
    const transformation = await db.oneOrNone(query, [id, status]);
    return transformation ? transformation.result : null;
  } catch (error) {
    console.error(`Error finding transformation awaiting curation ${id}.`);
    throw error;
  }
};

export const curateTransformationNoPublish = async (options: {
  transformationId: string,
  curatorEmail: string,
  curation: Omit<TransformationCurationModel, 'created_at' | 'id_transformation' | 'id_curator'>
}): Promise<TransformationCurationModel> => {
  const { transformationId, curatorEmail, curation } = options;

  if (curation.publish) {
    throw new Error('Calling wrong service method for non publish curation.');
  }

  console.info(`Committing no publish curation for transformation ${transformationId} by ${curatorEmail}`);

  try {
    return await db.tx(async (t) => {
      const curationCommitQuery = 'UPDATE "TransformationOBJCuration" SET committed = TRUE WHERE id = $1 RETURNING *';
      const committedCuration = await t.one<TransformationCurationModel>(curationCommitQuery, [curation.id]);

      const status: TransformationStatus = 'CHANGES_REQUESTED';
      const updateTransformationQuery = 'UPDATE "UserTransformationOBJ" SET status = $1 WHERE id_transformation = $2';
      await t.none(updateTransformationQuery, [status, transformationId]);

      return committedCuration;
    });
  } catch (error) {
    console.error(`Error creating no publish curation for transformation ${transformationId} by ${curatorEmail}`);
    throw error;
  }
};

const insertTransformationNormalized = async (t: ITask<unknown>, options: {
  transformationId: string,
  languageId: string | number,
  transformation: TransformationObjectModel,
  isOriginalLanguage: boolean
}) => {
  const { transformationId, transformation, languageId, isOriginalLanguage } = options;

  const transformationLanguageQuery = 'INSERT INTO "TransformationLanguage"($1:name) VALUES($1:csv)';
  await t.none(transformationLanguageQuery, [{
    id_transformation: transformationId,
    id_language: languageId,
    original: isOriginalLanguage
  }]);

  const sectionedTransformation = {
    BasicInformation: transformation.basic_information,
    // TransformationProcess will be inserted later.
    Scalability: transformation.scalability,
    // Sustainability will be inserted later.
    Market: transformation.market,
    Regulations: transformation.regulations
  };

  for (const [table, sectionData] of Object.entries(sectionedTransformation)) {
    const sectionIsEmpty = Object.keys(sectionData ?? {}).length < 1; // Some tables could be empty and still be valid.

    if (sectionIsEmpty) {
      const sectionQuery = `INSERT INTO "${table}"(id_transformation, id_language) VALUES($1, $2)`; // Table is not user generated, it is safe to interpolate the string.
      await t.none(sectionQuery, [transformationId, languageId]);
    } else {
      const sectionQuery = `INSERT INTO "${table}"(id_transformation, id_language, $3:name) VALUES($1, $2, $3:csv)`; // Table is not user generated, it is safe to interpolate the string.
      await t.none(sectionQuery, [transformationId, languageId, sectionData]);
    }
  }

  const { evidences, ...transformationProcess } = transformation.transformation_process!;

  const transformationProcessQuery = 'INSERT INTO "TransformationProcess"(id_transformation, id_language, $3:name) VALUES($1, $2, $3:csv) RETURNING id';
  const insertedTransformationProcess = await t.one(transformationProcessQuery, [transformationId, languageId, transformationProcess]);

  for (const evidence of evidences) {
    const evidenceQuery = 'INSERT INTO "DocumentaryEvidence"(id_transformation_process, $2:name) VALUES($1, $2:csv)';
    await t.none(evidenceQuery, [insertedTransformationProcess.id, evidence]);
  }

  const { id_sustainable_development_goals, ...sustainability } = transformation.sustainability!;

  const sustainabilityQuery = 'INSERT INTO "Sustainability"(id_transformation, id_language, $3:name) VALUES($1, $2, $3:csv) RETURNING id';
  const insertedSustainability = await t.one(sustainabilityQuery, [transformationId, languageId, sustainability]);

  for (const sustainableDevelopmentGoal of id_sustainable_development_goals) {
    const junctionSustainabilityQuery = 'INSERT INTO "SustainabilityDevelopmentGoal"(id_sustainability, id_sustainable_development_goal, id_language) VALUES($1, $2, $3)';
    await t.none(junctionSustainabilityQuery, [insertedSustainability.id, sustainableDevelopmentGoal, languageId]);
  }
};

export const curateTransformationPublish = async (options: {
  transformationId: string,
  curatorEmail: string,
  curation: Omit<TransformationCurationModel, 'created_at' | 'id_transformation' | 'id_curator'>,
  translatedTransformations: ForEachLocale<TransformationObjectModel>
  sourceLang: SupportedLocale
}): Promise<TransformationCurationModel> => {
  const { transformationId, curatorEmail, curation, translatedTransformations, sourceLang } = options;

  if (!curation.publish) {
    throw new Error('Calling wrong service method for publish curation.');
  }

  console.info(`Committing publish curation for transformation ${transformationId} by ${curatorEmail}`);

  try {
    return await db.tx(async (t) => {
      const curationCommitQuery = 'UPDATE "TransformationOBJCuration" SET committed = TRUE WHERE id = $1 RETURNING *';
      const committedCuration = await t.one<TransformationCurationModel>(curationCommitQuery, [curation.id]);

      const status: TransformationStatus = 'PUBLISHED';
      const updateTransformationQuery = 'UPDATE "UserTransformationOBJ" SET status = $1 WHERE id_transformation = $2 RETURNING *';
      const userTransformation = await t.one<UserTransformationObjectModel>(updateTransformationQuery, [status, transformationId]);

      const transformationQuery = 'INSERT INTO "Transformation"($1:name) VALUES($1:csv)';
      await t.none(transformationQuery, [{
        id_transformation: transformationId,
        id_metadata: userTransformation.id_metadata,
        status,
        created_at: userTransformation.created_at
      }]);

      const userTransformationQuery = 'INSERT INTO "UserTransformation"($1:name) VALUES($1:csv)';
      await t.none(userTransformationQuery, [{
        id_user: userTransformation.id_user,
        id_transformation: transformationId
      }]);

      const languagesQuery = 'SELECT * FROM "Language"';
      const languages = await t.many<LanguageModel>(languagesQuery);

      for (const [locale, transformation] of Object.entries(translatedTransformations)) {
        const languageId = languages.find(({ short_name }) => short_name === locale)!.id_language;
        const isOriginalLanguage = sourceLang === locale;

        await insertTransformationNormalized(t, { transformationId, transformation, languageId, isOriginalLanguage });
      }

      return committedCuration;
    });
  } catch (error) {
    console.error(`Error creating no publish curation for transformation ${transformationId} by ${curatorEmail}`);
    throw error;
  }
};
