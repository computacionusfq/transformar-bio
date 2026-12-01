export const splitObjectByKeys = (obj: Record<string, unknown>, keys: string[]): object[] => {
  return Object.keys(obj).reduce((acc: Record<string, unknown>[], key) => {
    const index = keys.includes(key) ? 0 : 1;
    acc[index][key] = obj[key];
    return acc;
  }, [{}, {}]);
};

export const isObjectEmpty = (obj: Record<string, unknown>): boolean => {
  return Object.keys(obj).length < 1;
};

export const nestObjectByDotNotation = (obj: object): object => {
  return Object.entries(obj).reduce((result, [key, value]) => {
    const indexOfDot = key.indexOf('.');

    if (indexOfDot > 0) {
      const leftKey = key.slice(0, indexOfDot);
      const rightKey = key.slice(indexOfDot + 1);
      const oldLeftValue = result[leftKey] as object ?? {};

      result[leftKey] = nestObjectByDotNotation({
        ...oldLeftValue,
        [rightKey]: value
      });
    } else {
      if (value && typeof value === 'object' && !Array.isArray(value)) {
        result[key] = nestObjectByDotNotation(value as Record<string, unknown>);
      } else {
        result[key] = value;
      }
    }

    return result;
  }, {} as Record<string, unknown>);
};

export const mergeBaselineObjectByProperties = <T extends object>(arr: T[], propertiesToMerge: (keyof T)[]): T => {
  if (arr.length < 1) {
    throw new Error('Object array must contain at least one element.');
  }

  const [baseline] = arr;
  const baselineKeys = Object.keys(baseline);

  for (const prop of propertiesToMerge) {
    if (!baselineKeys.includes(prop as string)) {
      throw new Error(`Property ${prop.toString()} does not exist in baseline object.`);
    }
  }

  const mergedPropertiesObj = Object.fromEntries(propertiesToMerge.map((prop) => {
    return [prop, arr.map((obj) => obj[prop])];
  }));

  return {
    ...baseline,
    ...mergedPropertiesObj
  };
};
