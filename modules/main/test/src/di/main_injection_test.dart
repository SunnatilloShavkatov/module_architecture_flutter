import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:main/src/data/datasource/main_local_data_source.dart';
import 'package:main/src/data/datasource/main_remote_data_source.dart';
import 'package:main/src/data/repository/main_repository_impl.dart';
import 'package:main/src/di/main_injection.dart';
import 'package:main/src/domain/repository/main_repository.dart';

class _FakeNetworkProvider extends Fake implements NetworkProvider;

class _FakeLocalSource extends Fake implements LocalSource;

/// Resolves what was registered, so the test proves the wiring and not only the registration calls.
class _TestInjector extends Fake implements Injector {
  final Map<Type, Object Function()> _factories = {};

  @override
  void registerLazySingleton<T extends Object>(T Function() function, {String? instanceName}) {
    late final T instance = function();
    _factories[T] = () => instance;
  }

  @override
  T get<T extends Object>({String? instanceName}) => _factories[T]!() as T;
}

void main() {
  test('MainInjection resolves data sources and repository to their implementations', () async {
    final di = _TestInjector()
      ..registerLazySingleton<NetworkProvider>(_FakeNetworkProvider.new)
      ..registerLazySingleton<LocalSource>(_FakeLocalSource.new);

    await const MainInjection().registerDependencies(di: di);

    expect(di.get<MainLocalDataSource>(), isA<MainLocalDataSourceImpl>());
    expect(di.get<MainRemoteDataSource>(), isA<MainRemoteDataSourceImpl>());
    expect(di.get<MainRepository>(), isA<MainRepositoryImpl>());
  });
}
