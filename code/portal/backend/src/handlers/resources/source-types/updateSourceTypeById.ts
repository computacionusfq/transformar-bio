import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/updateResourceById';
import { updateSourceTypeById } from '@services/resources/sourceTypeService';
import { SourceTypeModel } from '@models/ResourceModel';
import { SourceTypeUpdateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<SourceTypeModel>(updateSourceTypeById, SourceTypeUpdateSchema, 'source type'), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
