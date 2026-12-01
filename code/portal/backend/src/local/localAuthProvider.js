/* eslint-disable */
const Boom = require('@hapi/boom');

const withAuth = (endpoint, functionKey, method, path) => {
  console.info(`Installing localAuthProvider for ${method} ${path}`);

  return {
    name: functionKey,
    scheme: functionKey,
    getAuthenticateFunction: () => ({
      async authenticate(request, hapiApp) {
        console.info(`Accessing localAuthProvider for ${method} ${path}`);

        const bearer = request.headers['authorization'];
        if (!bearer) {
          return Boom.unauthorized('No authorization header found');
        }

        const principalId = bearer.split(' ')[1];
        if (!principalId) {
          return Boom.unauthorized('No bearer token found');
        }

        return hapiApp.authenticated({
          credentials: {
            context: {
              principalId
            }
          }
        });
      }
    })
  };
};

const noAuth = (endpoint, functionKey, method, path) => {
  console.info(`Skipping localAuthProvider for ${method} ${path}`);

  return {
    name: functionKey,
    scheme: functionKey,
    getAuthenticateFunction: () => ({
      async authenticate(request, hapiApp) {
        return hapiApp.authenticated({
          credentials: {
            context: { }
          }
        });
      }
    })
  };
};

module.exports = (endpoint, functionKey, method, path) => {
  if (endpoint.authorizer) {
    return withAuth(endpoint, functionKey, method, path);
  }

  return noAuth(endpoint, functionKey, method, path);
};
