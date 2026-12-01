import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole, withRequestBody } from '@common/aws/lambda/middleware';
import createCuratorApplicationForUser from '@functions/applications/curator/createCuratorApplicationForUser';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createCuratorApplicationForUser, 'CONTRIBUTOR'
        )
      )
    ),
    event
  );
};
