import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser } from '@common/aws/lambda/middleware';
import unlikePublishedTransformationById from '@functions/transformations/published/unlikePublishedTransformationById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      unlikePublishedTransformationById
    ),
    event
  );
};
