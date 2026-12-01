/* eslint-disable max-statements */
import * as strings from '../../src/i18n/strings';
import { DEFAULT_LOCALE, AVAILABLE_LOCALES } from '../../src/i18n';

/*
  This script checks the proper use of {variable} in all strings to make sure they were not lost in translation.
*/

const PATTERN = /{\w+}/g;

const arrayShallowStrictEqual = (arr1, arr2) => {
  if (arr1.length !== arr2.length) {
    return false;
  }

  for (let i = 0; i < arr1.length; i++) {
    if (arr1[i] !== arr2[i]) {
      return false;
    }
  }

  return true;
};

const main = async () => {
  const sourceObject = strings[DEFAULT_LOCALE];
  const translatedLangs = Object.keys(AVAILABLE_LOCALES).filter((lang) => lang !== DEFAULT_LOCALE);

  let errored = false;

  const errorLog = (text) => {
    console.error(text);
    errored = true;
  };

  for (const lang of translatedLangs) {
    const translatedObject = strings[lang];

    console.log(`\n--- Checking strings for language ${lang}...`);

    Object.keys(sourceObject).forEach((key) => {
      const sourceText = sourceObject[key];
      const translatedText = translatedObject[key];

      const sourceMatch = sourceText.match(PATTERN);
      const translatedMatch = translatedText.match(PATTERN);

      if (!sourceMatch) {
        if (translatedMatch) {
          errorLog(`* No source match found but translated contained a match.`);
          errorLog(`\tFor key: ${key} - Translated match: ${translatedMatch}`);
        }

        return;
      }

      if (!translatedMatch) {
        errorLog(`* A source match found but translated text did not match.`);
        errorLog(`\tFor key: ${key} - Source match: ${sourceMatch}`);

        return;
      }

      if (!arrayShallowStrictEqual(sourceMatch, translatedMatch)) {
        errorLog(`* Source and translated matches are not the same.`);
        errorLog(`\tFor key: ${key} - Source match: ${sourceMatch} - Translated match: ${translatedMatch}`);
      }
    });
  }

  process.exit(errored ? 1 : 0);
};

main();
