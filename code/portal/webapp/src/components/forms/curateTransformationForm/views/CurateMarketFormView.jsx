import React, { Fragment } from 'react';
import PropTypes from 'prop-types';
import { Segment } from 'semantic-ui-react';
import { MarketFormView } from '../../transformationForm';
import AutoResizeTextArea from '../../../common/form/autoResizeTextArea';
import useLocale from '../../../../hooks/i18n';
import useFormHelper from '../../../../hooks/formHelper';

const TEXT_AREA_LABEL = 'comment_market';

const CurateMarketFormView = ({ transformationForm, form, currencies }) => {
  const { t } = useLocale();
  const { handleChangeNoValidation, handleBlurValidate, resolveError } = useFormHelper(form);
  const { getValues } = form;

  return (
    <Fragment>
      <MarketFormView
        renderAs={Segment}
        editable={false}
        form={transformationForm}
        currencies={currencies}
      />

      <AutoResizeTextArea
        name={TEXT_AREA_LABEL}
        id={TEXT_AREA_LABEL}
        label={t('curate_contribution.form.comment_market.label')}
        onChange={handleChangeNoValidation}
        onBlur={handleBlurValidate}
        error={resolveError(TEXT_AREA_LABEL)}
        defaultValue={getValues(TEXT_AREA_LABEL)}
      />
    </Fragment>
  );
};

CurateMarketFormView.propTypes = {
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
  }).isRequired,
  currencies: PropTypes.arrayOf(PropTypes.shape({
    id: PropTypes.number,
    name: PropTypes.string,
    unit: PropTypes.string
  })).isRequired
};

export default CurateMarketFormView;
