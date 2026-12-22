import 'package:core/src/di/app_injector.dart';
import 'package:core/src/di/core_injection.dart';
import 'package:core/src/local_source/local_source.dart';
import 'package:core/src/network/network_provider.dart';
import 'package:core/src/services/app_navigation_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalSource extends Mock implements LocalSource;

class _MockAppNavigationService extends Mock implements AppNavigationService;

void main() {
  late Dio dio;
  late _MockLocalSource localSource;
  late _MockAppNavigationService navigationService;

  setUp(() {
    dio = Dio();
    localSource = _MockLocalSource();
    navigationService = _MockAppNavigationService();
    final networkProvider = NetworkProviderImpl(dio, localSource)..setAccessToken('active');
    AppInjector.instance
      ..registerSingleton<LocalSource>(localSource)
      ..registerSingleton<NetworkProvider>(networkProvider)
      ..registerSingleton<AppNavigationService>(navigationService);
    when(() => navigationService.isCurrentPath(any())).thenReturn(false);
  });

  tearDown(GetIt.instance.reset);

  group('onLogout', () {
    test('drops the token from Dio before clearing storage, then opens the initial page', () async {
      Object? authorizationDuringClear = 'not called';
      when(() => localSource.clear()).thenAnswer((_) async {
        authorizationDuringClear = dio.options.headers['Authorization'];
      });

      await onLogout(AppInjector.instance);

      expect(authorizationDuringClear, isNull);
      expect(dio.options.headers.containsKey('Authorization'), isFalse);
      verify(() => navigationService.navigateToInitial()).called(1);
    });

    test('opens the initial page even when clearing storage fails', () async {
      when(() => localSource.clear()).thenAnswer((_) async => throw Exception('storage'));

      await onLogout(AppInjector.instance);

      expect(dio.options.headers.containsKey('Authorization'), isFalse);
      verify(() => navigationService.navigateToInitial()).called(1);
    });

    test('does not navigate when the initial page is already open', () async {
      when(() => localSource.clear()).thenAnswer((_) async {});
      when(() => navigationService.isCurrentPath('/')).thenReturn(true);

      await onLogout(AppInjector.instance);

      verify(() => localSource.clear()).called(1);
      verifyNever(() => navigationService.navigateToInitial());
    });
  });
}
