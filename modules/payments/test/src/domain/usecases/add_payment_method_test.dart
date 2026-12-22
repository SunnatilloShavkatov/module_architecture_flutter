import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:payments/src/domain/entities/payment_method_entity.dart';
import 'package:payments/src/domain/repository/payments_repository.dart';
import 'package:payments/src/domain/usecases/add_payment_method.dart';

class _MockPaymentsRepository extends Mock implements PaymentsRepository;

void main() {
  late AddPaymentMethod usecase;
  late _MockPaymentsRepository mockRepository;

  // Published test card number.
  const tParams = AddPaymentMethodParams(
    cardNumber: '4111111111111111',
    cardLast4: '1111',
    cardBrand: 'Visa',
    expiryDate: '12/30',
    isDefault: false,
  );

  ResultFuture<PaymentMethodEntity> repositoryAdd() => mockRepository.addPaymentMethod(
    cardNumber: '4111111111111111',
    cardLast4: '1111',
    cardBrand: 'Visa',
    expiryDate: '12/30',
    isDefault: false,
  );

  setUp(() {
    mockRepository = _MockPaymentsRepository();
    usecase = AddPaymentMethod(mockRepository);
  });

  group('AddPaymentMethod', () {
    test('passes every param to the repository and returns the saved card', () async {
      const tEntity = PaymentMethodEntity(
        id: 1,
        cardLast4: '1111',
        cardBrand: 'Visa',
        expiryDate: '12/30',
        isDefault: false,
      );
      when(repositoryAdd).thenAnswer((_) async => const Right(tEntity));

      final result = await usecase(tParams);

      expect(result, const Right<Failure, PaymentMethodEntity>(tEntity));
      verify(repositoryAdd).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns the failure from the repository', () async {
      const tFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
      when(repositoryAdd).thenAnswer((_) async => const Left(tFailure));

      final result = await usecase(tParams);

      expect(result, const Left<Failure, PaymentMethodEntity>(tFailure));
    });
  });
}
