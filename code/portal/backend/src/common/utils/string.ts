import Joi from 'joi';

export const capitalize = (s: string): string => {
  return s.charAt(0).toUpperCase() + s.slice(1);
};

export const isUri = (s: string): boolean => {
  const validation = Joi.string().uri().validate(s, { convert: false });
  return !validation.error;
};
