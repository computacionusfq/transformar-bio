import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole, withPagination } from '@common/aws/lambda/middleware';
import listAwaitingCurationTransformations from '@functions/transformations/awaitingCuration/listAwaitingCurationTransformations';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/transformations';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        withPagination(
          listAwaitingCurationTransformations, DEFAULT_LISTING_LIMIT
        ), ['EXPERT', 'ADMINISTRATOR']
      )
    ),
    event
  );
};
