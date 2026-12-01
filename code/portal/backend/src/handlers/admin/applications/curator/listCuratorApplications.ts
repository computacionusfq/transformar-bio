import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withPagination, withUser, withUserRole } from '@common/aws/lambda/middleware';
import listCuratorApplications from '@functions/admin/applications/curator/listCuratorApplications';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/roleApplications';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        withPagination(
          listCuratorApplications, DEFAULT_LISTING_LIMIT
        ), 'ADMINISTRATOR'
      )
    ),
    event
  );
};
