import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:payments/src/domain/entities/payment_method_entity.dart';
import 'package:payments/src/domain/repository/payments_repository.dart';
import 'package:payments/src/domain/usecases/get_payment_methods.dart';

class _MockPaymentsRepository extends Mock implements PaymentsRepository;

void main() {
  late GetPaymentMethods usecase;
  late _MockPaymentsRepository mockRepository;

  setUp(() {
    mockRepository = _MockPaymentsRepository();
    usecase = GetPaymentMethods(mockRepository);
  });

  group('GetPaymentMethods', () {
    test('returns the list from the repository', () async {
      const tList = [
        PaymentMethodEntity(id: 1, cardLast4: '1111', cardBrand: 'Visa', expiryDate: '12/30', isDefault: true),
      ];
      when(() => mockRepository.getPaymentMethods()).thenAnswer((_) async => const Right(tList));

      final result = await usecase();

      expect(result, const Right<Failure, List<PaymentMethodEntity>>(tList));
      verify(() => mockRepository.getPaymentMethods()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns the failure from the repository', () async {
      const tFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
      when(() => mockRepository.getPaymentMethods()).thenAnswer((_) async => const Left(tFailure));

      final result = await usecase();

      expect(result, const Left<Failure, List<PaymentMethodEntity>>(tFailure));
    });
  });
}
