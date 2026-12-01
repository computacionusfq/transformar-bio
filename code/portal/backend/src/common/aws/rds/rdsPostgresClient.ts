import pgPromise from 'pg-promise';

export const pgp = pgPromise({});

const connectionParams = {
  user: process.env.PG_USER,
  host: process.env.PG_HOST,
  database: process.env.PG_DB,
  password: process.env.PG_PASSWORD,
  port: parseInt(process.env.PG_PORT!, 10),
  max: 30
};

export default pgp(connectionParams);
