import Joi from 'joi';
import {
  ClimateModel,
  CurrencyModel,
  LocationModel,
  SourceClassModel,
  SourceSubClassModel,
  SourceTypeModel,
  TechnologyReadinessLevelModel,
  SustainableDevelopmentGoalModel
} from '@models/ResourceModel';
import { SUPPORTED_LOCALES } from '@common/aws/translate';

const resourceWithLanguages = <T>(Schema: Joi.ObjectSchema<T>): Joi.ObjectSchema<T> => {
  return Joi.object<T>(SUPPORTED_LOCALES.reduce((obj, cur) => {
    obj[cur] = Schema.required();
    return obj;
  }, {} as Record<string, Joi.Schema>));
};

export const ClimateSchema = Joi.object<ClimateModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(256).trim().required()
});
export const ClimateCreateSchema = resourceWithLanguages(ClimateSchema);

export const ClimateUpdateSchema = Joi.object<ClimateModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(256).trim()
});

export const CurrencySchema = Joi.object<CurrencyModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(256).trim().required(),
  unit: Joi.string().max(3).trim().required()
});
export const CurrencyCreateSchema = resourceWithLanguages(CurrencySchema);

export const CurrencyUpdateSchema = Joi.object<CurrencyModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(256).trim(),
  unit: Joi.string().max(3).trim()
});

export const LocationSchema = Joi.object<LocationModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(256).trim().required(),
  short_name: Joi.string().max(2).trim().required()
});
export const LocationCreateSchema = resourceWithLanguages(LocationSchema);

export const LocationUpdateSchema = Joi.object<LocationModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(256).trim(),
  short_name: Joi.string().max(2).trim()
});

export const SourceClassSchema = Joi.object<SourceClassModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  class: Joi.string().max(256).trim().required()
});
export const SourceClassCreateSchema = resourceWithLanguages(SourceClassSchema);

export const SourceClassUpdateSchema = Joi.object<SourceClassModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  class: Joi.string().max(256).trim()
});

export const SourceSubClassSchema = Joi.object<SourceSubClassModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  sub_class: Joi.string().max(256).trim().required()
});
export const SourceSubClassCreateSchema = resourceWithLanguages(SourceSubClassSchema);

export const SourceSubClassUpdateSchema = Joi.object<SourceSubClassModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  sub_class: Joi.string().max(256).trim()
});

export const SourceTypeSchema = Joi.object<SourceTypeModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  type: Joi.string().max(256).trim().required()
});
export const SourceTypeCreateSchema = resourceWithLanguages(SourceTypeSchema);

export const SourceTypeUpdateSchema = Joi.object<SourceTypeModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  type: Joi.string().max(256).trim()
});

export const TechnologyReadinessLevelSchema = Joi.object<TechnologyReadinessLevelModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(150).trim().required()
});
export const TechnologyReadinessLevelCreateSchema = resourceWithLanguages(TechnologyReadinessLevelSchema);

export const TechnologyReadinessLevelUpdateSchema = Joi.object<TechnologyReadinessLevelModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  name: Joi.string().max(150).trim()
});

export const SustainableDevelopmentGoalSchema = Joi.object<SustainableDevelopmentGoalModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  goal: Joi.string().max(150).trim().required()
});
export const SustainableDevelopmentGoalCreateSchema = resourceWithLanguages(SustainableDevelopmentGoalSchema);

export const SustainableDevelopmentGoalUpdateSchema = Joi.object<SustainableDevelopmentGoalModel>({
  id: Joi.number().integer().forbidden(),
  id_language: Joi.number().integer().forbidden(),
  goal: Joi.string().max(150).trim()
});
