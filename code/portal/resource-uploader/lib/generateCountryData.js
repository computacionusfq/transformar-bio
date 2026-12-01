const axios = require('axios');
const path = require('path');
const { saveJson } = require('./utils');

const COUNTRY_DATA_API_URL = 'https://restcountries.com/v3.1/all';

const getCountryData = async () => {
  const allCountries = (await axios.get(COUNTRY_DATA_API_URL)).data;

  return allCountries.map((country) => {
    return {
      en: {
        name: country.name.common,
        short_name: country.cca2
      },
      es: {
        name: country.translations.spa.common,
        short_name: country.cca2
      },
      pt: {
        name: country.translations.por.common,
        short_name: country.cca2
      }
    };
  });
};

const main = async () => {
  const absoluteFilename = path.join(__dirname, '../data/locations.json');

  const countries = await getCountryData();
  await saveJson(absoluteFilename, countries);
  console.log(`Saved country data in ${absoluteFilename}`);
};

main();
