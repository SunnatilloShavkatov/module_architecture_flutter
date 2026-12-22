import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/src/data/datasource/profile_local_data_source_impl.dart';
import 'package:profile/src/data/datasource/profile_remote_data_source.dart';
import 'package:profile/src/data/repository/profile_repository_impl.dart';
import 'package:profile/src/di/profile_injection.dart';
import 'package:profile/src/domain/repository/profile_repository.dart';
import 'package:profile/src/domain/usecases/get_profile_user.dart';
import 'package:profile/src/domain/usecases/update_profile_user.dart';
import 'package:profile/src/presentation/profile/bloc/profile_bloc.dart';
import 'package:profile/src/profile_page_factory.dart';

class _MockNetworkProvider extends Mock implements NetworkProvider;

class _MockLocalSource extends Mock implements LocalSource;

/// Resolves what was registered, so the test proves the wiring and not only the registration calls.
class _TestInjector extends Fake implements Injector {
  final Map<(Type, String?), Object Function()> _factories = {};

  @override
  void registerLazySingleton<T extends Object>(T Function() function, {String? instanceName}) {
    late final T instance = function();
    _factories[(T, instanceName)] = () => instance;
  }

  @override
  void registerFactory<T extends Object>(T Function() factoryFunc) {
    _factories[(T, null)] = factoryFunc;
  }

  @override
  T get<T extends Object>({String? instanceName}) => _factories[(T, instanceName)]!() as T;
}

void main() {
  late _TestInjector di;

  setUp(() {
    di = _TestInjector();
    di
      ..registerLazySingleton<Injector>(() => di)
      ..registerLazySingleton<NetworkProvider>(_MockNetworkProvider.new)
      ..registerLazySingleton<LocalSource>(_MockLocalSource.new);
    const ProfileInjection().registerDependencies(di: di);
  });

  group('ProfileInjection', () {
    test('resolves data sources and repository to their implementations', () {
      expect(di.get<ProfileLocalDataSource>(), isA<ProfileLocalDataSourceImpl>());
      expect(di.get<ProfileRemoteDataSource>(), isA<ProfileRemoteDataSourceImpl>());
      expect(di.get<ProfileRepository>(), isA<ProfileRepositoryImpl>());
    });

    test('resolves usecases as singletons', () {
      expect(di.get<GetProfileUser>(), same(di.get<GetProfileUser>()));
      expect(di.get<UpdateProfileUser>(), same(di.get<UpdateProfileUser>()));
    });

    test('resolves the page factory by instance name', () {
      expect(di.get<PageFactory>(instanceName: InstanceNameKeys.profileFactory), isA<ProfilePageFactory>());
    });

    test('creates a new ProfileBloc on every request', () {
      final first = di.get<ProfileBloc>();
      final second = di.get<ProfileBloc>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const ProfileInitialState());
    });
  });
}
