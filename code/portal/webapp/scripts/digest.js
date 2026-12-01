import * as strings from '../src/i18n/strings';
import { DEFAULT_LOCALE, AVAILABLE_LOCALES } from '../src/i18n';

const KEY_SEPARATOR = process.env.hasOwnProperty('KEY_SEPARATOR') ? process.env.KEY_SEPARATOR : ', ';
const ERROR_EXIT = process.env.hasOwnProperty('ERROR_EXIT') ? process.env.ERROR_EXIT === 'true' : true;

const mainStrings = strings[DEFAULT_LOCALE];
const altLocales = Object.keys(AVAILABLE_LOCALES).filter((locale) => locale !== DEFAULT_LOCALE);

const mainStringKeys = Object.keys(mainStrings);
const altStringKeysByLocale = altLocales.reduce((acc, locale) => {
  return {
    ...acc,
    [locale]: Object.keys(strings[locale])
  };
}, {});

const missingStringKeysByLocale = altLocales.reduce((acc, locale) => {
  const stringKeys = altStringKeysByLocale[locale];

  return {
    ...acc,
    [locale]: mainStringKeys.filter((key) => !stringKeys.includes(key))
  };
}, {});
const equalToMainStringKeysByLocale = altLocales.reduce((acc, locale) => {
  const stringKeys = altStringKeysByLocale[locale];

  return {
    ...acc,
    [locale]: stringKeys.filter((key) => {
      const localeMessage = strings[locale][key];
      const mainMessage = mainStrings[key];

      return localeMessage === mainMessage;
    })
  };
}, {});
const extraStringKeysByLocale = altLocales.reduce((acc, locale) => {
  const stringKeys = altStringKeysByLocale[locale];

  return {
    ...acc,
    [locale]: stringKeys.filter((key) => !mainStringKeys.includes(key))
  };
}, {});

let atLeastSomethingWrong = false;

const printDigestEntry = (keys, name, isError) => {
  if (keys.length) {
    const warningDisclaimer = isError ? '' : 'These are simply warnings, a change may not be required. ';

    console.log(`(*) There are ${keys.length} ${name}. ${warningDisclaimer}Which are:`);
    console.log(keys.join(KEY_SEPARATOR));
    console.log();

    if (isError) {
      atLeastSomethingWrong = true;
    }
  } else {
    console.log(`(*) No ${name} detected.\n`);
  }
};

altLocales.forEach((locale, index) => {
  const missingStringKeys = missingStringKeysByLocale[locale];
  const equalToMainStringKeys = equalToMainStringKeysByLocale[locale];
  const extraStringKeys = extraStringKeysByLocale[locale];

  const totalIssues = missingStringKeys.length + extraStringKeys.length;
  console.log(`- (${index + 1}) Digest for strings in ${locale}.js -- Number of actions to take: ${totalIssues}\n`);

  printDigestEntry(missingStringKeys, 'missing strings', true);
  printDigestEntry(equalToMainStringKeys, 'equal to main strings', false);
  printDigestEntry(extraStringKeys, 'extra strings that should be removed', true);
});

process.exit(
  ERROR_EXIT ?
    (atLeastSomethingWrong ? 1 : 0) :
    0
);
