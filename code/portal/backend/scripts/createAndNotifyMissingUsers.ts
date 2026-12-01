/* eslint-disable no-undefined */
import * as dotenv from 'dotenv';
dotenv.config({ path: '.env.scripts' });

import { CognitoIdentityServiceProvider } from 'aws-sdk';
import pgPromise = require('pg-promise');
import { PartialUserModel, UserModel } from '../src/db/models/UserModel';
import { SupportedLocale } from '../src/common/aws/translate';
import { applyTemplate } from '../src/common/aws/ses/templating';
import { sendEmail } from '../src/common/aws/ses';

const cognito = new CognitoIdentityServiceProvider({
  region: process.env.AWS_STACK_REGION!
});

const pgp = pgPromise({});
const db = pgp({
  user: process.env.PG_USER,
  host: process.env.PG_HOST,
  database: process.env.PG_DB,
  password: process.env.PG_PASSWORD,
  port: parseInt(process.env.PG_PORT!, 10),
  max: 30
});

const createLogger = (label: string) => (...args: unknown[]) => {
  console.log(`[${label}]:`, ...args);
};

interface CognitoUserAttributes {
  sub: string
  email_verified: string
  preferred_username: string
  locale: string
  given_name: string
  family_name: string
  email: string
  picture: string
}

interface CognitoUser {
  sub: string
  createdAt: Date
  emailVerified: boolean
  username: string
  locale: SupportedLocale
  givenName: string
  familyName: string
  email: string
  picture: string
}

const parseCognitoUser = (user: CognitoIdentityServiceProvider.UserType): CognitoUser => {
  const attributes = Object.fromEntries(user.Attributes!.map(({ Name, Value }) => {
    return [Name, Value!];
  })) as unknown as CognitoUserAttributes;

  return {
    sub: attributes.sub,
    createdAt: user.UserCreateDate!,
    emailVerified: attributes.email_verified === 'true',
    username: attributes.preferred_username,
    locale: attributes.locale as SupportedLocale,
    givenName: attributes.given_name,
    familyName: attributes.family_name,
    email: attributes.email,
    picture: attributes.picture
  };
};

const getAllCognitoUsers = async (): Promise<CognitoUser[]> => {
  const log = createLogger('Cognito.listUsers');
  let allUsers: CognitoIdentityServiceProvider.UserType[] = [];
  let paginationToken: string | undefined = undefined;

  log('Requesting users from cognito user pool.');

  do {
    const response: CognitoIdentityServiceProvider.ListUsersResponse = await cognito.listUsers({
      UserPoolId: process.env.COGNITO_POOL_ID!,
      PaginationToken: paginationToken
    }).promise();
    paginationToken = response.PaginationToken;

    log(`Received cognito response with: ${response.Users?.length ?? 0} users`);
    if (paginationToken) {
      log(`Next cognito request will use paginationToken: ${paginationToken}`);
    }

    if (response.Users) {
      allUsers = [...allUsers, ...response.Users];
    }
  } while (paginationToken);

  return allUsers.map((u) => parseCognitoUser(u));
};

const getAllDatabaseUsers = async (): Promise<PartialUserModel[]> => {
  const log = createLogger('DB.getUsers');

  log('Requesting users from database.');

  const query = 'SELECT * FROM "PartialUser"';
  const users = await db.many<PartialUserModel>(query);

  log(`Received ${users.length} users from database.`);
  return users;
};

const getMissingCognitoUsersInDatabase = (cognitoUsers: CognitoUser[], databaseUsers: PartialUserModel[]): CognitoUser[] => {
  const log = createLogger('getMissingCognitoUsersInDatabase');

  const missingUsers = cognitoUsers.filter((cognitoUser) => {
    return databaseUsers.findIndex((dbUser) => dbUser.email === cognitoUser.email) < 0;
  });

  log(`There are ${missingUsers.length} users in cognito missing in the database`);
  return missingUsers;
};

const createUserModelFromCognitoUser = (user: CognitoUser): Partial<UserModel> => {
  return {
    sub: user.sub,
    role: 'CONTRIBUTOR',
    email_verified: user.emailVerified,
    created_at: user.createdAt,
    username: user.username,
    email: user.email,
    given_name: user.givenName,
    family_name: user.familyName,
    locale: user.locale,
    picture: user.picture,
    // This info is not available in cognito. The user should edit their profiles manually.
    institution_name: 'Unknown Institution',
    institution_position: 'Unknown Position',
    professional_affiliation: 'Unknown Affiliation',
    location_country: 'Unknown Country',
    location_province: 'Unknown Province',
    location_city: 'Unknown City'
  };
};

const createMissingUsersInDatabase = async (users: CognitoUser[]): Promise<void> => {
  const log = createLogger('createMissingUsersInDatabase');
  const query = 'INSERT INTO "User"($1:name) VALUES($1:csv)';

  await db.tx(async (t) => {
    for (const user of users) {
      await t.none(query, [createUserModelFromCognitoUser(user)]);
      log(`Inserted user ${user.email} into database.`);
    }
  });

  log(`Finished inserting ${users.length} users into the database.`);
};

