import 'package:core/src/error/failure.dart';
import 'package:core/src/error/server_error.dart';
import 'package:core/src/l10n/localized_messages.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String text(String key, {String locale = 'en'}) => LocalizedMessages.instance.tr(key, locale: locale);

  ServerException convert(DioExceptionType type, {int? statusCode, Object? data, String locale = 'en'}) {
    final options = RequestOptions(headers: {'language': locale});
    return ServerException.withException(
      error: DioException(
        type: type,
        requestOptions: options,
        response: statusCode == null
            ? null
            : Response<Object?>(requestOptions: options, statusCode: statusCode, data: data),
      ),
    );
  }

  group('ServerException.withException', () {
    for (final (statusCode, key) in const [
      (401, LocalizationKeys.tokenExpired),
      (403, LocalizationKeys.tokenExpired),
      (404, LocalizationKeys.notFound),
      (413, LocalizationKeys.requestEntityTooLarge),
      (502, LocalizationKeys.serverError),
      (503, LocalizationKeys.serverError),
    ]) {
      test('$statusCode becomes "$key" whatever the body says', () {
        final exception = convert(DioExceptionType.badResponse, statusCode: statusCode, data: 'internal details');

        expect(exception.message, text(key));
        expect(exception.statusCode, statusCode);
      });
    }

    for (final (type, key) in const [
      (DioExceptionType.connectionError, LocalizationKeys.connectionError),
      (DioExceptionType.connectionTimeout, LocalizationKeys.connectionTimeout),
      (DioExceptionType.sendTimeout, LocalizationKeys.sendTimeout),
      (DioExceptionType.receiveTimeout, LocalizationKeys.receiveTimeout),
      (DioExceptionType.transformTimeout, LocalizationKeys.transformTimeout),
      (DioExceptionType.badCertificate, LocalizationKeys.badCertificate),
      (DioExceptionType.cancel, LocalizationKeys.tokenExpired),
      (DioExceptionType.unknown, LocalizationKeys.somethingWrong),
    ]) {
      test('${type.name} without a response becomes "$key" with status 500', () {
        final exception = convert(type);

        expect(exception.message, text(key));
        expect(exception.statusCode, 500);
      });
    }

    for (final (label, data, message) in <(String, Object?, String)>[
      ('a text body', 'Card is blocked', 'Card is blocked'),
      (
        'an errors map',
        <String, dynamic>{
          'errors': {'message': 'Wrong code'},
        },
        'Wrong code',
      ),
      (
        'an errors list of maps',
        <String, dynamic>{
          'errors': [
            {'message': 'First'},
            {'message': 'Second'},
          ],
        },
        'First',
      ),
      (
        'an errors list of texts',
        <String, dynamic>{
          'errors': ['First', 'Second'],
        },
        'First',
      ),
      ('a body without errors', <String, dynamic>{'ok': false}, text(LocalizationKeys.somethingWrong)),
      ('an empty body', null, text(LocalizationKeys.somethingWrong)),
    ]) {
      test('400 takes the message from $label', () {
        final exception = convert(DioExceptionType.badResponse, statusCode: 400, data: data);

        expect(exception.message, message);
        expect(exception.statusCode, 400);
      });
    }

    test('500 takes the description from the body', () {
      final exception = convert(DioExceptionType.badResponse, statusCode: 500, data: {'description': 'Maintenance'});

      expect(exception.message, 'Maintenance');
      expect(exception.statusCode, 500);
    });

    test('500 without a readable body becomes the server error text', () {
      final exception = convert(DioExceptionType.badResponse, statusCode: 500, data: '<html></html>');

      expect(exception.message, text(LocalizationKeys.serverError));
    });

    test('uses the language of the request', () {
      final exception = convert(DioExceptionType.badResponse, statusCode: 404, locale: 'ru');

      expect(exception.message, text(LocalizationKeys.notFound, locale: 'ru'));
    });
  });

  test('localized factories translate their message', () {
    expect(ServerException.typeError(locale: 'en').message, text(LocalizationKeys.typeError));
    expect(ServerException.formatException(locale: 'ru').message, text(LocalizationKeys.formatException, locale: 'ru'));
    expect(ServerException.unknownError(locale: 'uz').message, text(LocalizationKeys.unknownError, locale: 'uz'));
    expect(
      ServerException.withLocaleException(message: LocalizationKeys.canceled, locale: 'en').message,
      text(LocalizationKeys.canceled),
    );
  });

  test('failure keeps the message and status code', () {
    expect(
      const ServerException(message: 'Oops', statusCode: 400).failure,
      const ServerFailure(message: 'Oops', statusCode: 400),
    );
    expect(const ServerException().failure, const ServerFailure(message: ''));
  });
}
