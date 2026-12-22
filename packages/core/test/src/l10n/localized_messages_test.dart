import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocalizedMessages', () {
    const messages = LocalizedMessages.instance;

    for (final locale in const ['en', 'ru', 'uz']) {
      test('has a text for every error key in "$locale"', () {
        for (final key in const [
          LocalizationKeys.connectionError,
          LocalizationKeys.connectionTimeout,
          LocalizationKeys.sendTimeout,
          LocalizationKeys.receiveTimeout,
          LocalizationKeys.tokenExpired,
          LocalizationKeys.notFound,
          LocalizationKeys.serverError,
          LocalizationKeys.somethingWrong,
          LocalizationKeys.badCertificate,
          LocalizationKeys.requestEntityTooLarge,
          LocalizationKeys.canceled,
          LocalizationKeys.typeError,
          LocalizationKeys.formatException,
          LocalizationKeys.unknownError,
          LocalizationKeys.notAccessToken,
          LocalizationKeys.transformTimeout,
        ]) {
          expect(messages.tr(key, locale: locale), isNot(anyOf(key, isEmpty)), reason: key);
        }
      });
    }

    test('returns the key for an unknown key or locale', () {
      expect(messages.tr('missing', locale: 'en'), 'missing');
      expect(messages.tr(LocalizationKeys.notFound, locale: 'xx'), LocalizationKeys.notFound);
    });
  });
}
