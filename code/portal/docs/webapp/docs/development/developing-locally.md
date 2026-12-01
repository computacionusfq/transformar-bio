# Developing Locally

Follow the instructions specified below to learn how to develop for the web application on your machine.

## Requirements

To start development, make sure you're using at least Node version `16.15.1` which is the [LTS version at the time of writing](https://nodejs.org/en/about/releases/).
You can use [nvm](https://github.com/nvm-sh/nvm) to allow for multiple node versions in your machine.

## First Steps

First, clone this repo:

```text
git clone https://github.com/EL-BID/transformar-webapp
```

Then, install the project's dependencies:

```text
npm ci
```

> We recommend using `npm ci` instead of `npm install` to make sure you have exactly the same dependencies in your machine specified in the `package-lock.json` file.

You may ignore any warnings related to `legacy-peer-deps` which is used on this project due to an issue with [craco](https://stackoverflow.com/questions/67056349/craco-could-not-resolve-dependency-error) which is used as the server since this application uses customized styles for [SemanticUI](https://react.semantic-ui.com/theming/#theming-with-create-react-app).

## IDE Set-up

The team is using [Webstorm](https://www.jetbrains.com/webstorm/) for the development of this project. You're free to use whatever IDE you prefer, just make sure to use the correct ESLint rules and Node version.

If you're using Webstorm, you should configure your environment with the ideal settings, so you can run the necessary scripts faster.

However, you should also take into account the following:

1. Make sure you have enabled linting (so you can see any linting errors on the editor) by heading to `Preferences > Languages & Frameworks > JavaScript > Code Quality Tools > ESLint` and enable `Automatic ESLint configuration`.
2. Make sure you have the correct version of Node.js set up by heading to `Preferences > Languages & Frameworks > Node.js` and choosing the correct `Node interpreter`, make sure to choose at least version `16.15.1`.

## Working

> Make sure you've acquired a valid `.env` file with all the environment secrets necessary. This file **SHOULD NOT** be tracked in this repo and instead should be shared amongst developers privately.
>
> You can base yourself off the `.env.sample` but you should replace the variables with the values for your use case.

To start the development server, run:

```text
npm run dev
```

This will watch for file changes and restart the server automatically.

### Linting

You can use your IDE's built-in linter or run the linter script to make sure you have no linting errors with:

```text
npm run lint
```

You may also run the auto-fixer script to fix any automatically fixable linting issues:

```text
npm run lint:fix
```

## Building

This project requires a build step to create the app's bundle. For this, you should use:

```text
npm run build
```

Once this is done, a `build` folder will appear. This folder should be served with an HTTP(s) server or reverse proxy.

## Up Next

* [Check out what each of the `package.json` scripts do](./scripts.md).
* [Jump straight to the coding style guidelines](./code-style.md).
