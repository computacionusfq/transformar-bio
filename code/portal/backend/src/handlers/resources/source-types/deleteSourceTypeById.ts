import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/deleteResourceById';
import { deleteSourceTypeById } from '@services/resources/sourceTypeService';
import { SourceTypeModel } from '@models/ResourceModel';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        createHandler<SourceTypeModel>(deleteSourceTypeById, 'source type'), 'ADMINISTRATOR'
      )
    ),
    event
  );
};