const htmlNotificationTemplate = `
<!DOCTYPE html>
<html lang="en" xmlns="http://www.w3.org/1999/xhtml" xmlns:o="urn:schemas-microsoft-com:office:office">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta name="x-apple-disable-message-reformatting">
    <title></title>
    <!--[if mso]>
    <noscript>
        <xml>
            <o:OfficeDocumentSettings>
                <o:PixelsPerInch>96</o:PixelsPerInch>
            </o:OfficeDocumentSettings>
        </xml>
    </noscript>
    <![endif]-->
    <style>
        table, td, div, h1, p {font-family: Arial, sans-serif;}
        a {text-decoration:none;}
    </style>
</head>
<body style="margin:0;padding:0;background:#f6f9f8;color:#181826;">
<table role="presentation" style="width:100%;border-collapse:collapse;border:0;border-spacing:0;background:#f6f9f8;">
    <tr>
        <td align="center" style="padding:0;">
            <table role="presentation" style="width:602px;border-collapse:collapse;border-spacing:0;text-align:left;">
                <tr>
                    <td align="left" style="padding:40px 0 30px 0">
                        <img src="https://transformar.bio/static/email-assets/logo_top.png" alt="Top Logo" width="300" style="height:auto;display:block;padding-left:20px;" />
                    </td>
                </tr>

<tr>
    <td style="padding:36px 30px 42px 30px;">
        <table role="presentation" style="width:100%;border-collapse:collapse;border:0;border-spacing:0;">
            <tr>
                <td style="padding:0 0 36px 0;">
                    <h1 style="font-size:24px;margin:0 0 20px 0;">We've noticed you couldn't log in to Transformar</h1>
                    <p style="margin:0 0 12px 0;font-size:16px;line-height:24px;">
                        Dear %%USERNAME%%,
                    </p>
                    <p style="margin:0 0 12px 0;font-size:16px;line-height:24px;">
                        If you're receiving this email it means that we have noticed that you haven't been able to log in to Transformar.
                    </p>
                    <p style="margin:0 0 12px 0;font-size:16px;line-height:24px;">
                        A problem in our system affected how your user was saved in our database after your registration.
                        Our engineers have been working to get your user up and running as soon as possible.
                    </p>
                    <p style="margin:0 0 12px 0;font-size:16px;line-height:24px;">
                        Some of the information that you've inserted during your registration, such as: your institution, your position,
                        your affiliation, and your location have been lost. We kindly ask that you head over to your
                        <a href="%%WEBSITE_URL%%/settings" style="color:#26d07c;">user settings</a> page and review this information.
                    </p>
                    <p style="margin:0 0 12px 0;font-size:16px;line-height:24px;">
                        We sincerely apologize for any inconvenience caused.
                    </p>
                </td>
            </tr>
        </table>
    </td>
</tr>

                <tr>
                    <td style="padding:30px;border-top:2px solid #26d07c;">
                        <table role="presentation" style="width:100%;border-collapse:collapse;border-spacing:0;font-size:9px;">
                            <tr>
                                <td style="padding:0;width:33%;" align="left">
                                    <p style="margin:0;font-size:14px;line-height:16px;">
                                        &copy; Transformar %%CC_YEAR%%
                                    </p>
                                </td>
                                <td style="padding:0;width:33%;" align="center">
                                    <table role="presentation" style="border-collapse:collapse;border:0;border-spacing:0;">
                                        <tr>
                                            <td style="padding:0 0 0 10px;width:150px;">
                                                <img src="https://transformar.bio/static/email-assets/logo_bottom.png" alt="Bottom Logo" width="150" style="height:auto;display:block;border:0;" />
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                                <td style="padding:0;width:33%;" align="right">
                                    <table role="presentation" style="border-collapse:collapse;border:0;border-spacing:0;">
                                        <tr>
                                            <td style="padding:0 0 0 10px;width:24px;">
                                                <a href="https://www.linkedin.com/in/transformar-bio-7a2922266/"><img src="https://transformar.bio/static/email-assets/linkedin.png" alt="LinkedIn" width="24" style="height:auto;display:block;border:0;" /></a>
                                            </td>
                                            <td style="padding:0 0 0 10px;width:24px;">
                                                <a href="https://twitter.com/TransformarBio"><img src="https://transformar.bio/static/email-assets/twitter.png" alt="Twitter" width="24" style="height:auto;display:block;border:0;" /></a>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
</body>
</html>
`;
const rawTextNotificationTemplate = `
We've noticed you couldn't log in to Transformar,
Dear %%USERNAME%%,
If you're receiving this email it means that we have noticed that you haven't been able to log in to Transformar.
A problem in our system affected how your user was saved in our database after your registration.
Our engineers have been working to get your user up and running as soon as possible.
Some of the information that you've inserted during your registration, such as: your institution, your position,
your affiliation, and your location have been lost. We kindly ask that you head over to your
user settings page and review this information.
We sincerely apologize for any inconvenience caused.
`;

const notifyUser = async (user: CognitoUser): Promise<void> => {
  const log = createLogger('notifyUser');
  const htmlMessage = applyTemplate(htmlNotificationTemplate, {
    USERNAME: user.username,
    WEBSITE_URL: process.env.WEBSITE_URL!,
    CC_YEAR: new Date().getFullYear()
  });

  const textMessage = applyTemplate(rawTextNotificationTemplate, {
    USERNAME: user.username
  });

  await sendEmail({
    toAddress: user.email,
    subject: "We've noticed you couldn't log in to Transformar",
    htmlMessage,
    textMessage
  });

  log(`Notified user: ${user.email}`);
};

const main = async () => {
  const cognitoUsers = await getAllCognitoUsers();
  const databaseUsers = await getAllDatabaseUsers();
  const missingCognitoUsersInDatabase = getMissingCognitoUsersInDatabase(cognitoUsers, databaseUsers);

  if (!missingCognitoUsersInDatabase.length) {
    console.log('There are no missing cognito users in the database, exiting...');
    process.exit(0);
  }

  await createMissingUsersInDatabase(missingCognitoUsersInDatabase);
  await Promise.all(missingCognitoUsersInDatabase.map((user) => notifyUser(user)));

  console.log('Done.');

  process.exit(0);
};

main();
