import Joi from 'joi';
import {
  DocumentaryEvidenceModel,
  BasicInformationModel,
  TransformationProcessModel,
  ScalabilityModel,
  SustainabilityModel,
  MarketModel,
  RegulationsModel,
  TransformationObjectModel,
  TransformationMetadataModel
} from '@models/TransformationModel';
import { VALID_DOUBLE_BOOL_VALUES, VALID_TRIPLE_BOOL_VALUES } from '@common/constants/transformations';

export const DocumentaryEvidenceSchema = Joi.object<DocumentaryEvidenceModel>({
  id: Joi.number().integer().forbidden(),
  id_transformation_process: Joi.number().integer().forbidden(),
  evidence_url: Joi.string().uri().max(512),
  url_description: Joi.string().max(1024).trim(),
  publishing_year: Joi.number().integer().positive()
});

export const DocumentaryEvidenceFinalSchema = Joi.object<DocumentaryEvidenceModel>({
  id: Joi.number().integer().forbidden(),
  id_transformation_process: Joi.number().integer().forbidden(),
  evidence_url: Joi.string().uri().max(512).required(),
  url_description: Joi.string().max(1024).trim().required(),
  publishing_year: Joi.number().integer().positive().required()
});

export const BasicInformationSchema = Joi.object<BasicInformationModel>({
  id_source_type: Joi.number().integer(),
  id_source_class: Joi.number().integer(),
  id_source_sub_class: Joi.number().integer(),
  id_location: Joi.number().integer(),
  id_trl_eu: Joi.number().integer(),
  producing_species_name: Joi.string().max(256).trim(),
  common_names: Joi.array().items(Joi.string().max(256).trim().required()).min(1),
  biomass_class: Joi.string().max(3).trim(),
  organic_material_name: Joi.string().max(256).trim(),
  brief_biomass_description: Joi.string().max(350).trim(),
  current_uses_or_transformations: Joi.array().items(Joi.string().max(256).trim().required()),
  current_negative_impact: Joi.string().max(350).trim()
});

export const BasicInformationFinalSchema = Joi.object<BasicInformationModel>({
  id_source_type: Joi.number().integer().required(),
  id_source_class: Joi.number().integer().required(),
  id_source_sub_class: Joi.number().integer().required(),
  id_location: Joi.number().integer().required(),
  id_trl_eu: Joi.number().integer().required(),
  producing_species_name: Joi.string().max(256).trim().required(),
  common_names: Joi.array().items(Joi.string().max(256).trim().required()).min(1).required(),
  biomass_class: Joi.string().max(3).trim().required(),
  organic_material_name: Joi.string().max(256).trim().required(),
  brief_biomass_description: Joi.string().max(350).trim().required(),
  current_uses_or_transformations: Joi.array().items(Joi.string().max(256).trim().required()).required(),
  current_negative_impact: Joi.string().max(350).trim().required()
});

export const TransformationProcessSchema = Joi.object<TransformationProcessModel>({
  brief_description: Joi.string().max(350).trim(),
  developed_technologies: Joi.array().items(Joi.string().max(256).trim().required()),
  products_or_services: Joi.array().items(Joi.string().max(256).trim().required()),
  industrial_applications: Joi.array().items(Joi.string().max(256).trim().required()),
  associated_pollutants: Joi.array().items(Joi.string().max(256).trim().required()),
  patents_associated: Joi.string().allow(...VALID_TRIPLE_BOOL_VALUES).trim(),
  licenses_emitted: Joi.string().allow(...VALID_TRIPLE_BOOL_VALUES).trim(),
  free_access: Joi.string().allow(...VALID_TRIPLE_BOOL_VALUES).trim(),
  evidences: Joi.array().items(DocumentaryEvidenceSchema)
});

export const TransformationProcessFinalSchema = Joi.object<TransformationProcessModel>({
  brief_description: Joi.string().max(350).trim().required(),
  developed_technologies: Joi.array().items(Joi.string().max(256).trim().required()).required(),
  products_or_services: Joi.array().items(Joi.string().max(256).trim().required()).required(),
  industrial_applications: Joi.array().items(Joi.string().max(256).trim().required()).required(),
  associated_pollutants: Joi.array().items(Joi.string().max(256).trim().required()).required(),
  patents_associated: Joi.string().allow(...VALID_TRIPLE_BOOL_VALUES).trim().required(),
  licenses_emitted: Joi.string().allow(...VALID_TRIPLE_BOOL_VALUES).trim().required(),
  free_access: Joi.string().allow(...VALID_TRIPLE_BOOL_VALUES).trim().required(),
  evidences: Joi.array().items(DocumentaryEvidenceFinalSchema).required()
});

export const ScalabilitySchema = Joi.object<ScalabilityModel>({
  id_climate: Joi.number().integer(),
  technical_scalability: Joi.string().allow(...VALID_DOUBLE_BOOL_VALUES).trim(),
  technical_scalability_challenges: Joi.string().trim(),
  required_equipment: Joi.array().items(Joi.string().max(256).trim().required()),
  required_supplies: Joi.array().items(Joi.string().max(256).trim().required()),
  required_skills: Joi.array().items(Joi.string().max(256).trim().required()),
  min_value: Joi.number().positive().allow(0).allow(null),
  min_unit: Joi.string().max(128).trim(),
  max_value: Joi.number().positive().allow(0).allow(null),
  max_unit: Joi.string().max(128).trim(),
  logistical_scalability: Joi.string().allow(...VALID_DOUBLE_BOOL_VALUES).trim(),
  logistical_scalability_challenges: Joi.string().trim(),
  economical_scalability: Joi.string().allow(...VALID_DOUBLE_BOOL_VALUES).trim(),
  economical_scalability_challenges: Joi.string().trim(),
  geographical_location: Joi.object().unknown(true), // TODO: Might need to check the JSON structure for this.
  annual_availability: Joi.number().integer()
});

