import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withRequestBody, withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/updateResourceById';
import { updateSourceSubClassById } from '@services/resources/sourceSubClassService';
import { SourceSubClassModel } from '@models/ResourceModel';
import { SourceSubClassUpdateSchema } from '@schemas/ResourceSchema';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withRequestBody(
      withUser(
        withUserRole(
          createHandler<SourceSubClassModel>(updateSourceSubClassById, SourceSubClassUpdateSchema, 'source sub class'), 'ADMINISTRATOR'
        )
      )
    ),
    event
  );
};
