import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withAuth } from '@common/aws/lambda/middleware';
import listAllResources from '@functions/resources/listAllResources';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withAuth(
      listAllResources
    ),
    event
  );
};
