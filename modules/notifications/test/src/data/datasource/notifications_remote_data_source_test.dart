import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notifications/src/data/datasource/notifications_api_paths.dart';
import 'package:notifications/src/data/datasource/notifications_remote_data_source.dart';

class _MockNetworkProvider extends Mock implements NetworkProvider;

void main() {
  late NotificationsRemoteDataSource dataSource;
  late _MockNetworkProvider mockNetworkProvider;

  setUp(() {
    mockNetworkProvider = _MockNetworkProvider();
    when(() => mockNetworkProvider.locale).thenReturn('en');
    dataSource = NotificationsRemoteDataSourceImpl(mockNetworkProvider);
  });

  test('getNotifications returns list of models on success', () async {
    when(
      () => mockNetworkProvider.fetchMethod<List<dynamic>>(
        NotificationsApiPaths.clientNotifications,
        methodType: RMethodTypes.get,
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(),
        data: [
          {'id': '1', 'title': 'Title 1', 'message': 'Msg 1', 'isRead': false, 'type': 'general'},
        ],
      ),
    );

    final result = await dataSource.getNotifications(page: 1);

    expect(result.length, 1);
    expect(result.first.id, '1');
    expect(result.first.title, 'Title 1');
  });

  test('getNotifications throws ServerException on FormatException', () {
    when(
      () => mockNetworkProvider.fetchMethod<List<dynamic>>(
        NotificationsApiPaths.clientNotifications,
        methodType: RMethodTypes.get,
        queryParameters: any(named: 'queryParameters'),
      ),
    ).thenThrow(const FormatException('Bad format'));

    expect(() => dataSource.getNotifications(page: 1), throwsA(isA<ServerException>()));
  });

  test('markAsRead executes patch method', () async {
    when(
      () => mockNetworkProvider.fetchMethod<dynamic>(
        NotificationsApiPaths.markAsRead.replaceAll('{id}', '123'),
        methodType: RMethodTypes.patch,
      ),
    ).thenAnswer((_) async => Response(requestOptions: RequestOptions()));

    await expectLater(dataSource.markAsRead(id: '123'), completes);
  });

  test('clearAll executes delete method', () async {
    when(
      () => mockNetworkProvider.fetchMethod<dynamic>(NotificationsApiPaths.clearAll, methodType: RMethodTypes.delete),
    ).thenAnswer((_) async => Response(requestOptions: RequestOptions()));

    await expectLater(dataSource.clearAll(), completes);
  });

  test('getUnreadCount returns integer count', () async {
    when(
      () => mockNetworkProvider.fetchMethod<Map<String, dynamic>>(
        NotificationsApiPaths.unreadCount,
        methodType: RMethodTypes.get,
      ),
    ).thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: {'count': 5}));

    final count = await dataSource.getUnreadCount();
    expect(count, 5);
  });

  test('getUnreadCount returns 0 when the response has no count', () async {
    when(
      () => mockNetworkProvider.fetchMethod<Map<String, dynamic>>(
        NotificationsApiPaths.unreadCount,
        methodType: RMethodTypes.get,
      ),
    ).thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: {}));

    expect(await dataSource.getUnreadCount(), 0);
  });

  group('error mapping', () {
    const tException = ServerException(message: 'Unavailable', statusCode: 503);

    void stubActionError(String path, RMethodTypes methodType, Object error) =>
        when(() => mockNetworkProvider.fetchMethod<dynamic>(path, methodType: methodType)).thenThrow(error);

    void stubCountError(Object error) => when(
      () => mockNetworkProvider.fetchMethod<Map<String, dynamic>>(
        NotificationsApiPaths.unreadCount,
        methodType: RMethodTypes.get,
      ),
    ).thenThrow(error);

    Matcher throwsServerException(String key) => throwsA(
      isA<ServerException>().having((e) => e.message, 'message', LocalizedMessages.instance.tr(key, locale: 'en')),
    );

    test('markAsRead rethrows ServerException', () {
      stubActionError('/api/notifications/client/123/read', RMethodTypes.patch, tException);

      expect(() => dataSource.markAsRead(id: '123'), throwsA(same(tException)));
    });

    test('clearAll rethrows ServerException', () {
      stubActionError(NotificationsApiPaths.clearAll, RMethodTypes.delete, tException);

      expect(() => dataSource.clearAll(), throwsA(same(tException)));
    });

    test('getUnreadCount maps FormatException, TypeError and other errors', () async {
      stubCountError(const FormatException('Bad format'));
      await expectLater(dataSource.getUnreadCount(), throwsServerException(LocalizationKeys.formatException));

      stubCountError(TypeError());
      await expectLater(dataSource.getUnreadCount(), throwsServerException(LocalizationKeys.typeError));

      stubCountError(StateError('boom'));
      await expectLater(dataSource.getUnreadCount(), throwsServerException(LocalizationKeys.unknownError));
    });
  });
}
