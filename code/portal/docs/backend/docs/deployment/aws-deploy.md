# Deploying to AWS

Below you will find some information regarding how to deploy this application to AWS. This process is generally done one time. Any subsequent deployments should be left for the CI/CD system to perform.

## Generating Secrets

When deploying the application, some secrets need to be generated and added to the respective environment values in the `.env` file that will be used to deploy the application.

### Database Password

A safe password should be used for the database. You may generate a random password with any utility of your choice, such as using:

```text
openssl rand -hex 20
```

This will generate a random string that can be used as a password.

### AWS Translate Access Key

In order to use the [Translate](https://aws.amazon.com/translate/) and [Comprehend](https://aws.amazon.com/comprehend/) APIs, an access key with the appropriate permissions is necessary.

You can create an access key by accessing the [Console](https://console.aws.amazon.com/) and:

1. Head over to the [IAM Console](https://console.aws.amazon.com/iam/).
2. Create a new user with **programmatic access**.
3. Add the following permissions:

```text
TranslateFullAccess
ComprehendFullAccess
AWSLambdaExecute
AWSLambdaBasicExecutionRole
AWSLambdaRole
```

This will generate a `ACCESS_KEY_ID` and an `ACCESS_KEY_SECRET` values. Copy these and add them to the `.env` file as `AWS_TRANSLATE_ACCESS_KEY_ID` and `AWS_TRANSLATE_SECRET_ACCESS_KEY` respectively.

### AWS SES Access Key

In order to use the [SES](https://aws.amazon.com/ses/) APIs, an access key with the appropriate permissions is necessary.

You can create an access key by accessing the [Console](https://console.aws.amazon.com/) and:

1. Head over to the [IAM Console](https://console.aws.amazon.com/iam/).
2. Create a new user with **programmatic access**.
3. Add the following permissions:

```text
AmazonSESFullAccess
```

This will generate a `ACCESS_KEY_ID` and an `ACCESS_KEY_SECRET` values. Copy these and add them to the `.env` file as `AWS_SES_ACCESS_KEY_ID` and `AWS_SES_SECRET_ACCESS_KEY` respectively.

## SES Provisioning

Provisioning SES for this application is not automatic and requires manual intervention.

First, it is necessary to verify an SES identity to be used inside the application. This requires you have access to the DNS rules for the `transformar.bio` domain. [Click here](https://docs.aws.amazon.com/ses/latest/dg/creating-identities.html) for more information on how to verify identities and [here](https://docs.aws.amazon.com/ses/latest/dg/mail-from.html) to see how to use a custom **MAIL FROM** domain.

For email-level identity:

1. Go to [SES Console](https://console.aws.amazon.com/ses). Make sure you're browsing the console in the appropriate region (in this case, `us-east-1`).
2. Create a new identity, choose **Email Address** as identity type and insert the email address to be used (in this case `info@transformar.bio`).
3. Check your email's inbox for a verification email.

For domain-level identity:

1. Go to [SES Console](https://console.aws.amazon.com/ses). Make sure you're browsing the console in the appropriate region (in this case, `us-east-1`).
2. Create a new identity, choose **Domain** as identity type and fill the form as shown in the following image: ![domain-identity-form](../assets/img/ses-domain-identity-form.png)
3. Access the domain identity page and look for the **DKIM** and **MAIL FROM** sections of the page. You will find a table with some values that need to be added into the domain's DNS records, which are accessible from the Cloudflare DNS Zone.
4. Once you have added all of these records, you should wait for the DNS changes to be propagated.
5. In this page, copy the resource's *ARN* and save it inside the `ARN_SES_IDENTITY` variable inside the `.env` file.

> You should do both of these verification methods to properly make use of the emailing service.

Your emailing identity should now be verified, however you are not ready to send emails to users yet. Please keep reading the next section.

### Requesting SES Approval

In the [SES Console](https://console.aws.amazon.com/ses), you should see a button that says **Request Production Access**. Click on this button and fill out the form.

This form will contain some questions regarding the use of the SES service. Sending emails is an easy way to create spam, which is why Amazon requires an application form to be filled out prior to sending emails to anybody. In this form you should specify how do you intend to use the SES service, how will you handle emailing lists and users that report your emails as spam. Amazon can take up to 2 days to reply to your request, so bear this in mind.

Without production access you are not able to send emails to any email address and only to verified email addresses in your SES identities.

## First Manual Deployment

For the first deployment you should run it from your local machine first. Make sure to have a `.env` file with all the necessary values in your project.

Some variables such as: `COGNITO_CLIENT_ID`, and `COGNITO_POOL_ID` may be left empty for this deployment.

Inside the project directory, run the following command:

```text
npm run deploy -- --stage testing --region us-east-1
```

> You should replace the `testing` stage with whatever name of stage you plan to use. A stage is just like an environment, where you can have isolated stacks to keep your app in production and development states.

Make sure that you have logged in with your AWS account in the `aws-cli` in your machine prior to running this command.

## Getting Necessary Values

The reason we need to make an initial deployment first is because the `optionalAuthorizer` needs some generated secrets for Cognito. You can check the following link to see how to acquire the [Cognito Client ID and User Pool ID](https://stackoverflow.com/a/51825402).

These values should be saved as `COGNITO_CLIENT_ID` and `COGNITO_POOL_ID` in the `.env` file.

## Re-Deployment with Secrets

With all the secrets necessary in the environment file, you can now re-deploy the application with the same command you used previously:

```text
npm run deploy -- --stage testing --region us-east-1
```

Once this is done, the application's backend is now ready.

## Further Deployments

For further deployments it is preferable to leave the CI/CD system do them, however you may deploy them locally from your machine if necessary.

### Local Deployment Configuration

In the case of the local deployment, appropriate `.env` file or `.env.[stage]` files are enough to deploy the application (as long as the `serverless` command is connected to your AWS account).

Make sure to have the correct environment file and deployment should work with the command mentioned above.

### CI/CD Deployment Configuration

In the case of CI/CD deployment, the appropriate repo secrets should be added. In this case, a `ENV_TESTING` secret with the contents of the `.env.testing`, along with a `APP_STACK_NAME`, `AWS_ACCESS_KEY_ID`, `AWS_ACCOUNT_ID`, `AWS_SECRET_ACCESS_KEY` and `AWS_STACK_REGION` secrets.

The contents of these secrets should be discussed internally within the development team and will not be described further in this documentation site.

## Up Next

* [Check out how to upload the required resources after the backend is ready](./resource-upload.md).
