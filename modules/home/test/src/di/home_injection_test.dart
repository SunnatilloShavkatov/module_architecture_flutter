import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home/src/data/datasource/home_local_data_source.dart';
import 'package:home/src/data/datasource/home_remote_data_source.dart';
import 'package:home/src/data/repository/home_repository_impl.dart';
import 'package:home/src/di/home_injection.dart';
import 'package:home/src/domain/repository/home_repository.dart';
import 'package:home/src/domain/usecases/get_home_appointments.dart';
import 'package:home/src/domain/usecases/get_home_businesses.dart';
import 'package:home/src/domain/usecases/get_home_categories.dart';
import 'package:home/src/home_page_factory.dart';
import 'package:home/src/presentation/main/bloc/home_bloc.dart';
import 'package:mocktail/mocktail.dart';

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

  setUp(() async {
    di = _TestInjector()
      ..registerLazySingleton<NetworkProvider>(_MockNetworkProvider.new)
      ..registerLazySingleton<LocalSource>(_MockLocalSource.new);
    await const HomeInjection().registerDependencies(di: di);
  });

  group('HomeInjection', () {
    test('resolves data sources and repository to their implementations', () {
      expect(di.get<HomeLocalDataSource>(), isA<HomeLocalDataSourceImpl>());
      expect(di.get<HomeRemoteDataSource>(), isA<HomeRemoteDataSourceImpl>());
      expect(di.get<HomeRepository>(), isA<HomeRepositoryImpl>());
    });

    test('resolves usecases as singletons', () {
      expect(di.get<GetHomeCategories>(), same(di.get<GetHomeCategories>()));
      expect(di.get<GetHomeBusinesses>(), same(di.get<GetHomeBusinesses>()));
      expect(di.get<GetHomeAppointments>(), same(di.get<GetHomeAppointments>()));
    });

    test('resolves the page factory by instance name', () {
      expect(di.get<PageFactory>(instanceName: InstanceNameKeys.homeFactory), isA<HomePageFactory>());
    });

    test('creates a new HomeBloc on every request', () {
      final first = di.get<HomeBloc>();
      final second = di.get<HomeBloc>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const HomeInitialState());
    });

    test('page factory provides HomeBloc to the page', () {
      final page = di.get<PageFactory>(instanceName: InstanceNameKeys.homeFactory).create(di);

      expect(page, isA<BlocProvider<HomeBloc>>());
    });
  });
}
