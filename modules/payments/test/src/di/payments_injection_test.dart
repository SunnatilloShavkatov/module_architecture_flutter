import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:payments/src/data/datasource/payments_remote_data_source.dart';
import 'package:payments/src/data/repository/payments_repository_impl.dart';
import 'package:payments/src/di/payments_injection.dart';
import 'package:payments/src/domain/repository/payments_repository.dart';
import 'package:payments/src/domain/usecases/add_payment_method.dart';
import 'package:payments/src/domain/usecases/delete_payment_method.dart';
import 'package:payments/src/domain/usecases/get_payment_methods.dart';
import 'package:payments/src/presentation/payment_methods/bloc/payment_methods_bloc.dart';

class _MockNetworkProvider extends Mock implements NetworkProvider;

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
    di = _TestInjector()..registerLazySingleton<NetworkProvider>(_MockNetworkProvider.new);
    const PaymentsInjection().registerDependencies(di: di);
  });

  group('PaymentsInjection', () {
    test('resolves data source and repository to their implementations', () {
      expect(di.get<PaymentsRemoteDataSource>(), isA<PaymentsRemoteDataSourceImpl>());
      expect(di.get<PaymentsRepository>(), isA<PaymentsRepositoryImpl>());
    });

    test('resolves usecases as singletons', () {
      expect(di.get<GetPaymentMethods>(), same(di.get<GetPaymentMethods>()));
      expect(di.get<AddPaymentMethod>(), same(di.get<AddPaymentMethod>()));
      expect(di.get<DeletePaymentMethod>(), same(di.get<DeletePaymentMethod>()));
    });

    test('creates a new PaymentMethodsBloc on every request', () {
      final first = di.get<PaymentMethodsBloc>();
      final second = di.get<PaymentMethodsBloc>();
      addTearDown(first.close);
      addTearDown(second.close);

      expect(first, isNot(same(second)));
      expect(first.state, const PaymentMethodsInitialState());
    });
  });
}
