import HttpStatus from 'http-status-codes';
import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { BadRequestError } from '@common/aws/lambda/error';
import { CrowdSourcingLikeType } from '@models/TransformationModel';
import { createLikeByTypeForTransformationForUser } from '@services/transformations/crowdsourcingLikesService';
import { VALID_CROWD_SOURCING_LIKE_TYPES } from '@common/constants/transformations';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;
  const type = req.queryParams?.type as CrowdSourcingLikeType;

  if (!VALID_CROWD_SOURCING_LIKE_TYPES.includes(type)) {
    throw new BadRequestError(`Invalid like type provided, it must be one of: ${VALID_CROWD_SOURCING_LIKE_TYPES.join(', ')}`);
  }

  const model = await createLikeByTypeForTransformationForUser(type, id, req.user.email);
  return new LambdaResponseBuilder()
    .withData(model)
    .withStatusCode(HttpStatus.CREATED)
    .build();
};

export default handler;
