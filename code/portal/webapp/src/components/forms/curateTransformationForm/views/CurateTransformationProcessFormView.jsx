import React, { Fragment } from 'react';
import PropTypes from 'prop-types';
import { Segment } from 'semantic-ui-react';
import { TransformationProcessFormView } from '../../transformationForm';
import AutoResizeTextArea from '../../../common/form/autoResizeTextArea';
import useLocale from '../../../../hooks/i18n';
import useFormHelper from '../../../../hooks/formHelper';

const FORM_LABEL = 'comment_transformation_process';

const CurateTransformationProcessFormView = ({ transformationForm, form }) => {
  const { t } = useLocale();
  const { handleChangeNoValidation, handleBlurValidate, resolveError } =
    useFormHelper(form);
  const { getValues } = form;

  return (
    <Fragment>
      <TransformationProcessFormView
        renderAs={Segment}
        editable={false}
        form={transformationForm}
      />

      <AutoResizeTextArea
        name={FORM_LABEL}
        id={FORM_LABEL}
        label={t(
          'curate_contribution.form.comment_transformation_process.label'
        )}
        onChange={handleChangeNoValidation}
        onBlur={handleBlurValidate}
        error={resolveError(FORM_LABEL)}
        defaultValue={getValues(FORM_LABEL)}
      />
    </Fragment>
  );
};

CurateTransformationProcessFormView.propTypes = {
  transformationForm: PropTypes.shape({
    formState: PropTypes.shape({
      isSubmitting: PropTypes.bool
    }),
    handleSubmit: PropTypes.func,
    getValues: PropTypes.func
  }).isRequired,
  form: PropTypes.shape({
    formState: PropTypes.shape({
      isSubmitting: PropTypes.bool
    }),
    handleSubmit: PropTypes.func,
    getValues: PropTypes.func
  }).isRequired
};

export default CurateTransformationProcessFormView;
