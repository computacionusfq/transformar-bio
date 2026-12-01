# Scripts

Below you will find some information regarding each of the scripts found in the project's `package.json` file to get you familiarized with their usage.

## `npm run dev`

This script runs the development server from [create-react-app](https://create-react-app.dev/). It will automatically listen for changes in the project files and hot-reload the page once the changes are saved. This is the script you will most likely use exclusively to develop the application.

## `npm run lint`

This script checks that the code follows the project's ESLint styling rules. Using a linter ensures the consistency in the code. You probably don't need to run this as much since the IDE should already alert you of any linting issues when editing a file.

## `npm run lint:fix`

This script fixes any automatically fixable linting issues. You may use this if your code has many linting issues across multiple files to easily fix them. You may still need to manually fix some of these issues if the script cannot fix them itself.

## `npm run lint:serverless`

This project uses [Serverless](https://www.serverless.com/) as a [Cloudformation](https://aws.amazon.com/cloudformation/) template to easily deploy this application. You may use this script if you want to check for any linting issues in the `serverless.yml` file. You probably don't need to run this script because you will rarely have to edit this file.

## `npm run deploy`

This script runs the deployment of the application. It will automatically provision any resource that the application needs to a AWS Cloudformation stack. You probably don't need to run this locally on your machine, but if you do require to do so, you will need to have the [aws-cli](https://aws.amazon.com/cli/) installed and logged in to your account. This absolutely requires you to have the `.env` file in your project with the adequate `AWS_ACCOUNT_ID` to create the stack on the correct account. All in all, you should leave the deployment process to the CI/CD system.

## `npm run build`

This script runs the application builder. It will bundle the React application with Webpack and generate a `build` folder that contains all the assets for the website. You can run this locally to test that the build process is correct but you should also leave the building and deployment process to the CI/CD system.

## `npm test`

This script runs the unit tests found inside the application.

## `npm run eject`

This script ejects the application from `create-react-app`'s control. Doing this is a one-way operation and should never be done unless absolutely necessary.

## `npm run scripts:i18n:digest`

This script runs a little digest to summarize what strings are required in what language. This application is translated to multiple languages and the default language is English. Generally, when the developer does not speak all of the supported languages, they may need to implement strings in only one language, which should be the English one. This script will tell you what strings are missing in what language file.

## `npm run scripts:i18n:translate`

This script will attempt to automatically translate the English strings file to all the rest of the languages. It outputs a JSON file with the translated strings object inside the `scripts/translate/output` folder. This script requires you to run a local instance of [LibreTranslate](https://github.com/LibreTranslate/LibreTranslate). The translations generated are good enough but not perfect so you may need to manually verify them before committing them.

## `npm run scripts:i18n:variables`

As mentioned above, the automatic translation of the strings files is not perfect, and thus it may break any of the variables that are injected in the language string used by the `useLocale()` hook's translate function. This script will check that all the variables in all of the languages correspond to the same ones in the English file that may have been lost by the translator.

## Up Next

* [Check out the coding style guidelines](./code-style.md).
