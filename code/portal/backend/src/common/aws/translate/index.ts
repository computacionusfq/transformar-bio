/* eslint-disable max-params */
import { Translate, Comprehend, AWSError } from 'aws-sdk';
import { isUri } from '@common/utils/string';

const accessKeyId = process.env.AWS_TRANSLATE_ACCESS_KEY_ID!;
const secretAccessKey = process.env.AWS_TRANSLATE_SECRET_ACCESS_KEY!;
const region = process.env.AWS_STACK_REGION!;

const translateApiVersion: Translate.Types.apiVersion = '2017-07-01';
const comprehendApiVersion: Comprehend.Types.apiVersion = '2017-11-27';

const translate = new Translate({ accessKeyId, secretAccessKey, region, apiVersion: translateApiVersion });
const comprehend = new Comprehend({ accessKeyId, secretAccessKey, region, apiVersion: comprehendApiVersion });

export const SUPPORTED_LOCALES = ['en', 'es', 'pt'] as const;
export type SupportedLocale = typeof SUPPORTED_LOCALES[number];
export type ForEachLocale<T> = {
  [k in SupportedLocale]: T
}

export const inferTextLanguage = (text: string): Promise<string> => {
  return new Promise((resolve, reject) => {
    const params: Comprehend.Types.DetectDominantLanguageRequest = {
      Text: text
    };

    comprehend.detectDominantLanguage(params, (error: AWSError, response: Comprehend.Types.DetectDominantLanguageResponse) => {
      if (error) {
        return reject(error);
      }

      if (!response.Languages || response.Languages.length < 1) {
        return reject(new Error('No dominant language was detected.'));
      }

      const [dominantLanguage] = response.Languages.sort((a, b) => b.Score! - a.Score!);
      return resolve(dominantLanguage.LanguageCode!);
    });
  });
};

export const translateText = (text: string, sourceLang: SupportedLocale, targetLang: SupportedLocale): Promise<string> => {
  if (isUri(text)) {
    return Promise.resolve(text);
  }

  return new Promise((resolve, reject) => {
    const params: Translate.Types.TranslateTextRequest = {
      Text: text,
      SourceLanguageCode: sourceLang,
      TargetLanguageCode: targetLang
    };

    translate.translateText(params, (error: AWSError, response: Translate.Types.TranslateTextResponse) => {
      if (error) {
        return reject(error);
      }
      return resolve(response.TranslatedText);
    });
  });
};

export const translateObject = async <T extends object>(obj: T, sourceLang: SupportedLocale, targetLang: SupportedLocale, fieldsToIgnore: string[] = []): Promise<T> => {
  const result: Record<string, unknown> = {};

  for (const key in obj) {
    const value: unknown = obj[key];
    let translatedValue;

    if (fieldsToIgnore.includes(key)) {
      result[key] = value;
      continue;
    }

    if (typeof value === 'string') {
      translatedValue = await translateText(value, sourceLang, targetLang);
    } else if (typeof value === 'object') {
      if (Array.isArray(value)) {
        translatedValue = await Promise.all(value.map((valueEntry) => {
          if (typeof valueEntry === 'string') {
            return translateText(valueEntry, sourceLang, targetLang);
          }
          if (typeof valueEntry === 'object') {
            return translateObject(valueEntry, sourceLang, targetLang, fieldsToIgnore);
          }
          return Promise.resolve(valueEntry);
        }));
      } else {
        translatedValue = await translateObject(value!, sourceLang, targetLang, fieldsToIgnore);
      }
    } else {
      translatedValue = value;
    }

    result[key] = translatedValue;
  }

  return result as T;
};

export const getCompletelyTranslatedObject = async <T extends object>(obj: T, sourceLang: SupportedLocale, fieldsToIgnore: string[] = []): Promise<ForEachLocale<T>> => {
  const translatedObjects: [SupportedLocale, T][] = await Promise.all(SUPPORTED_LOCALES.map(async (locale) => {
    if (sourceLang === locale) {
      return [locale, obj];
    }

    return [locale, await translateObject(obj, sourceLang, locale, fieldsToIgnore)];
  }));

  return translatedObjects.reduce((acc, [locale, translatedObject]) => {
    acc[locale] = translatedObject;
    return acc;
  }, {} as ForEachLocale<T>);
};
