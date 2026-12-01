import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/updateResourceById';
import { updateClimateById } from '@services/resources/climateService';
import { ClimateModel } from '@models/ResourceModel';
import { ClimateUpdateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<ClimateModel>(updateClimateById, ClimateUpdateSchema, 'climate'), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
