export const applyTemplate = (template: string, values: Record<string, unknown>): string => {
  return Object.entries(values).reduce((replacedTemplate, [key, value]) => {
    const regex = new RegExp(`%%${key}%%`, 'gi');

    if (regex.test(replacedTemplate)) {
      return replacedTemplate.replace(regex, value as string);
    }

    return replacedTemplate;
  }, template);
};
