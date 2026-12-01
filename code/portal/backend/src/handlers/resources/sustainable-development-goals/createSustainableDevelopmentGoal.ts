import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/createResource';
import { createSustainableDevelopmentGoal } from '@services/resources/sustainableDevelopmentGoalService';
import { SustainableDevelopmentGoalModel } from '@models/ResourceModel';
import { ForEachLocale } from '@common/aws/translate';
import { SustainableDevelopmentGoalCreateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<ForEachLocale<SustainableDevelopmentGoalModel>>(createSustainableDevelopmentGoal, SustainableDevelopmentGoalCreateSchema), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
