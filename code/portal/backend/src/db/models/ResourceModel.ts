export type ClimateModel = {
  id: number,
  id_language: number,
  name: string
};

export type CurrencyModel = {
  id: number,
  id_language: number,
  name: string,
  unit: string
};

export type LocationModel = {
  id: number,
  id_language: number,
  name: string,
  short_name: string
};

export type SourceClassModel = {
  id: number,
  id_language: number,
  class: string
};

export type SourceSubClassModel = {
  id: number,
  id_language: number,
  sub_class: string
};

export type SourceTypeModel = {
  id: number,
  id_language: number,
  type: string
};

export type TechnologyReadinessLevelModel = {
  id: number,
  id_language: number,
  name: string
};

export type SustainableDevelopmentGoalModel = {
  id: number,
  id_language: number,
  goal: string
};

export type AllResourcesModel = {
  climates: ClimateModel[],
  currencies: CurrencyModel[],
  locations: LocationModel[],
  source_classes: SourceClassModel[],
  source_sub_classes: SourceSubClassModel[],
  source_types: SourceTypeModel[],
  trl_eu: TechnologyReadinessLevelModel[],
  sustainable_development_goals: SustainableDevelopmentGoalModel[]
};

export type LanguageModel = {
  id_language: number,
  name: string,
  short_name: string,
  default: boolean
};
