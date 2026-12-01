import { APIGatewayRequestAuthorizerEventV2 } from 'aws-lambda/trigger/api-gateway-authorizer';
import optionalAuthorizer from '@functions/_auth/optionalAuthorizer';

export const handler = (event: APIGatewayRequestAuthorizerEventV2) => {
  return optionalAuthorizer(event);
};
