import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole } from '@common/aws/lambda/middleware';
import findCuratorApplicationById from '@functions/admin/applications/curator/findCuratorApplicationById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        findCuratorApplicationById, 'ADMINISTRATOR'
      )
    ),
    event
  );
};
