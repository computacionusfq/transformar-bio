import { USER_ROLES } from '@common/constants/user';
import { SupportedLocale } from '@common/aws/translate';
import { AggregatedPartialPublishedTransformationModel } from '@models/TransformationModel';

export type UserRole = typeof USER_ROLES[number];

export type PartialUserModel = {
  username: string,
  given_name: string,
  family_name: string,
  email: string,
  picture: string,
  bio: string | null,
  sub: string,
  role: UserRole,
  socials_linkedin: string | null
}

export type PublicUserModel = {
  email: string,
  username: string,
  given_name: string,
  family_name: string,
  role: UserRole,
  picture: string,
  created_at: Date | string,

  institution_name: string,
  institution_position: string,
  professional_affiliation: string,
  location_country: string,
  location_province: string,
  location_city: string,

  phone: string | null,
  socials_website: string | null,
  socials_facebook: string | null,
  socials_instagram: string | null,
  socials_twitter: string | null,
  socials_linkedin: string | null,
  bio: string | null
}

export type UserModel = PublicUserModel & {
  sub: string,
  locale: SupportedLocale,
  email_verified: boolean,
  email_notifications_enabled: boolean
}

export type FullPublicUser = {
  user: PublicUserModel,
  transformations: AggregatedPartialPublishedTransformationModel[],
  curations: AggregatedPartialPublishedTransformationModel[]
}
