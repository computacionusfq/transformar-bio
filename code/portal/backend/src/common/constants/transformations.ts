export const VALID_STATUS = ['DRAFT', 'AWAITING_CURATION', 'CHANGES_REQUESTED', 'IN_CURATION', 'PUBLISHED'] as const;
export const MODIFIABLE_STATUS = ['DRAFT', 'CHANGES_REQUESTED'] as const;

export const VALID_TRIPLE_BOOL_VALUES = ['yes', 'no', 'idk'] as const;
export const VALID_DOUBLE_BOOL_VALUES = ['yes', 'no'] as const;

export const TRANSFORMATION_NON_TRANSLATABLE_FIELDS = [
  'biomass_class',
  'patents_associated',
  'licenses_emitted',
  'free_access',
  'technical_scalability',
  'logistical_scalability',
  'economical_scalability',
  'min_unit',
  'max_unit',
  'production_estimated_unit',
  'economical_estimated_unit',
  'evidence_url'
];

export const DEFAULT_LISTING_LIMIT = 10;

export const getRandomTransformationPicture = () => {
  const num = Math.floor(Math.random() * 20) + 1; // Pictures go from 1.jpg to 20.jpg
  return `https://transformar.bio/static/img/transformations/${num}.jpg`;
};

export const VALID_CROWD_SOURCING_LIKE_TYPES = ['bookmark', 'technically_viable', 'economically_viable', 'environmentally_viable', 'socially_viable'] as const;
