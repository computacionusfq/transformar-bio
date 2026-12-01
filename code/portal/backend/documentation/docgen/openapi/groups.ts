import { DocumentationData } from '../../documentation';

export const generateGroups = (documentation: DocumentationData) => {
  if (!documentation.groups || !Object.keys(documentation.groups).length) {
    return [];
  }

  const tags = Object.values(documentation.groups).flat(1);
  const paths = Object.keys(documentation.paths);

  for (const tag of tags) {
    if (!paths.includes(tag)) {
      throw new Error(`${tag} is not a valid group member because no path exists with that name.`);
    }
  }

  const parsedGroups = Object.entries(documentation.groups).map(([group, tags]) => {
    return {
      name: group,
      tags
    };
  });

  const uncategorizedTags = paths.filter((path) => !tags.includes(path));
  if (uncategorizedTags.length) {
    parsedGroups.push({
      name: 'Uncategorized',
      tags: uncategorizedTags
    });
  }

  return parsedGroups;
};
