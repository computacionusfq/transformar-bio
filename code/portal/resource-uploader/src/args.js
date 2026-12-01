const parseArgs = require('minimist');
const { FILES_RESOURCE_NAMES } = require('./constants');

const argv = parseArgs(process.argv.slice(2), {
  boolean: [...FILES_RESOURCE_NAMES, 'all']
});

module.exports = {
  args: argv
};
