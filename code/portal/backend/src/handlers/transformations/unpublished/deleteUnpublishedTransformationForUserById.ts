import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser } from '@common/aws/lambda/middleware';
import deleteUnpublishedTransformationForUserById from '@functions/transformations/unpublished/deleteUnpublishedTransformationForUserById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      deleteUnpublishedTransformationForUserById
    ),
    event
  );
};
