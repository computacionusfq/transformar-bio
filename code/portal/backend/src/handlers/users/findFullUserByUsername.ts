import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withOptionalUser } from '@common/aws/lambda/middleware';
import findFullUserByUsername from '@functions/users/findFullUserByUsername';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withOptionalUser(
      findFullUserByUsername
    ),
    event
  );
};
