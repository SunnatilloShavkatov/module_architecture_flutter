import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:payments/src/data/datasource/payments_remote_data_source.dart';
import 'package:payments/src/data/models/payment_method_model.dart';
import 'package:payments/src/data/repository/payments_repository_impl.dart';
import 'package:payments/src/domain/entities/payment_method_entity.dart';
import 'package:payments/src/domain/repository/payments_repository.dart';

class _MockPaymentsRemoteDataSource extends Mock implements PaymentsRemoteDataSource;

void main() {
  late PaymentsRepository repository;
  late _MockPaymentsRemoteDataSource mockRemote;

  const tModel = PaymentMethodModel(id: 1, cardLast4: '1111', cardBrand: 'Visa', expiryDate: '12/30', isDefault: true);
  // Published test card number.
  const tCardNumber = '4111111111111111';
  const tServerException = ServerException(message: 'Unavailable', statusCode: 503);
  const tServerFailure = ServerFailure(message: 'Unavailable', statusCode: 503);
  final tException = Exception('Unexpected');
  final tExceptionFailure = ServerFailure(message: tException.toString());

  setUp(() {
    mockRemote = _MockPaymentsRemoteDataSource();
    repository = PaymentsRepositoryImpl(mockRemote);
  });

  group('PaymentsRepositoryImpl.getPaymentMethods', () {
    test('returns Right on success', () async {
      const tModels = [tModel];
      when(() => mockRemote.getPaymentMethods()).thenAnswer((_) async => tModels);

      final result = await repository.getPaymentMethods();

      expect(result, const Right<Failure, List<PaymentMethodEntity>>(tModels));
    });

    test('returns Left with the server failure on ServerException', () async {
      when(() => mockRemote.getPaymentMethods()).thenThrow(tServerException);

      final result = await repository.getPaymentMethods();

      expect(result, const Left<Failure, List<PaymentMethodEntity>>(tServerFailure));
    });

    test('returns Left on any other exception', () async {
      when(() => mockRemote.getPaymentMethods()).thenThrow(tException);

      final result = await repository.getPaymentMethods();

      expect(result, Left<Failure, List<PaymentMethodEntity>>(tExceptionFailure));
    });
  });

  group('PaymentsRepositoryImpl.addPaymentMethod', () {
    Future<PaymentMethodModel> remoteAdd() => mockRemote.addPaymentMethod(
      cardNumber: tCardNumber,
      cardLast4: '1111',
      cardBrand: 'Visa',
      expiryDate: '12/30',
      isDefault: true,
    );

    ResultFuture<PaymentMethodEntity> repositoryAdd() => repository.addPaymentMethod(
      cardNumber: tCardNumber,
      cardLast4: '1111',
      cardBrand: 'Visa',
      expiryDate: '12/30',
      isDefault: true,
    );

    test('passes every argument to the data source and returns Right', () async {
      when(remoteAdd).thenAnswer((_) async => tModel);

      expect(await repositoryAdd(), const Right<Failure, PaymentMethodEntity>(tModel));
      verify(remoteAdd).called(1);
    });

    test('returns Left with the server failure on ServerException', () async {
      when(remoteAdd).thenThrow(tServerException);

      expect(await repositoryAdd(), const Left<Failure, PaymentMethodEntity>(tServerFailure));
    });

    test('returns Left on any other exception', () async {
      when(remoteAdd).thenThrow(tException);

      expect(await repositoryAdd(), Left<Failure, PaymentMethodEntity>(tExceptionFailure));
    });
  });

  group('PaymentsRepositoryImpl.deletePaymentMethod', () {
    test('returns Right on success', () async {
      when(() => mockRemote.deletePaymentMethod(id: 1)).thenAnswer((_) async {});

      final result = await repository.deletePaymentMethod(id: 1);

      expect(result.isRight, isTrue);
      verify(() => mockRemote.deletePaymentMethod(id: 1)).called(1);
    });

    test('returns Left with the server failure on ServerException', () async {
      when(() => mockRemote.deletePaymentMethod(id: 1)).thenThrow(tServerException);

      final result = await repository.deletePaymentMethod(id: 1);

      expect(result, const Left<Failure, void>(tServerFailure));
    });

    test('returns Left on any other exception', () async {
      when(() => mockRemote.deletePaymentMethod(id: 1)).thenThrow(tException);

      final result = await repository.deletePaymentMethod(id: 1);

      expect(result, Left<Failure, void>(tExceptionFailure));
    });
  });
}
