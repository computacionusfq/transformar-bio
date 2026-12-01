import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/createResource';
import { createSourceType } from '@services/resources/sourceTypeService';
import { SourceTypeModel } from '@models/ResourceModel';
import { ForEachLocale } from '@common/aws/translate';
import { SourceTypeCreateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<ForEachLocale<SourceTypeModel>>(createSourceType, SourceTypeCreateSchema), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
