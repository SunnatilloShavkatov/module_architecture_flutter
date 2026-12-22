import 'package:auth/src/data/datasource/auth_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockNetworkProvider extends Mock implements NetworkProvider;

void main() {
  late AuthRemoteDataSourceImpl dataSource;
  late _MockNetworkProvider mockNetwork;

  setUpAll(() {
    registerFallbackValue(RMethodTypes.post);
  });

  setUp(() {
    mockNetwork = _MockNetworkProvider();
    dataSource = AuthRemoteDataSourceImpl(mockNetwork);
    when(() => mockNetwork.locale).thenReturn('en');
    when(() => mockNetwork.setAccessToken(any())).thenReturn(null);
  });

  group('AuthRemoteDataSourceImpl', () {
    test('login returns UserModel on success', () async {
      when(
        () => mockNetwork.fetchMethod<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          methodType: any(named: 'methodType'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: {'id': 1, 'email': 't@t.com', 'token': 's'},
          statusCode: 200,
        ),
      );

      final result = await dataSource.login(email: 't@t.com', password: 'p');
      expect(result.id, 1);
      verify(() => mockNetwork.setAccessToken('s')).called(1);
    });

    test('otpLogin returns UserModel on success', () async {
      when(
        () => mockNetwork.fetchMethod<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          methodType: any(named: 'methodType'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          data: {'id': 1, 'email': 't@t.com', 'token': 's'},
          statusCode: 200,
        ),
      );

      final result = await dataSource.otpLogin(code: '123456');
      expect(result.id, 1);
      verify(() => mockNetwork.setAccessToken('s')).called(1);
    });
    group('Error handling', () {
      test('login throws ServerException on error', () {
        when(
          () => mockNetwork.fetchMethod<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            methodType: any(named: 'methodType'),
          ),
        ).thenThrow(const ServerException(message: 'Error', statusCode: 500));

        expect(() => dataSource.login(email: 't@t.com', password: 'p'), throwsA(isA<ServerException>()));
      });

      void stubError(Object error) => when(
        () => mockNetwork.fetchMethod<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
          methodType: any(named: 'methodType'),
        ),
      ).thenThrow(error);

      Matcher throwsServerException(String key) => throwsA(
        isA<ServerException>().having((e) => e.message, 'message', LocalizedMessages.instance.tr(key, locale: 'en')),
      );

      test('login maps FormatException, TypeError and other errors', () async {
        Future<void> login() => dataSource.login(email: 't@t.com', password: 'p');

        stubError(const FormatException('Bad format'));
        await expectLater(login(), throwsServerException(LocalizationKeys.formatException));

        stubError(TypeError());
        await expectLater(login(), throwsServerException(LocalizationKeys.typeError));

        stubError(StateError('boom'));
        await expectLater(login(), throwsServerException(LocalizationKeys.unknownError));
      });

      test('otpLogin maps FormatException, TypeError and other errors', () async {
        Future<void> otpLogin() => dataSource.otpLogin(code: '123456');

        stubError(const FormatException('Bad format'));
        await expectLater(otpLogin(), throwsServerException(LocalizationKeys.formatException));

        stubError(TypeError());
        await expectLater(otpLogin(), throwsServerException(LocalizationKeys.typeError));

        stubError(StateError('boom'));
        await expectLater(otpLogin(), throwsServerException(LocalizationKeys.unknownError));
      });

      test('otpLogin rethrows ServerException and sets no token', () async {
        const exception = ServerException(message: 'Error', statusCode: 500);
        stubError(exception);

        await expectLater(dataSource.otpLogin(code: '123456'), throwsA(same(exception)));
        verifyNever(() => mockNetwork.setAccessToken(any()));
      });
    });
  });
}
