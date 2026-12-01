import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/updateResourceById';
import { updateLocationById } from '@services/resources/locationService';
import { LocationModel } from '@models/ResourceModel';
import { LocationUpdateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<LocationModel>(updateLocationById, LocationUpdateSchema, 'location'), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
