import { PreSignUpTriggerEvent } from 'aws-lambda/trigger/cognito-user-pool-trigger';
import { PreSignUpUserAttributes, PreSignUpUserExtras } from '@common/aws/cognito/types';
import { PreSignUpUserAttributesSchema, PreSignUpUserExtrasSchema } from '@common/aws/cognito/schemas';
import { UserModel } from '@models/UserModel';
import { validate } from '@common/utils/schema';
import { createUser } from '@services/users/userService';

const buildUser = (sub: string, attributes: PreSignUpUserAttributes, extras: PreSignUpUserExtras): Partial<UserModel> => {
  return {
    sub,
    role: 'CONTRIBUTOR',
    email_verified: false,
    created_at: new Date().toISOString(),

    username: attributes.preferred_username,
    email: attributes.email,
    given_name: attributes.given_name,
    family_name: attributes.family_name,
    locale: attributes.locale,
    picture: attributes.picture,

    ...extras
  };
};

const handler = async (event: PreSignUpTriggerEvent) => {
  const sub = event.userName;
  console.info(`Received SignUp request for ${sub}`);

  const attributes = event.request.userAttributes as PreSignUpUserAttributes;
  const extras = event.request.validationData as PreSignUpUserExtras;

  const validatedAttributes = validate(attributes, PreSignUpUserAttributesSchema);
  const validatedExtras = validate(extras, PreSignUpUserExtrasSchema);
  const { preferred_username: username } = validatedAttributes;

  console.info(`SignUp request for ${username} is valid.`);

  await createUser(buildUser(sub, validatedAttributes, validatedExtras));

  console.info(`Created user for ${username}.`);
};

export default handler;
