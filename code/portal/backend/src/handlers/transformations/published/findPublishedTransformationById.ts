import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withOptionalUser } from '@common/aws/lambda/middleware';
import findPublishedTransformationById from '@functions/transformations/published/findPublishedTransformationById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withOptionalUser(
      findPublishedTransformationById
    ),
    event
  );
};
