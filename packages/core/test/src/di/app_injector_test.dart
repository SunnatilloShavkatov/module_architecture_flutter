import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class _Service;

void main() {
  const injector = AppInjector.instance;

  tearDown(GetIt.instance.reset);

  group('AppInjector', () {
    test('registerSingleton returns the given instance', () {
      final service = _Service();
      injector.registerSingleton<_Service>(service);

      expect(injector.get<_Service>(), same(service));
    });

    test('registerLazySingleton creates one instance on first use', () {
      int created = 0;
      injector.registerLazySingleton<_Service>(() {
        created++;
        return _Service();
      });
      expect(created, 0);

      expect(injector.get<_Service>(), same(injector.get<_Service>()));
      expect(created, 1);
    });

    test('registerFactory creates a new instance every time', () {
      injector.registerFactory<_Service>(_Service.new);

      expect(injector.get<_Service>(), isNot(same(injector.get<_Service>())));
    });

    test('keeps instances with different names apart', () {
      final first = _Service();
      final second = _Service();
      injector
        ..registerSingleton<_Service>(first, instanceName: 'first')
        ..registerSingleton<_Service>(second, instanceName: 'second');

      expect(injector.get<_Service>(instanceName: 'first'), same(first));
      expect(injector.get<_Service>(instanceName: 'second'), same(second));
    });

    test('rejects a second registration of the same type', () {
      injector.registerSingleton<_Service>(_Service());

      expect(() => injector.registerSingleton<_Service>(_Service()), throwsAssertionError);
      expect(() => injector.registerLazySingleton<_Service>(_Service.new), throwsAssertionError);
      expect(() => injector.registerFactory<_Service>(_Service.new), throwsAssertionError);
      expect(() => injector.registerSingletonAsync<_Service>(() async => _Service()), throwsAssertionError);
      expect(() => injector.registerLazySingletonAsync<_Service>(() async => _Service()), throwsAssertionError);
    });

    test('unregister removes the instance', () async {
      injector.registerSingleton<_Service>(_Service());

      await injector.unregister<_Service>();

      expect(() => injector.get<_Service>(), throwsStateError);
    });

    test('registerSingletonAsync is usable once it is ready', () async {
      final service = _Service();
      injector.registerSingletonAsync<_Service>(() async => service);
      expect(injector.isReadySync<_Service>(), isFalse);

      await injector.allReady();

      expect(injector.isReadySync<_Service>(), isTrue);
      expect(injector.get<_Service>(), same(service));
    });

    test('registerLazySingletonAsync creates the instance on the first getAsync', () async {
      int created = 0;
      injector.registerLazySingletonAsync<_Service>(() async {
        created++;
        return _Service();
      });
      expect(created, 0);

      final service = await injector.getAsync<_Service>();
      await injector.isReady<_Service>();

      expect(injector.get<_Service>(), same(service));
      expect(created, 1);
    });
  });
}
