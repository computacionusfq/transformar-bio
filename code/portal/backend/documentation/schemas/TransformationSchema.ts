import Joi from 'joi';
import {
  UserTransformationObjectModel,
  PublishedTransformationModel,
  AggregatedPublishedTransformationModel,
  PartialPublishedTransformationModel,
  AggregatedPartialPublishedTransformationModel,
  PublishedBasicInformationModel,
  PublishedTransformationProcessModel,
  PublishedScalabilityModel,
  PublishedSustainabilityModel,
  PublishedMarketModel,
  AggregatedUserTransformationObjectModel,
  TransformationMetadataModel,
  UserTransformationCrowdSourcingLikeModel,
  TransformationLikesModel,
  TransformationUserLikedModel
} from '@models/TransformationModel';
import { PartialUserSchema } from './UserSchema';
import { RegulationsFinalSchema, TransformationObjectSchema } from '@schemas/TransformationSchema';
import { VALID_STATUS, VALID_CROWD_SOURCING_LIKE_TYPES } from '@common/constants/transformations';
import { createSchemaWithPagination } from './other/PaginationSchema';

export {
  TransformationObjectFinalSchema,
  TransformationObjectSchema,
  TransformationMetadataUpdateSchema
} from '@db/schemas/TransformationSchema';

export const UserTransformationObjectSchema = Joi.object<UserTransformationObjectModel>({
  id_transformation: Joi.number().integer().required(),
  id_metadata: Joi.number().integer().required(),
  id_user: Joi.string().email().required(),
  created_at: Joi.string().isoDate().required(),
  transformation_obj: TransformationObjectSchema.required(),
  log_description: Joi.string().allow(null),
  status: Joi.string().allow(...VALID_STATUS).max(20).required()
});

export const TransformationMetadataSchema = Joi.object<TransformationMetadataModel>({
  picture: Joi.string().uri().max(256).trim().required()
});

export const AggregatedUserTransformationObjectSchema = Joi.object<AggregatedUserTransformationObjectModel>({
  id_transformation: Joi.number().integer().required(),
  created_at: Joi.string().isoDate().required(),
  transformation_obj: TransformationObjectSchema.required(),
  log_description: Joi.string().allow(null),
  status: Joi.string().allow(...VALID_STATUS).max(20).required(),
  author: PartialUserSchema.required(),
  metadata: TransformationMetadataSchema.required()
});

export const PaginatedAggregatedUserTransformationObjectSchema = createSchemaWithPagination(AggregatedUserTransformationObjectSchema);

const PublishedBasicInformationSchema = Joi.object<PublishedBasicInformationModel>({
  producing_species_name: Joi.string().required(),
  common_names: Joi.array().items(Joi.string()).required(),
  biomass_class: Joi.string().required(),
  organic_material_name: Joi.string().required(),
  brief_biomass_description: Joi.string().required(),
  current_uses_or_transformations: Joi.array().items(Joi.string()).required(),
  current_negative_impact: Joi.string().required(),
  source_type: Joi.string().required(),
  source_class: Joi.string().required(),
  source_sub_class: Joi.string().required(),
  trl_eu: Joi.string().required(),
  location: {
    name: Joi.string().required(),
    short_name: Joi.string().required()
  }
});
const PublishedTransformationProcessSchema = Joi.object<PublishedTransformationProcessModel>({
  brief_description: Joi.string().required(),
  developed_technologies: Joi.array().items(Joi.string()).required(),
  products_or_services: Joi.array().items(Joi.string()).required(),
  industrial_applications: Joi.array().items(Joi.string()).required(),
  associated_pollutants: Joi.array().items(Joi.string()).required(),
  patents_associated: Joi.string().required(),
  licenses_emitted: Joi.string().required(),
  free_access: Joi.string().required(),
  evidences: Joi.array().items(Joi.object({
    evidence_url: Joi.string().required(),
    url_description: Joi.string().required(),
    publishing_year: Joi.number().integer().positive().required()
  })).required()
});
const PublishedScalabilitySchema = Joi.object<PublishedScalabilityModel>({
  technical_scalability: Joi.string().required(),
  technical_scalability_challenges: Joi.string().required(),
  required_equipment: Joi.array().items(Joi.string()).allow(null),
  required_supplies: Joi.array().items(Joi.string()).allow(null),
  required_skills: Joi.array().items(Joi.string()).allow(null),
  min_value: Joi.number().integer().positive().allow(null),
  min_unit: Joi.string().allow(null),
  max_value: Joi.number().integer().positive().allow(null),
  max_unit: Joi.string().allow(null),
  logistical_scalability: Joi.string().required(),
  logistical_scalability_challenges: Joi.string().required(),
  economical_scalability: Joi.string().required(),
  economical_scalability_challenges: Joi.string().required(),
  geographical_location: Joi.object().unknown().allow(null),
  annual_availability: Joi.number().integer().positive().allow(null),
  climate: Joi.string().required()
});
const PublishedSustainabilitySchema = Joi.object<PublishedSustainabilityModel>({
  contributes_species_preservation: Joi.string().required(),
  contributes_circular_economy: Joi.string().required(),
  closes_productive_cycle_gap: Joi.boolean().required(),
  replaces_materials_fossil_origin: Joi.boolean().required(),
  reduces_greenhouse_effect_gasses: Joi.boolean().required(),
  sustainable_development_goals: Joi.array().items(Joi.string()).required()
});
const PublishedMarketSchema = Joi.object<PublishedMarketModel>({
  production_estimated_value: Joi.number().positive().allow(null),
  production_estimated_currency: Joi.object({
    name: Joi.string().allow(null),
    unit: Joi.string().allow(null)
  }).required(),
  production_estimated_unit: Joi.string().allow(null),
  market_analysis: Joi.string().allow(null),
  economical_estimated_value: Joi.number().positive().allow(null),
  economical_estimated_currency: Joi.object({
    name: Joi.string().allow(null),
    unit: Joi.string().allow(null)
  }).required(),
  economical_estimated_unit: Joi.string().allow(null),
  structure_costs_analysis: Joi.string().allow(null),
  referent_region_businesses: Joi.array().items(Joi.string()).allow(null),
  donors_financing_institutions: Joi.array().items(Joi.string()).allow(null)
});

