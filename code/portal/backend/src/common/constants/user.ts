export const USER_ROLES = ['ADMINISTRATOR', 'CONTRIBUTOR', 'EXPERT'] as const;
export const VALID_USERNAME_REGEX = /^[\w._-]*$/;
export const FORBIDDEN_USERNAMES = ['me'];

// See: https://en.wikipedia.org/wiki/E.164
export const PHONE_E164_REGEX = /^\+[1-9]\d{1,14}$/;

export const DEFAULT_LISTING_LIMIT = 10;
export const TRANSFORMATION_COUNT_IN_FULL_USER = 2;
