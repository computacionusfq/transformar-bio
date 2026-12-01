import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/createResource';
import { createClimate } from '@services/resources/climateService';
import { ClimateModel } from '@models/ResourceModel';
import { ForEachLocale } from '@common/aws/translate';
import { ClimateCreateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<ForEachLocale<ClimateModel>>(createClimate, ClimateCreateSchema), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
