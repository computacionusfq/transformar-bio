import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/updateResourceById';
import { updateSustainableDevelopmentGoalById } from '@services/resources/sustainableDevelopmentGoalService';
import { SustainableDevelopmentGoalModel } from '@models/ResourceModel';
import { SustainableDevelopmentGoalUpdateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<SustainableDevelopmentGoalModel>(updateSustainableDevelopmentGoalById, SustainableDevelopmentGoalUpdateSchema, 'sustainable development goal'), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
