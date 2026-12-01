import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withAuth } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/listResource';
import { listClimates } from '@services/resources/climateService';
import { ClimateModel } from '@models/ResourceModel';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withAuth(
      createHandler<ClimateModel>(listClimates)
    ),
    event
  );
};
