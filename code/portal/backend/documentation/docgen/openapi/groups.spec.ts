import { generateGroups } from './groups';
import { DocumentationData } from '../../documentation';

describe('Documentation: Docgen: OpenAPI: Groups', () => {
  describe('generateGroups()', () => {
    it('should throw if groups contain invalid paths.', () => {
      const data = {
        groups: {
          MyGroup: ['unknown']
        },
        paths: {
          MyPath: {}
        }
      } as unknown as DocumentationData;

      expect(() => {
        generateGroups(data);
      }).toThrow();
    });

    it('should return an empty array if no groups is provided.', () => {
      const dataUndefined = {
        paths: {
          MyPath: {}
        }
      } as unknown as DocumentationData;

      const dataEmpty = {
        groups: [],
        paths: {
          MyPath: {}
        }
      } as unknown as DocumentationData;

      expect(generateGroups(dataUndefined)).toStrictEqual([]);
      expect(generateGroups(dataEmpty)).toStrictEqual([]);
    });

    it('should generate valid groups.', () => {
      const data = {
        groups: {
          MyGroup: ['MyPath', 'MyOtherPath']
        },
        paths: {
          MyPath: {},
          MyOtherPath: {}
        }
      } as unknown as DocumentationData;

      expect(generateGroups(data)).toMatchObject([
        {
          name: 'MyGroup',
          tags: ['MyPath', 'MyOtherPath']
        }
      ]);
    });

    it('should generate an uncategorized group for paths not specified in any group.', () => {
      const data = {
        groups: {
          MyGroup: ['MyPath', 'MyOtherPath']
        },
        paths: {
          MyPath: {},
          MyOtherPath: {},
          AnotherPath: {}
        }
      } as unknown as DocumentationData;

      expect(generateGroups(data)).toMatchObject([
        {
          name: 'MyGroup',
          tags: ['MyPath', 'MyOtherPath']
        },
        {
          name: 'Uncategorized',
          tags: ['AnotherPath']
        }
      ]);
    });
  });
});
