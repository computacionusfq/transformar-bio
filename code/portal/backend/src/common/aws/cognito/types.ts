import { SupportedLocale } from '../translate';

export type PreSignUpUserAttributes = {
  preferred_username: string,
  email: string,
  given_name: string,
  family_name: string,
  locale: SupportedLocale,
  picture: string
}

export type PreSignUpUserExtras = {
  institution_name: string,
  institution_position: string,
  professional_affiliation: string,
  location_country: string,
  location_province: string,
  location_city: string
}
