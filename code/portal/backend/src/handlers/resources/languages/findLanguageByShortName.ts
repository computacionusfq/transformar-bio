import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withAuth } from '@common/aws/lambda/middleware';
import findLanguageByShortName from '@functions/resources/languages/findLanguageByShortName';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withAuth(
      findLanguageByShortName
    ),
    event
  );
};
