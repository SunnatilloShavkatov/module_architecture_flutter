import 'package:flutter_test/flutter_test.dart';
import 'package:payments/src/data/models/payment_method_model.dart';
import 'package:payments/src/domain/entities/payment_method_entity.dart';

void main() {
  group('PaymentMethodModel', () {
    const tMap = {'id': 1, 'cardLast4': '1111', 'cardBrand': 'Visa', 'expiryDate': '12/30', 'isDefault': true};
    const tModel = PaymentMethodModel(
      id: 1,
      cardLast4: '1111',
      cardBrand: 'Visa',
      expiryDate: '12/30',
      isDefault: true,
    );

    test('is a PaymentMethodEntity', () => expect(tModel, isA<PaymentMethodEntity>()));

    test('fromMap reads every field', () => expect(PaymentMethodModel.fromMap(tMap), tModel));

    test('toMap writes every field', () => expect(tModel.toMap(), tMap));

    test('fromMap falls back to defaults for missing fields', () {
      expect(
        PaymentMethodModel.fromMap(const {}),
        const PaymentMethodModel(id: 0, cardLast4: '', cardBrand: '', expiryDate: '', isDefault: false),
      );
    });

    test('never keeps the full card number, even when the response contains it', () {
      final model = PaymentMethodModel.fromMap(const {...tMap, 'cardNumber': '4111111111111111'});

      expect(model, tModel);
      expect(model.toMap(), isNot(contains('cardNumber')));
      expect(model.toString(), isNot(contains('4111111111111111')));
    });
  });
}
