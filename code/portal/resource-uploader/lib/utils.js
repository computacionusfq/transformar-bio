const fs = require('fs');
const path = require('path');

const sleep = (time) => {
  return new Promise((resolve) => {
    setTimeout(resolve, time);
  });
};

const removeInvisibleSpaces = (s) => {
  return s.replace(/[\u200B-\u200D\uFEFF]/g, '');
};

const saveJson = async (absoluteFilename, json) => {
  const directory = path.dirname(absoluteFilename);
  const data = removeInvisibleSpaces(JSON.stringify(json, null, 2));
  await fs.promises.mkdir(directory, { recursive: true });
  await fs.promises.writeFile(absoluteFilename, data);
};

const readJson = async (absoluteFilename) => {
  const data = await fs.promises.readFile(absoluteFilename);
  return JSON.parse(data);
};

const fatalError = (message) => {
  console.error(message);
  process.exit(1);
};

module.exports = {
  sleep,
  saveJson,
  readJson,
  fatalError
};
