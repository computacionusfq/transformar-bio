import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/updateResourceById';
import { updateTRLEUById } from '@services/resources/technologyReadinessLevelService';
import { TechnologyReadinessLevelModel } from '@models/ResourceModel';
import { TechnologyReadinessLevelUpdateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<TechnologyReadinessLevelModel>(updateTRLEUById, TechnologyReadinessLevelUpdateSchema, 'trl-eu'), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
