import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withPagination } from '@common/aws/lambda/middleware';
import listUsers from '@functions/users/listUsers';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/user';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withPagination(
      listUsers, DEFAULT_LISTING_LIMIT
    ), event);
};
