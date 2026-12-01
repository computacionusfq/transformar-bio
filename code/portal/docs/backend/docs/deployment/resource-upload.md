# Uploading Resources

Uploading resources is the last step to have the application ready for service.

**Before following this, you should have successfully**:

1. [Deployed the backend](aws-deploy.md)
2. [Deployed the webapp](https://el-bid.github.io/transformar-docs/webapp/deployment/aws-deploy/)

For this you will also need to have access to a user with the `ADMINISTRATOR` role. If you don't have one in your database, feel free to register into the application as a regular user and then manually access the database and change the role of your user from `CONTRIBUTOR` to ``ADMINISTRATOR`.

## Getting Necessary Values

Before you can upload the resources to the API, you need to get the URL of the application's API and an access token for your administrator user. In order to get these values:

1. Visit the webapp on your web browser.
2. Open up the developer tools and click on the Network tab.
3. Head over to the login page and login with your administrator credentials.
4. Check for an *XHR* request with the name `/me`. Copy the base URL of the request, this will be your `API_URL`. Check in the request headers for the `Authorization` header and copy the JWT token after the `Bearer` key, this will be your `TOKEN`.
5. Save these two values somewhere, they will be necessary in the next step.

## Using the Resource Uploader

Clone the resource uploader repo in your machine:

```text
git clone https://github.com/EL-BID/transformar-resource-uploader
```

Install the dependencies:

```text
npm install
```

Now, rename the `config.sample.json` file to `config.json` and set the `API_URL` and `TOKEN` variables with the values you have acquired in the previous step.

You're now ready to run the script with:

```text
npm run upload -- --all
```

Now wait until all the resources are uploaded to the API.

For more information, check out the resource uploader's [repository](https://github.com/EL-BID/transformar-resource-uploader).
