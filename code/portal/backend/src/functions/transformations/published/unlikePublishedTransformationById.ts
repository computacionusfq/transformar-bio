import { HttpRequestHandlerWithUserFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { BadRequestError, ResourceNotFoundError } from '@common/aws/lambda/error';
import { CrowdSourcingLikeType } from '@models/TransformationModel';
import { deleteLikeByTypeForTransformationForUser } from '@services/transformations/crowdsourcingLikesService';
import { VALID_CROWD_SOURCING_LIKE_TYPES } from '@common/constants/transformations';

const handler: HttpRequestHandlerWithUserFunction = async (req) => {
  const id = req.pathParams!.id!;
  const type = req.queryParams?.type as CrowdSourcingLikeType;

  if (!VALID_CROWD_SOURCING_LIKE_TYPES.includes(type)) {
    throw new BadRequestError(`Invalid like type provided, it must be one of: ${VALID_CROWD_SOURCING_LIKE_TYPES.join(', ')}`);
  }

  const model = await deleteLikeByTypeForTransformationForUser(type, id, req.user.email);
  if (!model) {
    throw new ResourceNotFoundError('You have not liked this transformation yet or this transformation does not exist.');
  }

  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
