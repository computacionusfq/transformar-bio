import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/createResource';
import { createCurrency } from '@services/resources/currencyService';
import { CurrencyModel } from '@models/ResourceModel';
import { ForEachLocale } from '@common/aws/translate';
import { CurrencyCreateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<ForEachLocale<CurrencyModel>>(createCurrency, CurrencyCreateSchema), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
