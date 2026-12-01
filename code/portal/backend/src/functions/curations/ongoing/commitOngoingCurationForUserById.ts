/* eslint-disable max-statements */
import { HttpRequestHandlerFunction } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import HttpStatus from 'http-status-codes';
import { NotAcceptableError, ModelValidationError } from '@common/aws/lambda/error';
import { AggregatedUserTransformationObjectModel, TransformationCurationModel } from '@models/TransformationModel';
import { PartialUserModel } from '@models/UserModel';
import { TransformationCurationCommitSchema } from '@schemas/CurationSchema';
import { validate } from '@common/utils/schema';
import { getCompletelyTranslatedObject, inferTextLanguage, SUPPORTED_LOCALES, SupportedLocale } from '@common/aws/translate';
import { transformationPublishInvoke, PublishInvocationResult } from '@functions/_manuallyInvoked/transformations/publishTransformationAwaitingCuration';
import { curationGetInvoke } from '@functions/_manuallyInvoked/curations/getOngoingCuration';
import { TRANSFORMATION_NON_TRANSLATABLE_FIELDS } from '@common/constants/transformations';
import { sendEmail } from '@common/aws/ses';
import { createCuratedNoPublishMessage, createCuratedPublishMessage } from '@common/aws/ses/templates/curation';
import { WEBSITE_URL } from '@common/constants/app';
import { TemplateMessageResult } from '@common/aws/ses/templates/base';

const handlePublish = async (transformation: AggregatedUserTransformationObjectModel, validatedCuration: TransformationCurationModel, requestingUser: PartialUserModel): Promise<PublishInvocationResult> => {
  const sourceLang = await inferTextLanguage(transformation.transformation_obj.transformation_process?.brief_description ?? transformation.transformation_obj.basic_information!.brief_biomass_description) as SupportedLocale;
  if (!SUPPORTED_LOCALES.includes(sourceLang)) {
    throw new NotAcceptableError(`This transformation has been detected to be written in ${sourceLang}, please make sure it is written in one of: ${SUPPORTED_LOCALES.join(', ')}`);
  }

  const translated = await getCompletelyTranslatedObject(transformation.transformation_obj, sourceLang, TRANSFORMATION_NON_TRANSLATABLE_FIELDS);

  return await transformationPublishInvoke({
    transformationId: transformation.id_transformation.toString(),
    curation: validatedCuration,
    requestingUser,
    translated,
    sourceLang
  });
};

const handleNotPublish = async (transformationId: string | number, validatedCuration: TransformationCurationModel, requestingUser: PartialUserModel): Promise<PublishInvocationResult> => {
  const atLeastOneComment = Object.entries(validatedCuration)
    .filter(([k]) => k.startsWith('comment'))
    .some(([, v]) => !!v);
  if (!atLeastOneComment) {
    throw new ModelValidationError('A change request must contain at least one comment.');
  }

  return await transformationPublishInvoke({
    transformationId: transformationId.toString(),
    curation: validatedCuration,
    requestingUser
  });
};

const handler: HttpRequestHandlerFunction = async (req) => {
  const id = req.pathParams!.id!;

  const { requestingUser, curation, transformation } = await curationGetInvoke({
    requestingUserId: req.sub!,
    curationId: id
  });

  let validatedCuration: TransformationCurationModel;
  try {
    validatedCuration = validate(curation, TransformationCurationCommitSchema);
  } catch (error) {
    throw new ModelValidationError((error as Error).message);
  }

  let emailSubject: string;
  let emailNotification: TemplateMessageResult;
  let committedCuration: TransformationCurationModel;

  if (validatedCuration.publish) {
    committedCuration = await handlePublish(transformation, validatedCuration, requestingUser);

    emailSubject = 'Your transformation has been published!';
    emailNotification = createCuratedPublishMessage({
      TRANSFORMATION_NAME: transformation.transformation_obj.basic_information?.producing_species_name ?? '',
      TRANSFORMATION_ID: transformation.id_transformation,
      WEBSITE_URL
    });
  } else {
    committedCuration = await handleNotPublish(transformation.id_transformation, validatedCuration, requestingUser);

    emailSubject = 'Your transformation has been curated!';
    emailNotification = createCuratedNoPublishMessage({
      TRANSFORMATION_NAME: transformation.transformation_obj.basic_information?.producing_species_name ?? '',
      TRANSFORMATION_ID: transformation.id_transformation,
      WEBSITE_URL
    });
  }

  await sendEmail({
    toAddress: transformation.author.email,
    subject: emailSubject,
    htmlMessage: emailNotification.html,
    textMessage: emailNotification.text
  });

  return new LambdaResponseBuilder()
    .withData(committedCuration)
    .withStatusCode(HttpStatus.CREATED)
    .build();
};

export default handler;
