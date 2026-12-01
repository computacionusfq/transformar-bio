import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole } from '@common/aws/lambda/middleware';
import processCuratorApplicationById from '@functions/admin/applications/curator/processCuratorApplicationById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        processCuratorApplicationById, 'ADMINISTRATOR'
      )
    ),
    event
  );
};
