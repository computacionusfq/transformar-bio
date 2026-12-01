import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withPagination } from '@common/aws/lambda/middleware';
import listUnpublishedTransformationsForUser from '@functions/transformations/unpublished/listUnpublishedTransformationsForUser';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/transformations';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withPagination(
        listUnpublishedTransformationsForUser, DEFAULT_LISTING_LIMIT
      )
    ),
    event
  );
};
