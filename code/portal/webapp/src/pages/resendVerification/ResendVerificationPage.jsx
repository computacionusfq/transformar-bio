import React from 'react';
import { Container, Segment } from 'semantic-ui-react';
import useLocale from '../../hooks/i18n';
import useTitle from '../../hooks/title';
import ResendVerificationForm from '../../components/forms/resendVerificationForm';

const ResendVerificationPage = () => {
  const { t } = useLocale();
  useTitle(t('page_titles.resend_verification'));

  return (
    <Container text>
      <Segment>
        <h1>{t('resend_verification.header')}</h1>
        <p>{t('resend_verification.description')}</p>

        <ResendVerificationForm />
      </Segment>
    </Container>
  );
};

export default ResendVerificationPage;
