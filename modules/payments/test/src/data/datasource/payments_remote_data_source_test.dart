import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:payments/src/data/datasource/payments_api_paths.dart';
import 'package:payments/src/data/datasource/payments_remote_data_source.dart';
import 'package:payments/src/data/models/payment_method_model.dart';

class _MockNetworkProvider extends Mock implements NetworkProvider;

Matcher _throwsServerException(String key) => throwsA(
  isA<ServerException>().having((e) => e.message, 'message', LocalizedMessages.instance.tr(key, locale: 'en')),
);

void main() {
  late PaymentsRemoteDataSource dataSource;
  late _MockNetworkProvider mockNetworkProvider;

  const tMap = {'id': 1, 'cardLast4': '1111', 'cardBrand': 'Visa', 'expiryDate': '12/30', 'isDefault': true};
  const tModel = PaymentMethodModel(id: 1, cardLast4: '1111', cardBrand: 'Visa', expiryDate: '12/30', isDefault: true);
  // Published test card number.
  const tCardNumber = '4111111111111111';

  When<Future<Response<List<dynamic>>>> whenGet() => when(
    () => mockNetworkProvider.fetchMethod<List<dynamic>>(
      PaymentsApiPaths.clientPaymentMethods,
      methodType: RMethodTypes.get,
    ),
  );

  When<Future<Response<Map<String, dynamic>>>> whenPost() => when(
    () => mockNetworkProvider.fetchMethod<Map<String, dynamic>>(
      PaymentsApiPaths.clientPaymentMethods,
      methodType: RMethodTypes.post,
      data: any(named: 'data'),
    ),
  );

  When<Future<Response<dynamic>>> whenDelete() => when(
    () => mockNetworkProvider.fetchMethod<dynamic>(
      PaymentsApiPaths.clientPaymentMethodById(1),
      methodType: RMethodTypes.delete,
    ),
  );

  Future<PaymentMethodModel> addPaymentMethod() => dataSource.addPaymentMethod(
    cardNumber: tCardNumber,
    cardLast4: '1111',
    cardBrand: 'Visa',
    expiryDate: '12/30',
    isDefault: true,
  );

  setUp(() {
    mockNetworkProvider = _MockNetworkProvider();
    when(() => mockNetworkProvider.locale).thenReturn('en');
    dataSource = PaymentsRemoteDataSourceImpl(mockNetworkProvider);
  });

  group('PaymentsRemoteDataSourceImpl.getPaymentMethods', () {
    test('maps the response', () async {
      whenGet().thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: [tMap]));

      expect(await dataSource.getPaymentMethods(), const [tModel]);
    });

    test('returns an empty list when data is null', () async {
      whenGet().thenAnswer((_) async => Response(requestOptions: RequestOptions()));

      expect(await dataSource.getPaymentMethods(), isEmpty);
    });

    test('maps a wrong field type to ServerException', () async {
      whenGet().thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(),
          data: [
            {'id': 'one'},
          ],
        ),
      );

      await expectLater(dataSource.getPaymentMethods, _throwsServerException(LocalizationKeys.typeError));
    });
  });

  group('PaymentsRemoteDataSourceImpl.addPaymentMethod', () {
    test('posts exactly the documented body and maps the response', () async {
      whenPost().thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: tMap));

      expect(await addPaymentMethod(), tModel);

      final body = verify(
        () => mockNetworkProvider.fetchMethod<Map<String, dynamic>>(
          PaymentsApiPaths.clientPaymentMethods,
          methodType: RMethodTypes.post,
          data: captureAny(named: 'data'),
        ),
      ).captured.single;
      expect(body, {
        'cardNumber': tCardNumber,
        'cardLast4': '1111',
        'cardBrand': 'Visa',
        'expiryDate': '12/30',
        'isDefault': true,
      });
    });

    test('returns a model with defaults when data is null', () async {
      whenPost().thenAnswer((_) async => Response(requestOptions: RequestOptions()));

      expect(await addPaymentMethod(), PaymentMethodModel.fromMap(const {}));
    });

    test('maps a wrong field type to ServerException', () async {
      whenPost().thenAnswer((_) async => Response(requestOptions: RequestOptions(), data: {'id': 'one'}));

      await expectLater(addPaymentMethod, _throwsServerException(LocalizationKeys.typeError));
    });
  });

  group('PaymentsRemoteDataSourceImpl.deletePaymentMethod', () {
    test('sends a delete request for the given id', () async {
      whenDelete().thenAnswer((_) async => Response(requestOptions: RequestOptions()));

      await dataSource.deletePaymentMethod(id: 1);

      verify(
        () =>
            mockNetworkProvider.fetchMethod<dynamic>('/api/payment-methods/1/client', methodType: RMethodTypes.delete),
      ).called(1);
    });
  });

  final Map<String, (void Function(Object error), Future<void> Function())> requests = {
    'getPaymentMethods': ((error) => whenGet().thenThrow(error), () => dataSource.getPaymentMethods()),
    'addPaymentMethod': ((error) => whenPost().thenThrow(error), addPaymentMethod),
    'deletePaymentMethod': ((error) => whenDelete().thenThrow(error), () => dataSource.deletePaymentMethod(id: 1)),
  };

  for (final MapEntry(key: name, value: (stubError, request)) in requests.entries) {
    group('PaymentsRemoteDataSourceImpl.$name error handling', () {
      test('rethrows ServerException unchanged', () async {
        const exception = ServerException(message: 'Unavailable', statusCode: 503);
        stubError(exception);

        await expectLater(request, throwsA(same(exception)));
      });

      test('rethrows other exceptions unchanged', () async {
        final exception = Exception('Unexpected');
        stubError(exception);

        await expectLater(request, throwsA(same(exception)));
      });

      test('maps FormatException to ServerException', () async {
        stubError(const FormatException('Bad format'));

        await expectLater(request, _throwsServerException(LocalizationKeys.formatException));
      });

      test('maps other errors to ServerException', () async {
        stubError(StateError('Broken'));

        await expectLater(request, _throwsServerException(LocalizationKeys.unknownError));
      });
    });
  }
}
