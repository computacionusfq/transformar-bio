import fs from 'fs';
import path from 'path';
import yml from 'yaml';
import documentation from '../documentation';
import * as Schemas from '../schemas';
import { generateTags } from './openapi/tags';
import { generateGroups } from './openapi/groups';
import { generatePaths } from './openapi/paths';
import { generateComponents } from './openapi/components';

/*
  This documentation generator tries to follow as much as possible the OpenAPI specification that can be
  found here: https://swagger.io/specification/
  It is far from perfect and may need some revisions once new requirements pop up.
*/

export const generateSpec = () => {
  return {
    openapi: documentation.metadata.openapi,
    servers: documentation.metadata.servers,
    info: documentation.info,
    tags: generateTags(documentation),
    'x-tagGroups': generateGroups(documentation),
    paths: generatePaths(documentation),
    components: generateComponents(Schemas)
  };
};

export const generateSpecFile = (data: object, filePath: string) => {
  const ymlString = yml.stringify(data);

  const dirname = path.dirname(filePath);
  fs.mkdirSync(dirname, { recursive: true });
  fs.writeFileSync(filePath, ymlString, { encoding: 'utf-8' });
};
