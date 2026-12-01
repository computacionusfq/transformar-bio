import { applyTemplate } from './templating';

describe('Templating', () => {
  describe('applyTemplate()', () => {
    it('should replace template with provided values object.', () => {
      const template = 'THIS IS MY COOL %%TEMPLATE%%.';
      const result = applyTemplate(template, {
        TEMPLATE: 'and awesome string'
      });

      expect(result).toBe('THIS IS MY COOL and awesome string.');
    });

    it('should replace template with multiple provided values object.', () => {
      const template = 'THIS IS MY COOL %%TEMPLATE%% and %%TEMPLATE2%%.';
      const result = applyTemplate(template, {
        TEMPLATE: 'and awesome string',
        TEMPLATE2: 123
      });

      expect(result).toBe('THIS IS MY COOL and awesome string and 123.');
    });

    it('should leave template if no corresponding value is found.', () => {
      const template = 'THIS IS MY COOL %%TEMPLATE%%.';
      const result = applyTemplate(template, {
        VALUE: 'and awesome string'
      });

      expect(result).toBe('THIS IS MY COOL %%TEMPLATE%%.');
    });
  });
});
