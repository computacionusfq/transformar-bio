import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser } from '@common/aws/lambda/middleware';
import updateUnpublishedTransformationMetadataForUserById from '@functions/transformations/unpublished/metadata/updateUnpublishedTransformationMetadataForUserById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        updateUnpublishedTransformationMetadataForUserById
      )
    ),
    event
  );
};
