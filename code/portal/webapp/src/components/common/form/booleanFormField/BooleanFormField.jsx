import React, { useState } from 'react';
import PropTypes from 'prop-types';
import { Form, Icon, Popup } from 'semantic-ui-react';
import useLocale from '../../../../hooks/i18n';

const BooleanFormField = ({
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
    handleChange(true);
  };

  const handleNo = () => {
    handleChange(false);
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
            checked={value === true}
            onChange={handleYes}
            error={error}
            disabled={disabled}
          />

          <Form.Radio
            label={noLabel || t('form.boolean_form_field.default.no')}
            checked={value === false}
            onChange={handleNo}
            error={error}
            disabled={disabled}
          />
        </div>
      </Form.Group>
    </Form.Field>
  );
};

BooleanFormField.propTypes = {
  label: PropTypes.string.isRequired,
  id: PropTypes.string.isRequired,
  onChange: PropTypes.func.isRequired,
  name: PropTypes.string.isRequired,
  yesLabel: PropTypes.string,
  noLabel: PropTypes.string,
  hint: PropTypes.string,
  hintExample: PropTypes.string,
  error: PropTypes.string,
  defaultValue: PropTypes.bool,
  disabled: PropTypes.bool
};

BooleanFormField.defaultProps = {
  yesLabel: null,
  noLabel: null,
  hint: null,
  hintExample: null,
  error: null,
  defaultValue: null,
  disabled: false
};

export default BooleanFormField;
