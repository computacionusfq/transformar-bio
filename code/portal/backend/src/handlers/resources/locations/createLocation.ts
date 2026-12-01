import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/createResource';
import { createLocation } from '@services/resources/locationService';
import { LocationModel } from '@models/ResourceModel';
import { ForEachLocale } from '@common/aws/translate';
import { LocationCreateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<ForEachLocale<LocationModel>>(createLocation, LocationCreateSchema), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
