import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/deleteResourceById';
import { deleteTRLEUById } from '@services/resources/technologyReadinessLevelService';
import { TechnologyReadinessLevelModel } from '@models/ResourceModel';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        createHandler<TechnologyReadinessLevelModel>(deleteTRLEUById, 'trl-eu'), 'ADMINISTRATOR'
      )
    ),
    event
  );
};