export const ScalabilityFinalSchema = Joi.object<ScalabilityModel>({
  id_climate: Joi.number().integer().required(),
  technical_scalability: Joi.string().allow(...VALID_DOUBLE_BOOL_VALUES).trim().required(),
  technical_scalability_challenges: Joi.string().trim().required(),
  required_equipment: Joi.array().items(Joi.string().max(256).trim().required()).default([]),
  required_supplies: Joi.array().items(Joi.string().max(256).trim().required()).default([]),
  required_skills: Joi.array().items(Joi.string().max(256).trim().required()).default([]),
  min_value: Joi.number().positive().allow(0).default(null),
  min_unit: Joi.string().max(128).trim().default(null),
  max_value: Joi.number().positive().allow(0).default(null),
  max_unit: Joi.string().max(128).trim().default(null),
  logistical_scalability: Joi.string().allow(...VALID_DOUBLE_BOOL_VALUES).trim().required(),
  logistical_scalability_challenges: Joi.string().trim().required(),
  economical_scalability: Joi.string().allow(...VALID_DOUBLE_BOOL_VALUES).trim().required(),
  economical_scalability_challenges: Joi.string().trim().required(),
  geographical_location: Joi.object().unknown(true).default(null), // TODO: Might need to check the JSON structure for this.
  annual_availability: Joi.number().integer().required()
});

export const SustainabilitySchema = Joi.object<SustainabilityModel>({
  id_sustainable_development_goals: Joi.array().items(Joi.number().integer().required()),
  contributes_species_preservation: Joi.string().max(1024).trim(),
  contributes_circular_economy: Joi.string().max(1024).trim(),
  closes_productive_cycle_gap: Joi.boolean(),
  replaces_materials_fossil_origin: Joi.boolean(),
  reduces_greenhouse_effect_gasses: Joi.boolean()
});

export const SustainabilityFinalSchema = Joi.object<SustainabilityModel>({
  id_sustainable_development_goals: Joi.array().items(Joi.number().integer().required()).default([]),
  contributes_species_preservation: Joi.string().max(1024).trim().required(),
  contributes_circular_economy: Joi.string().max(1024).trim().required(),
  closes_productive_cycle_gap: Joi.boolean().required(),
  replaces_materials_fossil_origin: Joi.boolean().required(),
  reduces_greenhouse_effect_gasses: Joi.boolean().required()
});

export const MarketSchema = Joi.object<MarketModel>({
  production_estimated_value: Joi.number(),
  production_estimated_currency: Joi.number().integer(),
  production_estimated_unit: Joi.string().max(128).trim(),
  market_analysis: Joi.string().trim(),
  economical_estimated_value: Joi.number(),
  economical_estimated_currency: Joi.number().integer(),
  economical_estimated_unit: Joi.string().max(128).trim(),
  structure_costs_analysis: Joi.string().trim(),
  referent_region_businesses: Joi.array().items(Joi.string().max(256).trim().required()),
  donors_financing_institutions: Joi.array().items(Joi.string().max(256).trim().required())
});

export const MarketFinalSchema = Joi.object<MarketModel>({
  production_estimated_value: Joi.number().default(null),
  production_estimated_currency: Joi.number().integer().default(null),
  production_estimated_unit: Joi.string().max(128).trim().default(''),
  market_analysis: Joi.string().trim().default(''),
  economical_estimated_value: Joi.number().default(null),
  economical_estimated_currency: Joi.number().integer().default(null),
  economical_estimated_unit: Joi.string().max(128).trim().default(''),
  structure_costs_analysis: Joi.string().trim().default(''),
  referent_region_businesses: Joi.array().items(Joi.string().max(256).trim().required()).default([]),
  donors_financing_institutions: Joi.array().items(Joi.string().max(256).trim().required()).default([])
});

export const RegulationsSchema = Joi.object<RegulationsModel>({
  indigenous_people_logistics: Joi.string().max(1024).trim(),
  permissions_access_resource: Joi.string().max(1024).trim(),
  regulations: Joi.string().max(1024).trim(),
  certifications: Joi.string().max(1024).trim(),
  quality_risks_standards: Joi.string().max(1024).trim(),
  waste_management: Joi.string().max(1024).trim()
});

export const RegulationsFinalSchema = Joi.object<RegulationsModel>({
  indigenous_people_logistics: Joi.string().max(1024).trim().default(''),
  permissions_access_resource: Joi.string().max(1024).trim().default(''),
  regulations: Joi.string().max(1024).trim().default(''),
  certifications: Joi.string().max(1024).trim().default(''),
  quality_risks_standards: Joi.string().max(1024).trim().default(''),
  waste_management: Joi.string().max(1024).trim().default('')
});

export const TransformationObjectSchema = Joi.object<TransformationObjectModel>({
  basic_information: BasicInformationSchema,
  transformation_process: TransformationProcessSchema,
  scalability: ScalabilitySchema,
  sustainability: SustainabilitySchema,
  market: MarketSchema,
  regulations: RegulationsSchema
});

export const TransformationObjectFinalSchema = Joi.object<TransformationObjectModel>({
  basic_information: BasicInformationFinalSchema.required(),
  transformation_process: TransformationProcessFinalSchema.required(),
  scalability: ScalabilityFinalSchema.required(),
  sustainability: SustainabilityFinalSchema.required(),
  market: MarketFinalSchema.required(),
  regulations: RegulationsFinalSchema.required()
});

export const TransformationMetadataUpdateSchema = Joi.object<TransformationMetadataModel>({
  picture: Joi.string().uri().max(256).trim()
});
