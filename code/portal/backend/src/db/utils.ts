export const optional = (name: string) => {
  return {
    name,
    skip: (col: { exists: boolean }) => {
      return !col.exists;
    }
  };
};
