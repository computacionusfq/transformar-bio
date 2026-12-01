import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser } from '@common/aws/lambda/middleware';
import findCurationForTransformationById from '@functions/transformations/unpublished/findCurationForTransformationById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      findCurationForTransformationById
    ),
    event
  );
};
