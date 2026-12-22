import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:core/src/constants/env.dart';
import 'package:core/src/enums/rest_types.dart';
import 'package:core/src/error/server_error.dart';
import 'package:core/src/local_source/local_source.dart';
import 'package:core/src/network/network_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalSource extends Mock implements LocalSource;

/// Records every request and answers with [statusCode] and [body], after [gate] opens if there is one.
class _FakeAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  int statusCode = 200;
  String body = '{"ok":true}';
  Completer<void>? gate;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    await gate?.future;
    return ResponseBody.fromString(
      body,
      statusCode,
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
  late _FakeAdapter adapter;
  late _MockLocalSource localSource;
  late NetworkProvider provider;

  setUp(() {
    adapter = _FakeAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://example.com'))..httpClientAdapter = adapter;
    localSource = _MockLocalSource();
    provider = NetworkProviderImpl(dio, localSource);
  });

  Matcher throwsServerException(int statusCode) =>
      throwsA(isA<ServerException>().having((e) => e.statusCode, 'statusCode', statusCode));

  group('fetchMethod', () {
    for (final methodType in RMethodTypes.values) {
      test('${methodType.name} sends the request with all its parts', () async {
        final response = await provider.fetchMethod<Object?>(
          '/items',
          methodType: methodType,
          data: {'name': 'test'},
          queryParameters: {'page': 1},
          headers: {'X-Test': 'yes'},
          contentType: Headers.jsonContentType,
        );

        final request = adapter.requests.single;
        expect(response.statusCode, 200);
        expect(request.method, methodType.name.toUpperCase());
        expect(request.uri.toString(), 'https://example.com/items?page=1');
        expect(request.data, {'name': 'test'});
        expect(request.headers['X-Test'], 'yes');
        expect(request.contentType, Headers.jsonContentType);
      });

      test('${methodType.name} turns an error response into a ServerException', () async {
        adapter.statusCode = 404;

        await expectLater(provider.fetchMethod<Object?>('/items', methodType: methodType), throwsServerException(404));
      });
    }

    test('returns the decoded body', () async {
      final response = await provider.fetchMethod<Map<String, dynamic>>('/items', methodType: RMethodTypes.get);

      expect(response.data, {'ok': true});
    });

    test('a cancelled token stops only its own request', () async {
      adapter.gate = Completer<void>();
      final token = CancelToken();
      final cancelled = expectLater(
        provider.fetchMethod<Object?>('/cancelled', methodType: RMethodTypes.get, cancelToken: token),
        throwsA(isA<ServerException>()),
      );
      final other = provider.fetchMethod<Object?>('/other', methodType: RMethodTypes.get);
      await pumpEventQueue();

      token.cancel();
      await cancelled;
      adapter.gate!.complete();

      expect((await other).statusCode, 200);
    });

    test('cancelPreviousRequest stops running requests and lets new ones through', () async {
      adapter.gate = Completer<void>();
      final cancelled = expectLater(
        provider.fetchMethod<Object?>('/old', methodType: RMethodTypes.get),
        throwsA(isA<ServerException>()),
      );
      await pumpEventQueue();

      provider.cancelPreviousRequest();
      await cancelled;
      adapter.gate = null;

      final response = await provider.fetchMethod<Object?>('/new', methodType: RMethodTypes.get);
      expect(response.statusCode, 200);
    });
  });

  group('downloadFile', () {
    late Directory directory;
    late String savePath;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('network_provider_test');
      savePath = '${directory.path}/file.txt';
    });

    tearDown(() => directory.deleteSync(recursive: true));

    test('writes the response to the given path', () async {
      adapter.body = 'file content';

      await provider.downloadFile(urlPath: '/file', savePath: savePath);

      expect(File(savePath).readAsStringSync(), 'file content');
    });

    test('turns an error response into a ServerException', () async {
      adapter.statusCode = 404;

      await expectLater(provider.downloadFile(urlPath: '/file', savePath: savePath), throwsServerException(404));
    });
  });

  group('headers', () {
    test('setAccessToken adds the bearer token to requests until it is cleared', () async {
      provider.setAccessToken('fake-token');
      expect(provider.accessToken, 'Bearer fake-token');
      await provider.fetchMethod<Object?>('/items', methodType: RMethodTypes.get);

      provider.clearAccessToken();
      expect(provider.accessToken, isNull);
      await provider.fetchMethod<Object?>('/items', methodType: RMethodTypes.get);

      expect(adapter.requests.map((request) => request.headers['Authorization']), ['Bearer fake-token', null]);
    });

    test('setLocaleHeaders sends the stored locale', () async {
      when(() => localSource.locale).thenReturn('uz');

      provider.setLocaleHeaders();
      await provider.fetchMethod<Object?>('/items', methodType: RMethodTypes.get);

      expect(provider.locale, 'uz');
      expect(adapter.requests.single.headers['Accept-Language'], 'uz');
    });

    test('setLocaleHeaders keeps the headers when there is no locale', () {
      final headers = {...dio.options.headers};
      when(() => localSource.locale).thenReturn(null);

      provider.setLocaleHeaders();

      expect(dio.options.headers, headers);
    });
  });

  test('changeEnv switches to the base url of the current environment', () {
    provider.changeEnv();

    expect(dio.options.baseUrl, AppEnvironment.instance.config.baseUrl);
  });
}
