export const stage = process.env.DEVELOPMENT_STAGE === 'testing' || process.env.DEVELOPMENT_STAGE === 'local' ?
  'testing' :
  `production`;

export const WEBSITE_URL = process.env.WEBSITE_URL as string;

export const GUEST_PRINCIPAL_ID = 'GUEST';
