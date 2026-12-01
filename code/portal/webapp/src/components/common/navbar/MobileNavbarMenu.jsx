import React from 'react';
import { Grid, Menu } from 'semantic-ui-react';
import { Link } from 'react-router-dom';
import { PUBLIC_ROUTES } from '../../../constants/routes';
import imagoTypeGreen from '../../../assets/logo/imagotype_green.svg';
import { FontAwesomeIcon } from '@fortawesome/react-fontawesome';
import PropTypes from 'prop-types';

const MobileNavbarMenu = ({ handleShow }) => {
  return (
    <Grid.Row only="tablet mobile" className="tablet-mobile-row-navbar">
      <Grid.Column>
        <Menu className="menu-navbar" color="grey" size="large" borderless>
          <Menu.Item as={Link} to={PUBLIC_ROUTES.home} header>
            <img
              className="green-logo"
              src={imagoTypeGreen}
              alt="green-logo"
            />
          </Menu.Item>
          <Menu.Item position="right" onClick={handleShow}>
            <FontAwesomeIcon icon="fa-solid fa-bars" />
          </Menu.Item>
        </Menu>
      </Grid.Column>
    </Grid.Row>
  );
};

MobileNavbarMenu.propTypes = {
  handleShow: PropTypes.func.isRequired
};

export default MobileNavbarMenu;
