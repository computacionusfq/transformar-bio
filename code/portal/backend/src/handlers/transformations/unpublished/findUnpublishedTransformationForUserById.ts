import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser } from '@common/aws/lambda/middleware';
import findUnpublishedTransformationForUserById from '@functions/transformations/unpublished/findUnpublishedTransformationForUserById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      findUnpublishedTransformationForUserById
    ),
    event
  );
};
