import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/createResource';
import { createSourceClass } from '@services/resources/sourceClassService';
import { SourceClassModel } from '@models/ResourceModel';
import { ForEachLocale } from '@common/aws/translate';
import { SourceClassCreateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<ForEachLocale<SourceClassModel>>(createSourceClass, SourceClassCreateSchema), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
