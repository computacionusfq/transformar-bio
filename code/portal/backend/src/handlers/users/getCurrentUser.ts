import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withAuth } from '@common/aws/lambda/middleware';
import getCurrentUser from '@functions/users/getCurrentUser';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withAuth(
      getCurrentUser
    ),
    event
  );
};
