import HttpStatus from 'http-status-codes';
import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { ModelValidationError, BadRequestError } from '@common/aws/lambda/error';
import { createCuratorApplicationForUser, getActiveCuratorApplicationForUser } from '@services/applications/curatorApplicationService';
import { CuratorApplicationRequestModel } from '@models/RoleApplicationModel';
import { CuratorApplicationCreateSchema } from '@schemas/RoleApplicationSchema';
import { validate } from '@common/utils/schema';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  let validatedApplication: CuratorApplicationRequestModel;
  try {
    validatedApplication = validate(req.body as CuratorApplicationRequestModel, CuratorApplicationCreateSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  const active = await getActiveCuratorApplicationForUser(req.user.email);
  if (active) {
    throw new BadRequestError('You already have an active curator application awaiting for a response.');
  }

  const model = await createCuratorApplicationForUser(req.user.email, validatedApplication);
  return new LambdaResponseBuilder()
    .withData(model)
    .withStatusCode(HttpStatus.CREATED)
    .build();
};

export default handler;
