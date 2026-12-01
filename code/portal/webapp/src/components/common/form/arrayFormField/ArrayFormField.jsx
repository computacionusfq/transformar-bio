import React, { useState } from 'react';
import PropTypes from 'prop-types';
import { Form, Icon, Popup, Segment } from 'semantic-ui-react';
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import useLocale from '../../../../hooks/i18n';
import { KEYCODES } from '../../../../constants/codes';

const ArrayFormField = ({ label, id, name, hint, hintExample }) => {
  const { t } = useLocale();
  const [currentValue, setCurrentValue] = useState('');
  const [values, setValues] = useState([]);

  const handleAdd = () => {
    if (!currentValue) {
      return;
    }

    setValues([...values, currentValue]);
    setCurrentValue('');
  };

  const handleRemove = (index) => {
    const newValues = [...values];
    newValues.splice(index, 1);

    setValues(newValues);
  };

  const handleInputChange = (_, { value }) => {
    setCurrentValue(value);
  };

  const handleAddWithEnterKey = (e) => {
    if (e.keyCode === KEYCODES.ENTER) {
      e.preventDefault();
      handleAdd();
    }
  };

  const handleItemClick = (index) => () => {
    handleRemove(index);
  };

  const handleItemRemoveWithSpaceKey = (index) => (e) => {
    if (e.keyCode === KEYCODES.SPACE) {
      e.preventDefault();
      handleRemove(index);
    }
  };

  return (
    <div className="array-form-field field">
      <label>{label}</label>
      {hint && (
        <Popup trigger={<Icon name="help circle" />} position="right center">
          <p>{hint}</p>
          {hintExample && <p>{hintExample}</p>}
        </Popup>
      )}
      <div className="array-form-field-input">
        <Form.Input
          onKeyDown={handleAddWithEnterKey}
          onChange={handleInputChange}
          value={currentValue}
          id={id}
          name={name}
        />
        <Form.Button className="add-btn" type="button" onClick={handleAdd}>
          {t('form.array_form_field.add')}
        </Form.Button>
      </div>
      {
        values.length > 0 &&
        <Segment.Group raised>
          {
            values.map((value, index) => (
              <Segment
                tabIndex="0"
                role="button"
                key={index}
                onKeyDown={handleItemRemoveWithSpaceKey(index)}
              >
                <FontAwesomeIcon icon="fa-solid fa-x" onClick={handleItemClick(index)} />
                {value}
              </Segment>
            ))
          }
        </Segment.Group>
      }
    </div>
  );
};

ArrayFormField.propTypes = {
  label: PropTypes.string.isRequired,
  id: PropTypes.string.isRequired,
  name: PropTypes.string.isRequired,
  hint: PropTypes.string,
  hintExample: PropTypes.string
};

ArrayFormField.defaultProps = {
  hint: null,
  hintExample: null
};


export default ArrayFormField;
