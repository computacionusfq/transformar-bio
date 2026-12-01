import React, { useState } from 'react';
import PropTypes from 'prop-types';
import { Form, Icon, Popup } from 'semantic-ui-react';
import useLocale from '../../../../hooks/i18n';

const YesNoFormField = ({
  label,
  id,
  onChange,
  yesLabel,
  noLabel,
  name,
  hint,
  hintExample,
  error,
  defaultValue,
  disabled
}) => {
  const { t } = useLocale();
  const [value, setValue] = useState(defaultValue);

  const handleChange = (newValue) => {
    setValue(newValue);
    onChange(null, { name, value: newValue });
  };

  const handleYes = () => {
    handleChange('yes');
  };

  const handleNo = () => {
    handleChange('no');
  };

  return (
    <Form.Field>
      <Form.Group className="yes-no-form-field" inline id={id}>
        <div className="field hint-container">
          <label htmlFor={id}>{label}</label>
          {hint && (
            <Popup trigger={<Icon name="help circle" />} position="right center">
              <p>{hint}</p>
              {hintExample && <p>{hintExample}</p>}
            </Popup>
          )}
        </div>

        <div className="radio-container">
          <Form.Radio
            label={yesLabel || t('form.boolean_form_field.default.yes')}
            checked={value === 'yes'}
            onChange={handleYes}
            error={error}
            disabled={disabled}
          />

          <Form.Radio
            label={noLabel || t('form.boolean_form_field.default.no')}
            checked={value === 'no'}
            onChange={handleNo}
            error={error}
            disabled={disabled}
          />
        </div>
      </Form.Group>
    </Form.Field>
  );
};

YesNoFormField.propTypes = {
  label: PropTypes.string.isRequired,
  id: PropTypes.string.isRequired,
  onChange: PropTypes.func.isRequired,
  name: PropTypes.string.isRequired,
  yesLabel: PropTypes.string,
  noLabel: PropTypes.string,
  hint: PropTypes.string,
  hintExample: PropTypes.string,
  error: PropTypes.string,
  defaultValue: PropTypes.oneOfType([PropTypes.string, PropTypes.arrayOf(PropTypes.string)]),
  disabled: PropTypes.bool
};

YesNoFormField.defaultProps = {
  yesLabel: null,
  noLabel: null,
  hint: null,
  hintExample: null,
  error: null,
  defaultValue: null,
  disabled: false
};

export default YesNoFormField;
