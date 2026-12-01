import React from 'react';
import kai from '../../assets/avatars/kai.webp';
import martin from '../../assets/avatars/martin.webp';
import rob from '../../assets/avatars/rob.webp';
import katrina from '../../assets/avatars/katrina.webp';
import jorge from '../../assets/avatars/jorge.webp';
import paz from '../../assets/avatars/paz.webp';
import TeamMember from './TeamMember';
import useLocale from '../../hooks/i18n';

const HomeTeam = () => {
  const { t } = useLocale();
  return (
    <div className="home-page__fifth-section">
      <h2 className="home-page__header-secondary fifth-section__header">
        {t('home.fifth_section.header')}
      </h2>
      <p className="home-page__subheader fifth-section__subheader">
        {t('home.fifth_section.subheader')}
      </p>
      <div className="fifth-section-team">
        <div className="team__row">
          <TeamMember name={t('home.fifth_section.team.user.1.name')} avatar={kai} position={t('home.fifth_section.team.user.1.position')} />
          <TeamMember name={t('home.fifth_section.team.user.2.name')} avatar={martin} position={t('home.fifth_section.team.user.2.position')} />
          <TeamMember name={t('home.fifth_section.team.user.3.name')} avatar={rob} position={t('home.fifth_section.team.user.3.position')} />
        </div>

        <div className="team__row">
          <TeamMember name={t('home.fifth_section.team.user.4.name')} avatar={katrina} position={t('home.fifth_section.team.user.4.position')} />
          <TeamMember name={t('home.fifth_section.team.user.5.name')} avatar={jorge} position={t('home.fifth_section.team.user.5.position')} />
          <TeamMember name={t('home.fifth_section.team.user.6.name')} avatar={paz} position={t('home.fifth_section.team.user.6.position')} />
        </div>
      </div>
    </div>
  );
};

export default HomeTeam;
