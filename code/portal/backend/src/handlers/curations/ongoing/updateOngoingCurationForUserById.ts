import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole, withRequestBody } from '@common/aws/lambda/middleware';
import updateOngoingCurationForUserById from '@functions/curations/ongoing/updateOngoingCurationForUserById';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          updateOngoingCurationForUserById, ['EXPERT', 'ADMINISTRATOR']
        )
      )
    ),
    event
  );
};
