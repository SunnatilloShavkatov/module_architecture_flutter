import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/data/datasource/profile_api_paths.dart';
import 'package:profile/src/data/datasource/profile_remote_data_source.dart';
import 'package:profile/src/data/models/profile_user_model.dart';

class _MockNetworkProvider extends Mock implements NetworkProvider;

Matcher _throwsServerException(String key) => throwsA(
  isA<ServerException>().having((e) => e.message, 'message', LocalizedMessages.instance.tr(key, locale: 'en')),
);

void main() {
  late ProfileRemoteDataSource dataSource;
  late _MockNetworkProvider mockNetworkProvider;

  const Map<String, dynamic> tBody = {
    'username': 'johndoe',
    'firstName': 'John',
    'lastName': 'Doe',
    'phone': '+998900000000',
    'specialization': 'Barber',
  };
  const tUser = ProfileUserModel(id: 1, email: 'user@test.com', firstName: 'John', lastName: 'Doe', role: 'CLIENT');

  When<Future<Response<Map<String, dynamic>>>> whenGet() => when(
    () => mockNetworkProvider.fetchMethod<Map<String, dynamic>>(ProfileApiPaths.getMe, methodType: RMethodTypes.get),
  );

  When<Future<Response<dynamic>>> whenPut() => when(
    () => mockNetworkProvider.fetchMethod<dynamic>(ProfileApiPaths.profile, methodType: RMethodTypes.put, data: tBody),
  );

  void stubGet(Map<String, dynamic>? data) =>
      whenGet().thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: data));

  Future<ProfileUserModel> updateProfile() => dataSource.updateProfile(
    username: 'johndoe',
    firstName: 'John',
    lastName: 'Doe',
    phone: '+998900000000',
    specialization: 'Barber',
  );

  setUp(() {
    mockNetworkProvider = _MockNetworkProvider();
    when(() => mockNetworkProvider.locale).thenReturn('en');
    dataSource = ProfileRemoteDataSourceImpl(mockNetworkProvider);
  });

  group('getProfileUser', () {
    test('maps the response', () async {
      stubGet(tUser.toMap());

      expect(await dataSource.getProfileUser(), tUser);
    });

    test('returns default values when data is null', () async {
      stubGet(null);

      expect(await dataSource.getProfileUser(), ProfileUserModel.fromMap(const {}));
    });

    test('maps a wrong field type to ServerException', () async {
      stubGet(const {'userId': 'not a number'});

      await expectLater(dataSource.getProfileUser, _throwsServerException(LocalizationKeys.typeError));
    });
  });

  group('updateProfile', () {
    test('sends the new values, then returns the user loaded from the server', () async {
      whenPut().thenAnswer((_) async => Response<dynamic>(requestOptions: RequestOptions()));
      stubGet(tUser.toMap());

      expect(await updateProfile(), tUser);
      verifyInOrder([
        () => mockNetworkProvider.fetchMethod<dynamic>(
          ProfileApiPaths.profile,
          methodType: RMethodTypes.put,
          data: tBody,
        ),
        () =>
            mockNetworkProvider.fetchMethod<Map<String, dynamic>>(ProfileApiPaths.getMe, methodType: RMethodTypes.get),
      ]);
    });

    test('does not load the user when the update fails', () async {
      whenPut().thenThrow(const ServerException(message: 'Phone is taken', statusCode: 409));

      await expectLater(updateProfile, throwsA(isA<ServerException>()));
      verifyNever(
        () =>
            mockNetworkProvider.fetchMethod<Map<String, dynamic>>(ProfileApiPaths.getMe, methodType: RMethodTypes.get),
      );
    });
  });

  final Map<String, (void Function(Object error), Future<ProfileUserModel> Function())> requests = {
    'getProfileUser': ((error) => whenGet().thenThrow(error), () => dataSource.getProfileUser()),
    'updateProfile': ((error) => whenPut().thenThrow(error), updateProfile),
  };

  for (final MapEntry(key: name, value: (stubError, request)) in requests.entries) {
    group('$name error handling', () {
      test('rethrows ServerException unchanged', () async {
        const exception = ServerException(message: 'Unavailable', statusCode: 503);
        stubError(exception);

        await expectLater(request, throwsA(same(exception)));
      });

      test('rethrows other exceptions unchanged', () async {
        final exception = Exception('Unexpected');
        stubError(exception);

        await expectLater(request, throwsA(same(exception)));
      });

      test('maps FormatException to ServerException', () async {
        stubError(const FormatException('Bad format'));

        await expectLater(request, _throwsServerException(LocalizationKeys.formatException));
      });

      test('maps other errors to ServerException', () async {
        stubError(StateError('Broken'));

        await expectLater(request, _throwsServerException(LocalizationKeys.unknownError));
      });
    });
  }
}
