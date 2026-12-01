import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/deleteResourceById';
import { deleteSustainableDevelopmentGoalById } from '@services/resources/sustainableDevelopmentGoalService';
import { SustainableDevelopmentGoalModel } from '@models/ResourceModel';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        createHandler<SustainableDevelopmentGoalModel>(deleteSustainableDevelopmentGoalById, 'sustainable development goal'), 'ADMINISTRATOR'
      )
    ),
    event
  );
};
