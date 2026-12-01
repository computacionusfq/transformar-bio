import React from 'react';
import PropTypes from 'prop-types';

const TeamMember = ({ avatar, name, position }) => {
  return (
    <div className="team__column">
      <img src={avatar} className="team__column__avatar" alt="profile avatar" />
      <h4 className="team__column__header">{name}</h4>
      <p className="home-page__text team__column__subheader">
        {position}
      </p>
    </div>
  );
};

TeamMember.propTypes = {
  avatar: PropTypes.string.isRequired,
  name: PropTypes.string.isRequired,
  position: PropTypes.string.isRequired
};

export default TeamMember;
