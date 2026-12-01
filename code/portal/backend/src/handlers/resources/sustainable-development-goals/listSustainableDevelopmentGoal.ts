import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withAuth } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/listResource';
import { listSustainableDevelopmentGoal } from '@services/resources/sustainableDevelopmentGoalService';
import { SustainableDevelopmentGoalModel } from '@models/ResourceModel';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withAuth(
      createHandler<SustainableDevelopmentGoalModel>(listSustainableDevelopmentGoal)
    ),
    event
  );
};
