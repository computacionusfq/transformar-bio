import React from 'react';
import PropTypes from 'prop-types';
import { Form, Icon, Popup } from 'semantic-ui-react';

const PopupFormFieldInput = ({
  id,
  name,
  label,
  hint,
  hintExample,
  ...props
}) => {
  return (
    <Form.Field>
      <div className="field hint-container">
        <label htmlFor={id}>{label}</label>
        <Popup trigger={<Icon name="help circle" />} position="right center">
          <p>{hint}</p>
          {hintExample && <p>{hintExample}</p>}
        </Popup>
      </div>
      <Form.Input id={id} name={name} fluid {...props} />
    </Form.Field>
  );
};

PopupFormFieldInput.propTypes = {
  label: PropTypes.string.isRequired,
  id: PropTypes.string.isRequired,
  name: PropTypes.string.isRequired,
  hint: PropTypes.string.isRequired,
  hintExample: PropTypes.string
};

PopupFormFieldInput.defaultProps = {
  hintExample: null
};

export default PopupFormFieldInput;
