import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/updateResourceById';
import { updateCurrencyById } from '@services/resources/currencyService';
import { CurrencyModel } from '@models/ResourceModel';
import { CurrencyUpdateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<CurrencyModel>(updateCurrencyById, CurrencyUpdateSchema, 'currency'), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
