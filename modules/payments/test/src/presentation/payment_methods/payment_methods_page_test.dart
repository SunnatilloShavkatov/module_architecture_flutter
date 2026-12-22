import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:payments/src/domain/entities/payment_method_entity.dart';
import 'package:payments/src/domain/usecases/add_payment_method.dart';
import 'package:payments/src/domain/usecases/delete_payment_method.dart';
import 'package:payments/src/domain/usecases/get_payment_methods.dart';
import 'package:payments/src/presentation/payment_methods/bloc/payment_methods_bloc.dart';
import 'package:payments/src/presentation/payment_methods/payment_methods_page.dart';

import '../../../test_helpers/pump_router.dart';

class _MockGetPaymentMethods extends Mock implements GetPaymentMethods;

class _MockAddPaymentMethod extends Mock implements AddPaymentMethod;

class _MockDeletePaymentMethod extends Mock implements DeletePaymentMethod;

void main() {
  late _MockGetPaymentMethods mockGetPaymentMethods;
  late _MockDeletePaymentMethod mockDeletePaymentMethod;

  const tCard = PaymentMethodEntity(id: 1, cardLast4: '1111', cardBrand: 'Visa', expiryDate: '12/30', isDefault: true);

  setUpAll(() => registerFallbackValue(const DeletePaymentMethodParams(id: 0)));

  setUp(() {
    mockGetPaymentMethods = _MockGetPaymentMethods();
    mockDeletePaymentMethod = _MockDeletePaymentMethod();
  });

  /// [addCardResult] is the value the stubbed "add card" screen pops with.
  Future<void> pumpPage(WidgetTester tester, {bool? addCardResult}) async {
    final router = GoRouter(
      initialLocation: Routes.paymentMethods,
      routes: [
        GoRoute(
          path: Routes.paymentMethods,
          builder: (_, _) => BlocProvider<PaymentMethodsBloc>(
            create: (_) =>
                PaymentMethodsBloc(mockGetPaymentMethods, _MockAddPaymentMethod(), mockDeletePaymentMethod)
                  ..add(const GetPaymentMethodsEvent()),
            child: const PaymentMethodsPage(),
          ),
        ),
        GoRoute(
          path: Routes.addCard,
          name: Routes.addCard,
          builder: (context, _) => TextButton(onPressed: () => context.pop(addCardResult), child: const Text('close')),
        ),
      ],
    );
    await tester.pumpRouter(router);
  }

  Future<void> openAndCloseAddCard(WidgetTester tester) async {
    await tester.tap(find.text('Add New Card'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
  }

  group('PaymentMethodsPage', () {
    testWidgets('shows the brand, last four digits and expiry date of a card', (tester) async {
      when(() => mockGetPaymentMethods()).thenAnswer((_) async => const Right([tCard]));

      await pumpPage(tester);

      expect(find.text('Visa ending in 1111'), findsOneWidget);
      expect(find.text('Expires 12/30'), findsOneWidget);
    });

    testWidgets('shows the empty message when there are no cards', (tester) async {
      when(() => mockGetPaymentMethods()).thenAnswer((_) async => const Right([]));

      await pumpPage(tester);

      expect(find.text('No payment methods'), findsOneWidget);
    });

    testWidgets('shows the error message when loading fails', (tester) async {
      when(() => mockGetPaymentMethods()).thenAnswer((_) async => const Left(ServerFailure(message: 'Unavailable')));

      await pumpPage(tester);

      // Once in the body and once in the snack bar.
      expect(find.text('Unavailable'), findsNWidgets(2));
    });

    testWidgets('deletes the tapped card, refreshes the list and shows a message', (tester) async {
      final responses = [
        const Right<Failure, List<PaymentMethodEntity>>([tCard]),
        const Right<Failure, List<PaymentMethodEntity>>([]),
      ];
      when(() => mockGetPaymentMethods()).thenAnswer((_) async => responses.removeAt(0));
      when(() => mockDeletePaymentMethod(any())).thenAnswer((_) async => const Right(null));
      await pumpPage(tester);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      final params = verify(() => mockDeletePaymentMethod(captureAny())).captured.single as DeletePaymentMethodParams;
      expect(params.id, tCard.id);
      expect(find.text('Card deleted successfully'), findsOneWidget);
      expect(find.text('Visa ending in 1111'), findsNothing);
      expect(find.text('No payment methods'), findsOneWidget);
    });

    testWidgets('reloads the list after a card was added', (tester) async {
      when(() => mockGetPaymentMethods()).thenAnswer((_) async => const Right([]));
      await pumpPage(tester, addCardResult: true);

      await openAndCloseAddCard(tester);

      verify(() => mockGetPaymentMethods()).called(2);
    });

    testWidgets('does not reload the list when adding a card was cancelled', (tester) async {
      when(() => mockGetPaymentMethods()).thenAnswer((_) async => const Right([]));
      await pumpPage(tester);

      await openAndCloseAddCard(tester);

      verify(() => mockGetPaymentMethods()).called(1);
    });
  });
}
