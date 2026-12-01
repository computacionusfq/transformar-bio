const FILES_RESOURCE_NAMES = [
  'climates',
  'currencies',
  'locations',
  'source_classes',
  'source_sub_classes',
  'source_types',
  'sustainable_development_goals',
  'trl_eu'
];

const API_RESOURCE_NAMES = FILES_RESOURCE_NAMES.reduce((acc, cur) => ({ ...acc, [cur]: cur.replace(/_/g, '-') }), {});

const DEFAULT_PAUSE = 500;

const RESOURCE_CSV_OBJECT_KEYS = {
  climates: 'name',
  source_classes: 'class',
  source_sub_classes: 'sub_class',
  source_types: 'type',
  sustainable_development_goals: 'goal',
  trl_eu: 'name',
}

module.exports = {
  FILES_RESOURCE_NAMES,
  API_RESOURCE_NAMES,
  DEFAULT_PAUSE,
  RESOURCE_CSV_OBJECT_KEYS
};
