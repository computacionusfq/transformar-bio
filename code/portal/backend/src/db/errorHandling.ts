type QueryError = {
  code: string
}

const ALREADY_EXISTS_CODE = '23505';
export const isErrorAlreadyExists = (error: unknown): boolean => {
  return (error as QueryError).code === ALREADY_EXISTS_CODE;
};

const FOREIGN_KEY_CODE = '23503';
export const isErrorForeignKey = (error: unknown): boolean => {
  return (error as QueryError).code === FOREIGN_KEY_CODE;
};
