import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole, withPagination } from '@common/aws/lambda/middleware';
import listOngoingCurationsForUser from '@functions/curations/ongoing/listOngoingCurationsForUser';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/transformations';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        withPagination(
          listOngoingCurationsForUser, DEFAULT_LISTING_LIMIT
        ), ['EXPERT', 'ADMINISTRATOR']
      )
    ),
    event
  );
};
