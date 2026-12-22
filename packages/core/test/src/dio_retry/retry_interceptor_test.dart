import 'dart:typed_data';

import 'package:core/src/dio_retry/retry_interceptor.dart';
import 'package:core/src/local_source/local_source.dart';
import 'package:core/src/network/network_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalSource extends Mock implements LocalSource;

/// Answers with [statuses] in order and records the `Authorization` header of every request.
class _FakeAdapter implements HttpClientAdapter {
  new(this.statuses);

  final List<int> statuses;
  final List<Object?> sentAuthorizations = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final int status = statuses[sentAuthorizations.length];
    sentAuthorizations.add(options.headers['Authorization']);
    return ResponseBody.fromString(
      '{}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late String? storedToken;
  late bool hasProfile;
  late int logoutCount;
  late Future<void> Function() onSessionExpired;

  _FakeAdapter respondWith(List<int> statuses) {
    final adapter = _FakeAdapter(statuses);
    dio.httpClientAdapter = adapter;
    return adapter;
  }

  /// Sets the header the same way the app does, so the test breaks if the two formats drift apart.
  void sendWithToken(String token) => NetworkProviderImpl(dio, _MockLocalSource()).setAccessToken(token);

  Matcher failsWith(int statusCode) =>
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'statusCode', statusCode));

  setUp(() {
    storedToken = 'active';
    hasProfile = true;
    logoutCount = 0;
    onSessionExpired = () async {
      logoutCount++;
      storedToken = null;
      hasProfile = false;
    };
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    dio.interceptors.add(
      RetryInterceptor(
        dio: dio,
        logPrint: (_) {},
        accessTokenGetter: () async => storedToken,
        hasProfileGetter: () => hasProfile,
        sessionExpiredFunction: () => onSessionExpired(),
        toNoInternetPageNavigator: () async {},
        retryDelays: const [],
      ),
    );
  });

  group('RetryInterceptor session', () {
    for (final statusCode in [401, 403]) {
      test('$statusCode for the active token logs out once and is not retried', () async {
        final adapter = respondWith([statusCode]);
        sendWithToken('active');

        await expectLater(dio.get<void>('/profile'), failsWith(statusCode));

        expect(logoutCount, 1);
        expect(adapter.sentAuthorizations, ['Bearer active']);
      });
    }

    test('401 for a login request neither logs out nor sends the credentials again', () async {
      final adapter = respondWith([401]);
      storedToken = null;
      hasProfile = false;

      await expectLater(dio.post<void>('/login'), failsWith(401));

      expect(logoutCount, 0);
      expect(adapter.sentAuthorizations, [null]);
    });

    test('parallel 401 responses log out once', () async {
      respondWith([401, 401, 401]);
      sendWithToken('active');

      await Future.wait([
        for (final path in ['/a', '/b', '/c']) expectLater(dio.get<void>(path), failsWith(401)),
      ]);

      expect(logoutCount, 1);
    });

    test('401 for an already replaced token keeps the new session', () async {
      respondWith([401]);
      sendWithToken('old');

      await expectLater(dio.get<void>('/profile'), failsWith(401));

      expect(logoutCount, 0);
    });

    test('401 logs out a user whose token is missing from storage', () async {
      respondWith([401]);
      storedToken = null;

      await expectLater(dio.get<void>('/profile'), failsWith(401));

      expect(logoutCount, 1);
    });

    test('a failing logout still completes the request', () async {
      respondWith([401]);
      sendWithToken('active');
      onSessionExpired = () async => throw StateError('storage');

      await expectLater(dio.get<void>('/profile'), failsWith(401));
    });
  });

  group('RetryInterceptor retry', () {
    test('502 is retried with the same Bearer header', () async {
      final adapter = respondWith([502, 200]);
      sendWithToken('active');

      final response = await dio.get<void>('/profile');

      expect(response.statusCode, 200);
      expect(adapter.sentAuthorizations, ['Bearer active', 'Bearer active']);
      expect(logoutCount, 0);
    });

    test('a request of an ended session is not sent again', () async {
      final adapter = respondWith([502]);
      sendWithToken('old');

      await expectLater(dio.get<void>('/profile'), failsWith(502));

      expect(adapter.sentAuthorizations, ['Bearer old']);
    });

    test('401 on the retried request logs out', () async {
      respondWith([502, 401]);
      sendWithToken('active');

      await expectLater(dio.get<void>('/profile'), failsWith(401));

      expect(logoutCount, 1);
    });
  });
}
