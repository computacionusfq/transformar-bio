import React from 'react';
import useLocale from '../../hooks/i18n';
import BackButton from '../../components/common/backButton';
import { PUBLIC_ROUTES } from '../../constants/routes';
import useTitle from '../../hooks/title';

const ComingSoonPage = () => {
  const { t } = useLocale();
  useTitle(t('page_titles.coming_soon'));
  return (
    <div className="coming-soon">
      <div className="container">
        <p className="header">{t('coming_soon.header')}</p>
        <p className="subtitle">{t('coming_soon.subtitle')}</p>
        <BackButton
          linkTo={PUBLIC_ROUTES.home}
          text={t('coming_soon.back.btn')}
        />
      </div>
    </div>
  );
};

export default ComingSoonPage;
