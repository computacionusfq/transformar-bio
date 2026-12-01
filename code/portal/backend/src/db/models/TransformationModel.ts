import {
  VALID_STATUS,
  MODIFIABLE_STATUS,
  VALID_TRIPLE_BOOL_VALUES,
  VALID_DOUBLE_BOOL_VALUES,
  VALID_CROWD_SOURCING_LIKE_TYPES
} from '@common/constants/transformations';
import { PartialUserModel } from '@models/UserModel';

export type TransformationStatus = typeof VALID_STATUS[number];
export type TransformationModifiableStatus = typeof MODIFIABLE_STATUS[number];
export type TripleBoolValue = typeof VALID_TRIPLE_BOOL_VALUES[number];
export type DoubleBoolValue = typeof VALID_DOUBLE_BOOL_VALUES[number];
export type CrowdSourcingLikeType = typeof VALID_CROWD_SOURCING_LIKE_TYPES[number];

export type RequestingUserId = string | null;

export type TransformationMetadataModel = {
  picture: string
};

export type DocumentaryEvidenceModel = {
  id: number,
  id_transformation_process: number,
  evidence_url: string,
  url_description: string,
  publishing_year: number
};

export type BasicInformationModel = {
  id_source_type: number,
  id_source_class: number,
  id_source_sub_class: number,
  id_location: number,
  id_trl_eu: number,
  producing_species_name: string,
  common_names: string[],
  biomass_class: string,
  organic_material_name: string,
  brief_biomass_description: string,
  current_uses_or_transformations: string[],
  current_negative_impact: string
};

export type TransformationProcessModel = {
  brief_description: string,
  developed_technologies: string[],
  products_or_services: string[],
  industrial_applications: string[],
  associated_pollutants: string[],
  patents_associated: TripleBoolValue,
  licenses_emitted: TripleBoolValue,
  free_access: TripleBoolValue,
  evidences: DocumentaryEvidenceModel[]
};

export type ScalabilityModel = {
  id_climate: number,
  technical_scalability: DoubleBoolValue,
  technical_scalability_challenges: string,
  required_equipment: string[] | null,
  required_supplies: string[] | null,
  required_skills: string[] | null,
  min_value: number | null,
  min_unit: string | null,
  max_value: number | null,
  max_unit: string | null,
  logistical_scalability: DoubleBoolValue,
  logistical_scalability_challenges: string,
  economical_scalability: DoubleBoolValue,
  economical_scalability_challenges: string,
  geographical_location: object | null,
  annual_availability: number | null
};

export type SustainabilityModel = {
  id_sustainable_development_goals: number[],
  contributes_species_preservation: string,
  contributes_circular_economy: string,
  closes_productive_cycle_gap: boolean,
  replaces_materials_fossil_origin: boolean,
  reduces_greenhouse_effect_gasses: boolean
};

export type MarketModel = {
  production_estimated_value: number | null,
  production_estimated_currency: number | null,
  production_estimated_unit: string | null,
  market_analysis: string | null,
  economical_estimated_value: number | null,
  economical_estimated_currency: number | null,
  economical_estimated_unit: string | null,
  structure_costs_analysis: string | null,
  referent_region_businesses: string[] | null,
  donors_financing_institutions: string[] | null
};

export type RegulationsModel = {
  indigenous_people_logistics: string | null,
  permissions_access_resource: string | null,
  regulations: string | null,
  certifications: string | null,
  quality_risks_standards: string | null,
  waste_management: string | null
};

export type TransformationObjectModel = {
  basic_information?: BasicInformationModel,
  transformation_process?: TransformationProcessModel,
  scalability?: ScalabilityModel,
  sustainability?: SustainabilityModel,
  market?: MarketModel,
  regulations?: RegulationsModel
};

export type UserTransformationObjectModel = {
  id_transformation: number,
  id_metadata: number,
  id_user: string,
  created_at: Date | string,
  transformation_obj: TransformationObjectModel,
  log_description: string | null,
  status: TransformationStatus
};

export type AggregatedUserTransformationObjectModel = {
  id_transformation: number,
  created_at: Date | string,
  transformation_obj: TransformationObjectModel,
  log_description: string | null,
  status: TransformationStatus,
  author: PartialUserModel,
  metadata: TransformationMetadataModel
};

export type TransformationCurationModel = {
  id: number,
  id_transformation: number,
  id_curator: string,
  created_at: Date | string,
  comment_basic_information: string | null,
  comment_transformation_process: string | null,
  comment_scalability: string | null,
  comment_sustainability: string | null,
  comment_market: string | null,
  comment_regulations: string | null,
  publish: boolean | null,
  committed: boolean
};

export type PublishedBasicInformationModel = {
  producing_species_name: string,
  common_names: string[],
  biomass_class: string,
  organic_material_name: string,
  brief_biomass_description: string,
  current_uses_or_transformations: string[],
  current_negative_impact: string,
  source_type: string,
  source_class: string,
  source_sub_class: string,
  trl_eu: string,
  location: {
    name: string,
    short_name: string
  }
};

export type PublishedTransformationProcessModel = TransformationProcessModel & {
  evidences: Omit<DocumentaryEvidenceModel, 'id' | 'id_transformation_process'>[]
};

export type PublishedScalabilityModel = Omit<ScalabilityModel, 'id_climate'> & {
  climate: string
};

export type PublishedSustainabilityModel = Omit<SustainabilityModel, 'id_sustainable_development_goals'> & {
  sustainable_development_goals: string[]
};

export type PublishedMarketModel = MarketModel & {
  production_estimated_currency: {
    name: string | null,
    unit: string | null
  },
  economical_estimated_currency: {
    name: string | null,
    unit: string | null
  }
};

export type PublishedRegulationsModel = RegulationsModel;

export type PublishedTransformationModel = {
  id_transformation: number,
  id_language: number,
  status: TransformationStatus,
  created_at: Date | string,
  original_language: boolean,

  basic_information: PublishedBasicInformationModel,
  transformation_process: PublishedTransformationProcessModel,
  scalability: PublishedScalabilityModel,
  sustainability: PublishedSustainabilityModel,
  market: PublishedMarketModel,
  regulations: PublishedRegulationsModel,

  metadata: TransformationMetadataModel
};

export type TransformationLikesModel = {
  [k in CrowdSourcingLikeType]: number
};

export type TransformationUserLikedModel = {
  [k in CrowdSourcingLikeType]: boolean
};

// TODO: Return curator approver too.
export type AggregatedPublishedTransformationModel = {
  transformation: PublishedTransformationModel,
  author: PartialUserModel,
  likes: TransformationLikesModel,
  user_liked: TransformationUserLikedModel
};

export type PartialPublishedTransformationModel = {
  id_transformation: number,
  id_language: number,
  producing_species_name: string,
  brief_biomass_description: string,
  common_names: string[],
  organic_material_name: string,
  picture: string,
  created_at: Date | string
};

export type AggregatedPartialPublishedTransformationModel = {
  transformation: PartialPublishedTransformationModel,
  author: PartialUserModel,
  likes: TransformationLikesModel,
  user_liked: TransformationUserLikedModel
};

export type UserTransformationCrowdSourcingLikeModel = {
  type: number,
  id_user: string,
  id_transformation: number,
  created_at: Date | string
};

export type AggregatedCurationForUserTransformationOBJModel = {
  curation: TransformationCurationModel,
  transformation: AggregatedUserTransformationObjectModel
}
