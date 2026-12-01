import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withPagination, withOptionalUser } from '@common/aws/lambda/middleware';
import listPublishedTransformations from '@functions/transformations/published/listPublishedTransformations';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/transformations';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withOptionalUser(
      withPagination(
        listPublishedTransformations, DEFAULT_LISTING_LIMIT
      )
    ),
    event
  );
};
