const axios = require('axios');
const ProgressBar = require('progress');
const path = require('path');
const fs = require('fs');
const { args } = require('./args');
const { API_RESOURCE_NAMES, FILES_RESOURCE_NAMES, DEFAULT_PAUSE } = require('./constants');
const { fatalError, readJson, sleep } = require('../lib/utils');
const config = require('../config.json');

const resourcePostRequest = async (apiResource, data) => {
  try {
    await axios.post(`${config.API_URL}/resources/${apiResource}`, data, {
      headers: {
        Authorization: `Bearer ${config.TOKEN}`
      }
    });
  } catch (error) {
    console.error(error);
    console.error(error.response.data);
    process.exit(1);
  }
};

const main = async () => {
  if (!config || !config.API_URL || !config.TOKEN) {
    fatalError('Missing config.json file, or API_URL or TOKEN is not specified.');
  }

  const resourcesToUpload = args.all ? FILES_RESOURCE_NAMES : FILES_RESOURCE_NAMES.filter((res) => args[res]);

  if (!resourcesToUpload.length) {
    fatalError('At least one resource should be uploaded. Include the resource flag or the --all flag.');
  }

  const dataDirectory = path.join(__dirname, '../data');
  const files = (await fs.promises.readdir(dataDirectory))
    .filter((file) => file.endsWith('.json'))
    .map((file) => path.join(dataDirectory, file));
  const filesMap = FILES_RESOURCE_NAMES.reduce((acc, cur) => {
    const file = files.find((f) => f.endsWith(`${cur}.json`));
    if (!file) {
      fatalError(`Invalid entry ${cur} in FILES_RESOURCE_NAMES`);
    }

    return {
      ...acc,
      [cur]: file
    };
  }, {});

  for (let i = 0; i < resourcesToUpload.length; i++) {
    const resource = resourcesToUpload[i];
    console.log(`(${i + 1}/${resourcesToUpload.length}) Uploading ${resource}...`);

    const apiResource = API_RESOURCE_NAMES[resource];
    const file = filesMap[resource];
    const data = await readJson(file);

    const bar = new ProgressBar(':bar (:percent) -- Elapsed: :elapseds - ETA: :etas', { total: data.length });

    for (const entry of data) {
      try {
        await resourcePostRequest(apiResource, entry);
      } catch (error) {
        fatalError(error);
      }

      await sleep(DEFAULT_PAUSE);

      bar.tick();
    }
  }
};

main();
