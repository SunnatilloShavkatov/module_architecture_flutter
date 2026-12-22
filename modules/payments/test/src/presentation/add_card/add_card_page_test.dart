import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:navigation/navigation.dart';
import 'package:payments/src/domain/entities/payment_method_entity.dart';
import 'package:payments/src/domain/usecases/add_payment_method.dart';
import 'package:payments/src/domain/usecases/delete_payment_method.dart';
import 'package:payments/src/domain/usecases/get_payment_methods.dart';
import 'package:payments/src/presentation/add_card/add_card_page.dart';
import 'package:payments/src/presentation/payment_methods/bloc/payment_methods_bloc.dart';

import '../../../test_helpers/pump_router.dart';

class _MockGetPaymentMethods extends Mock implements GetPaymentMethods;

class _MockAddPaymentMethod extends Mock implements AddPaymentMethod;

class _MockDeletePaymentMethod extends Mock implements DeletePaymentMethod;

void main() {
  late _MockGetPaymentMethods mockGetPaymentMethods;
  late _MockAddPaymentMethod mockAddPaymentMethod;
  Object? popResult;

  setUpAll(() {
    registerFallbackValue(
      const AddPaymentMethodParams(cardNumber: '', cardLast4: '', cardBrand: '', expiryDate: '', isDefault: false),
    );
  });

  setUp(() {
    popResult = null;
    mockGetPaymentMethods = _MockGetPaymentMethods();
    mockAddPaymentMethod = _MockAddPaymentMethod();
    when(() => mockGetPaymentMethods()).thenAnswer((_) async => const Right([]));
  });

  /// Opens the page the way the app does; the value it pops with ends up in [popResult].
  Future<void> openPage(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: Routes.initial, builder: (_, _) => const Scaffold()),
        CupertinoRoute(
          path: Routes.addCard,
          name: Routes.addCard,
          builder: (_, _) => BlocProvider<PaymentMethodsBloc>(
            create: (_) => PaymentMethodsBloc(mockGetPaymentMethods, mockAddPaymentMethod, _MockDeletePaymentMethod()),
            child: const AddCardPage(),
          ),
        ),
      ],
    );
    await tester.pumpRouter(router);
    unawaited(router.pushNamed<Object?>(Routes.addCard).then((value) => popResult = value));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, {required String number, required String expiry}) async {
    await tester.enterText(find.widgetWithText(TextFormField, 'Card Number'), number);
    await tester.enterText(find.widgetWithText(TextFormField, 'Expiry Date (MM/YY)'), expiry);
    await tester.tap(find.text('Save Card'));
    await tester.pumpAndSettle();
    // Let the 1 second throttle window of the button and the bloc finish.
    await tester.pump(const Duration(seconds: 1));
  }

  group('AddCardPage', () {
    testWidgets('shows validation errors and sends nothing when the form is invalid', (tester) async {
      await openPage(tester);

      await submit(tester, number: '4111 1111', expiry: ' ');

      expect(find.text('Invalid card number'), findsOneWidget);
      expect(find.text('Required'), findsOneWidget);
      verifyNever(() => mockAddPaymentMethod(any()));
    });

    // Published test card numbers.
    for (final (number, brand, last4) in const [
      ('4111 1111 1111 1111', 'Visa', '1111'),
      ('5555555555554444', 'Mastercard', '4444'),
      ('6011111111111117', 'Unknown', '1117'),
    ]) {
      testWidgets('submits a $brand card without spaces and pops with true', (tester) async {
        when(() => mockAddPaymentMethod(any())).thenAnswer(
          (_) async => Right(
            PaymentMethodEntity(id: 1, cardLast4: last4, cardBrand: brand, expiryDate: '12/30', isDefault: false),
          ),
        );
        await openPage(tester);

        await submit(tester, number: number, expiry: ' 12/30 ');

        final params = verify(() => mockAddPaymentMethod(captureAny())).captured.single as AddPaymentMethodParams;
        expect(params.cardNumber, number.replaceAll(' ', ''));
        expect(params.cardLast4, last4);
        expect(params.cardBrand, brand);
        expect(params.expiryDate, '12/30');
        expect(params.isDefault, isFalse);
        expect(popResult, isTrue);
        expect(find.byType(AddCardPage), findsNothing);
      });
    }

    testWidgets('stays open and shows the error when saving fails', (tester) async {
      when(() => mockAddPaymentMethod(any()))
          .thenAnswer((_) async => const Left(ServerFailure(message: 'Card was declined')));
      await openPage(tester);

      await submit(tester, number: '4111111111111111', expiry: '12/30');

      expect(find.text('Card was declined'), findsOneWidget);
      expect(popResult, isNull);
      expect(find.byType(AddCardPage), findsOneWidget);
    });
  });
}
