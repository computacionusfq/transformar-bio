import Joi from 'joi';
import { getFullRequiredSchema } from '../utils/schema';
import { AllResourcesModel, LanguageModel } from '@models/ResourceModel';
import {
  ClimateSchema, ClimateCreateSchema,
  CurrencySchema, CurrencyCreateSchema,
  LocationSchema, LocationCreateSchema,
  SourceClassSchema, SourceClassCreateSchema,
  SourceSubClassSchema, SourceSubClassCreateSchema,
  SourceTypeSchema, SourceTypeCreateSchema,
  SustainableDevelopmentGoalSchema, SustainableDevelopmentGoalCreateSchema,
  TechnologyReadinessLevelSchema, TechnologyReadinessLevelCreateSchema
} from '@schemas/ResourceSchema';

export {
  ClimateCreateSchema, ClimateUpdateSchema,
  CurrencyCreateSchema, CurrencyUpdateSchema,
  LocationCreateSchema, LocationUpdateSchema,
  SourceClassCreateSchema, SourceClassUpdateSchema,
  SourceSubClassCreateSchema, SourceSubClassUpdateSchema,
  SourceTypeCreateSchema, SourceTypeUpdateSchema,
  SustainableDevelopmentGoalCreateSchema, SustainableDevelopmentGoalUpdateSchema,
  TechnologyReadinessLevelCreateSchema, TechnologyReadinessLevelUpdateSchema
} from '@db/schemas/ResourceSchema';

export const ClimateResponseSchema = getFullRequiredSchema(ClimateSchema);
export const CurrencyResponseSchema = getFullRequiredSchema(CurrencySchema);
export const LocationResponseSchema = getFullRequiredSchema(LocationSchema);
export const SourceClassResponseSchema = getFullRequiredSchema(SourceClassSchema);
export const SourceSubClassResponseSchema = getFullRequiredSchema(SourceSubClassSchema);
export const SourceTypeResponseSchema = getFullRequiredSchema(SourceTypeSchema);
export const SustainableDevelopmentGoalResponseSchema = getFullRequiredSchema(SustainableDevelopmentGoalSchema);
export const TechnologyReadinessLevelResponseSchema = getFullRequiredSchema(TechnologyReadinessLevelSchema);

export const ClimateCreateResponseSchema = getFullRequiredSchema(ClimateCreateSchema);
export const CurrencyCreateResponseSchema = getFullRequiredSchema(CurrencyCreateSchema);
export const LocationCreateResponseSchema = getFullRequiredSchema(LocationCreateSchema);
export const SourceClassCreateResponseSchema = getFullRequiredSchema(SourceClassCreateSchema);
export const SourceSubClassCreateResponseSchema = getFullRequiredSchema(SourceSubClassCreateSchema);
export const SourceTypeCreateResponseSchema = getFullRequiredSchema(SourceTypeCreateSchema);
export const SustainableDevelopmentGoalCreateResponseSchema = getFullRequiredSchema(SustainableDevelopmentGoalCreateSchema);
export const TechnologyReadinessLevelCreateResponseSchema = getFullRequiredSchema(TechnologyReadinessLevelCreateSchema);


export const LanguageSchema = Joi.object<LanguageModel>({
  id_language: Joi.number().integer().required(),
  name: Joi.string().max(40).trim().required(),
  short_name: Joi.string().max(2).trim().required(),
  default: Joi.boolean().required()
});

export const AllResourcesSchema = Joi.object<AllResourcesModel>({
  climates: Joi.array().items(ClimateResponseSchema),
  currencies: Joi.array().items(CurrencyResponseSchema),
  locations: Joi.array().items(LocationResponseSchema),
  source_classes: Joi.array().items(SourceClassResponseSchema),
  source_sub_classes: Joi.array().items(SourceSubClassResponseSchema),
  source_types: Joi.array().items(SourceTypeResponseSchema),
  trl_eu: Joi.array().items(TechnologyReadinessLevelResponseSchema),
  sustainable_development_goals: Joi.array().items(SustainableDevelopmentGoalResponseSchema)
});
