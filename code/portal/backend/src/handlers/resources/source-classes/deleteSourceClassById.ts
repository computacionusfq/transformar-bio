import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withUser, withUserRole } from '@common/aws/lambda/middleware';
import createHandler from '@functions/resources/_generic/deleteResourceById';
import { deleteSourceClassById } from '@services/resources/sourceClassService';
import { SourceClassModel } from '@models/ResourceModel';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withUser(
      withUserRole(
        createHandler<SourceClassModel>(deleteSourceClassById, 'source class'), 'ADMINISTRATOR'
      )
    ),
    event
  );
};
