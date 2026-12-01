import db from '@common/aws/rds/rdsPostgresClient';
import {
  CuratorApplicationModel,
  CuratorApplicationRequestModel,
  AggregatedCuratorApplicationModel
} from '@models/RoleApplicationModel';
import { UserRole } from '@models/UserModel';
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';

export const createCuratorApplicationForUser = async (email: string, application: CuratorApplicationRequestModel): Promise<CuratorApplicationModel> => {
  console.info(`Creating a curator application for ${email}...`);

  const aggregatedApplication: Partial<CuratorApplicationModel> = {
    ...application,
    id_applicant: email,
    created_at: new Date().toISOString(),
    accepted: null
  };

  const query = 'INSERT INTO "CuratorApplication"($1:name) VALUES($1:csv) RETURNING *';
  try {
    return await db.one(query, [aggregatedApplication]);
  } catch (error) {
    console.error(`Error creating a curator application for ${email}.`);
    throw error;
  }
};

export const listCuratorApplications = async (paginationRequest: PaginationRequest): Promise<WithPagination<AggregatedCuratorApplicationModel[]>> => {
  console.info('Listing all curator applications...');

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "CuratorApplication"';
      const count = await t.one(countQuery);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const applicationQuery = 'SELECT result FROM "AggregatedCuratorApplication" ORDER BY created_at DESC OFFSET $1 LIMIT $2';
      const applications = await t.manyOrNone(applicationQuery, [pagination.currentIndex, paginationRequest.limit]);

      return {
        result: applications.map(({ result }) => result),
        pagination
      };
    });
  } catch (error) {
    console.error('Error listing all curator applications...');
    throw error;
  }
};

export const listActiveCuratorApplications = async (paginationRequest: PaginationRequest): Promise<WithPagination<AggregatedCuratorApplicationModel[]>> => {
  console.info('Listing all active curator applications...');

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "CuratorApplication" WHERE accepted IS NULL';
      const count = await t.one(countQuery);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const applicationQuery = 'SELECT result FROM "AggregatedCuratorApplication" WHERE accepted IS NULL ORDER BY created_at DESC OFFSET $1 LIMIT $2';
      const applications = await t.manyOrNone(applicationQuery, [pagination.currentIndex, paginationRequest.limit]);

      return {
        result: applications.map(({ result }) => result),
        pagination
      };
    });
  } catch (error) {
    console.error('Error listing all active curator applications...');
    throw error;
  }
};

export const listCuratorApplicationsForUser = async (email: string, paginationRequest: PaginationRequest): Promise<WithPagination<CuratorApplicationModel[]>> => {
  console.info(`Listing all curator applications for ${email}...`);

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "CuratorApplication" WHERE id_applicant = $1';
      const count = await t.one(countQuery, [email]);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const query = 'SELECT * FROM "CuratorApplication" WHERE id_applicant = $1 ORDER BY created_at DESC OFFSET $2 LIMIT $3';
      return {
        result: await t.manyOrNone(query, [email, pagination.currentIndex, paginationRequest.limit]),
        pagination
      };
    });
  } catch (error) {
    console.error(`Error listing all curator applications for ${email}...`);
    throw error;
  }
};

export const getActiveCuratorApplicationForUser = async (email: string): Promise<CuratorApplicationModel | null> => {
  console.info(`Finding active curator application for ${email}...`);

  const query = 'SELECT * FROM "CuratorApplication" WHERE id_applicant = $1 AND accepted IS NULL';
  try {
    return await db.oneOrNone(query, [email]);
  } catch (error) {
    console.error(`Error finding active curator application for ${email}...`);
    throw error;
  }
};

export const findCuratorApplicationById = async (id: string): Promise<AggregatedCuratorApplicationModel | null> => {
  console.info(`Finding curator application ${id}...`);

  const query = 'SELECT * FROM "AggregatedCuratorApplication" WHERE id = $1';
  try {
    const application = await db.oneOrNone(query, [id]);
    return application?.result ?? null;
  } catch (error) {
    console.error(`Error finding curator application ${id}...`);
    throw error;
  }
};

export const processCuratorApplicationById = async (id: string, accept: boolean): Promise<AggregatedCuratorApplicationModel | null> => {
  console.info(`Processing curator application ${id}...`);

  try {
    return await db.tx(async (t) => {
      const applicationQuery = 'UPDATE "CuratorApplication" SET accepted = $1 WHERE id = $2 AND accepted IS NULL RETURNING *';
      const application = await t.oneOrNone(applicationQuery, [accept, id]);

      if (!application) {
        return null;
      }

      if (accept) {
        const applicantUpdateQuery = 'UPDATE "User" SET role = $1 WHERE email = $2';
        const role: UserRole = 'EXPERT';
        await t.none(applicantUpdateQuery, [role, application.id_applicant]);
      }

      const applicantQuery = 'SELECT * FROM "PartialUser" WHERE email = $1';
      application.applicant = await t.one(applicantQuery, [application.id_applicant]);

      return application;
    });
  } catch (error) {
    console.error(`Error processing curator application ${id}...`);
    throw error;
  }
};
