import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:payments/src/domain/repository/payments_repository.dart';
import 'package:payments/src/domain/usecases/delete_payment_method.dart';

class _MockPaymentsRepository extends Mock implements PaymentsRepository;

void main() {
  late DeletePaymentMethod usecase;
  late _MockPaymentsRepository mockRepository;

  setUp(() {
    mockRepository = _MockPaymentsRepository();
    usecase = DeletePaymentMethod(mockRepository);
  });

  group('DeletePaymentMethod', () {
    test('deletes the card with the given id', () async {
      when(() => mockRepository.deletePaymentMethod(id: 1)).thenAnswer((_) async => const Right(null));

      final result = await usecase(const DeletePaymentMethodParams(id: 1));

      expect(result.isRight, isTrue);
      verify(() => mockRepository.deletePaymentMethod(id: 1)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('returns the failure from the repository', () async {
      const tFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
      when(() => mockRepository.deletePaymentMethod(id: 1)).thenAnswer((_) async => const Left(tFailure));

      final result = await usecase(const DeletePaymentMethodParams(id: 1));

      expect(result, const Left<Failure, void>(tFailure));
    });
  });
}