const TransformationLikesSchema = Joi.object<TransformationLikesModel>(
  Object.fromEntries(VALID_CROWD_SOURCING_LIKE_TYPES.map((type) => {
    return [type, Joi.number().integer().positive().required()];
  }))
);
const TransformationUserLikedSchema = Joi.object<TransformationUserLikedModel>(
  Object.fromEntries(VALID_CROWD_SOURCING_LIKE_TYPES.map((type) => {
    return [type, Joi.boolean().required()];
  }))
);

export const AggregatedPublishedTransformationSchema = Joi.object<AggregatedPublishedTransformationModel>({
  transformation: Joi.object<PublishedTransformationModel>({
    id_transformation: Joi.number().integer().required(),
    id_language: Joi.number().integer().required(),
    status: Joi.string().allow(...VALID_STATUS).max(20).required(),
    created_at: Joi.string().isoDate().required(),
    original_language: Joi.boolean().required(),

    basic_information: PublishedBasicInformationSchema,
    transformation_process: PublishedTransformationProcessSchema,
    scalability: PublishedScalabilitySchema,
    sustainability: PublishedSustainabilitySchema,
    market: PublishedMarketSchema,
    regulations: RegulationsFinalSchema
  }),
  author: PartialUserSchema,
  likes: TransformationLikesSchema,
  user_liked: TransformationUserLikedSchema
});

export const AggregatedPartialPublishedTransformationSchema = Joi.object<AggregatedPartialPublishedTransformationModel>({
  transformation: Joi.object<PartialPublishedTransformationModel>({
    id_transformation: Joi.number().integer().required(),
    id_language: Joi.number().integer().required(),
    producing_species_name: Joi.string().max(256).trim(),
    brief_biomass_description: Joi.string().max(350).trim(),
    common_names: Joi.array().items(Joi.string().max(256).trim().required()).min(1),
    organic_material_name: Joi.string().max(256).trim(),
    picture: Joi.string().uri().max(256).trim().required(),
    created_at: Joi.string().isoDate().required()
  }),
  author: PartialUserSchema,
  likes: TransformationLikesSchema,
  user_liked: TransformationUserLikedSchema
});

export const PaginatedAggregatedPartialPublishedTransformationSchema = createSchemaWithPagination(AggregatedPartialPublishedTransformationSchema);

export const UserTransformationCrowdSourcingLikeSchema = Joi.object<UserTransformationCrowdSourcingLikeModel>({
  type: Joi.number().integer().required(),
  id_user: Joi.string().email().required(),
  id_transformation: Joi.number().integer().required(),
  created_at: Joi.string().isoDate().required()
});
