import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withAuth } from '@common/aws/lambda/middleware';
import updateCurrentUser from '@functions/users/updateCurrentUser';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withAuth(
      withRequestBody(
        updateCurrentUser
      )
    ),
    event
  );
};
