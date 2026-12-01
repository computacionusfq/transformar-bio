import { APIGatewayAuthorizerResult, APIGatewayRequestAuthorizerEventV2 } from 'aws-lambda/trigger/api-gateway-authorizer';
import { CognitoJwtVerifier } from 'aws-jwt-verify';
import { GUEST_PRINCIPAL_ID } from '@common/constants/app';

const extractAuthorizationToken = (authorizationToken?: string, prefix = 'Bearer '): string | null => {
  if (!authorizationToken || !authorizationToken.startsWith(prefix)) {
    return null;
  }

  return authorizationToken.slice(prefix.length);
};

const createResultPolicy = (principalId: string, effect: 'Allow' | 'Deny', routeArn: string): APIGatewayAuthorizerResult => {
  return {
    principalId,
    policyDocument: {
      Version: '2012-10-17',
      Statement: [{
        Action: 'execute-api:Invoke',
        Effect: effect,
        Resource: routeArn
      }]
    },
    context: {
      principalId
    }
  };
};

const createAllowResultPolicy = (principalId: string, routeArn: string): APIGatewayAuthorizerResult => {
  return createResultPolicy(principalId, 'Allow', routeArn);
};

const createDenyResultPolicy = (principalId: string, routeArn: string): APIGatewayAuthorizerResult => {
  return createResultPolicy(principalId, 'Deny', routeArn);
};

const handler = async (event: APIGatewayRequestAuthorizerEventV2): Promise<APIGatewayAuthorizerResult> => {
  const token = extractAuthorizationToken(event.identitySource[0]);

  if (!token || token === GUEST_PRINCIPAL_ID) {
    console.info('Authorized guest request.');
    return createAllowResultPolicy(GUEST_PRINCIPAL_ID, event.routeArn);
  }

  // In local environment, the token is the ID of the user.
  if (process.env.DEVELOPMENT_STAGE === 'local') {
    console.info(`Authorized development request ${token}.`);
    return createAllowResultPolicy(token, event.routeArn);
  }

  try {
    const verifier = CognitoJwtVerifier.create({
      userPoolId: process.env.COGNITO_POOL_ID!,
      tokenUse: 'access',
      clientId: process.env.COGNITO_CLIENT_ID
    });

    const payload = await verifier.verify(token, {
      tokenUse: 'access',
      clientId: process.env.COGNITO_CLIENT_ID ?? null
    });

    console.info('Authorized valid JWT.');
    return createAllowResultPolicy(payload.sub, event.routeArn);
  } catch (error) {
    console.error(error);
    return createDenyResultPolicy('', event.routeArn);
  }
};

export default handler;
