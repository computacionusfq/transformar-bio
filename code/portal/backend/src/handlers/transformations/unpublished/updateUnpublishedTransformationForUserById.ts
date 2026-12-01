import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser } from '@common/aws/lambda/middleware';
import updateUnpublishedTransformationForUserById from '@functions/transformations/unpublished/updateUnpublishedTransformationForUserById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        updateUnpublishedTransformationForUserById
      )
    ),
    event
  );
};
