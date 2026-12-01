import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withPagination, withOptionalUser } from '@common/aws/lambda/middleware';
import listPublishedTransformationsByUser from '@functions/users/transformations/listPublishedTransformationsByUser';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/transformations';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withOptionalUser(
      withPagination(
        listPublishedTransformationsByUser, DEFAULT_LISTING_LIMIT
      )
    ),
    event
  );
};
