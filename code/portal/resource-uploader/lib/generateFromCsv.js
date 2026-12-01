const path = require('path');
const fs = require('fs');
const csv = require('csvdata');
const { saveJson } = require('./utils');
const { RESOURCE_CSV_OBJECT_KEYS } = require('../src/constants');

const generateJsonForCsv = async (objectKey, csvAbsoluteFilePath, jsonAbsoluteFilename) => {
  const data = await csv.load(csvAbsoluteFilePath, { log: false });
  const fixedData = data.map((entry) => {
    return Object.entries(entry).reduce((acc, [key, value]) => {
      return {
        ...acc,
        [key]: {
          [objectKey]: value
        }
      };
    }, {});
  });

  await saveJson(jsonAbsoluteFilename, fixedData);
};

const generateJsonForAllCsvs = async (csvDirectoryAbsolutePath, jsonDirectoryAbsolutePath) => {
  const files = await fs.promises.readdir(csvDirectoryAbsolutePath);
  const csvFiles = files.filter((file) => file.endsWith('.csv'));

  for (const file of csvFiles) {
    const resourceName = file.replace('.csv', '');
    const objectKey = RESOURCE_CSV_OBJECT_KEYS[resourceName];

    if (!objectKey) {
      throw new Error(`No object key found for ${resourceName}. Please update RESOURCE_CSV_OBJECT_KEYS in the constants file.`);
    }

    const csvAbsoluteFilePath = path.join(csvDirectoryAbsolutePath, file);
    const jsonAbsoluteFilename = path.join(jsonDirectoryAbsolutePath, file.replace('.csv', '.json'));
    await generateJsonForCsv(objectKey, csvAbsoluteFilePath, jsonAbsoluteFilename);
    console.log(`Saved resource data for ${file}`);
  }
};

const main = async () => {
  const csvDirectoryAbsolutePath = path.join(__dirname, '../csv');
  const jsonDirectoryAbsolutePath = path.join(__dirname, '../data');
  await generateJsonForAllCsvs(csvDirectoryAbsolutePath, jsonDirectoryAbsolutePath);
};

main();
