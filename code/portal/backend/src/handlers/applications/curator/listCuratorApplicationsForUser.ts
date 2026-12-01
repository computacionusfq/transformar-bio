import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withPagination } from '@common/aws/lambda/middleware';
import listCuratorApplicationsForUser from '@functions/applications/curator/listCuratorApplicationsForUser';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/roleApplications';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withPagination(
        listCuratorApplicationsForUser, DEFAULT_LISTING_LIMIT
      )
    ),
    event
  );
};
