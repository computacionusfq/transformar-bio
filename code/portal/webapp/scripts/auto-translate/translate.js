import axios from 'axios';
import fs from 'fs';
import path from 'path';
import * as strings from '../../src/i18n/strings';
import { DEFAULT_LOCALE, AVAILABLE_LOCALES } from '../../src/i18n';

/*
  This script uses the following service for translation: https://github.com/LibreTranslate/LibreTranslate
  It can be run locally inside Docker, this way we can avoid any rate limit on the public service.
*/


const API_URL = 'http://localhost:5000';

const translateText = async (text, fromLang, toLang) => {
  const response = await axios.post(`${API_URL}/translate`, {
    q: text,
    source: fromLang,
    target: toLang,
    format: 'text',
    api_key: ''
  });

  return response.data.translatedText;
};

const translateObject = async (obj, fromLang, toLang) => {
  const originalEntries = Object.entries(obj);
  const translatedEntries = [];

  for (const [key, value] of originalEntries) {
    translatedEntries.push([key, await translateText(value, fromLang, toLang)]);
  }

  return Object.fromEntries(translatedEntries);
};

const main = async () => {
  const sourceObject = strings[DEFAULT_LOCALE];
  const fromLang = DEFAULT_LOCALE;
  const toLangs = Object.keys(AVAILABLE_LOCALES).filter((lang) => lang !== DEFAULT_LOCALE);

  for (const lang of toLangs) {
    const translatedObject = await translateObject(sourceObject, fromLang, lang);
    await fs.promises.writeFile(path.join(__dirname, `./output/auto-${lang}.json`), JSON.stringify(translatedObject, null, 2));
    console.log(`Translated ${lang} object.`);
  }
};

main();
