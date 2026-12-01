import 'package:payments/src/domain/entities/payment_method_entity.dart';

class PaymentMethodModel extends PaymentMethodEntity {
  const new({
    required super.id,
    required super.cardLast4,
    required super.cardBrand,
    required super.expiryDate,
    required super.isDefault,
  });

  factory fromMap(Map<String, dynamic> map) => PaymentMethodModel(
    id: (map['id'] as int?) ?? 0,
    cardLast4: (map['cardLast4'] as String?) ?? '',
    cardBrand: (map['cardBrand'] as String?) ?? '',
    expiryDate: (map['expiryDate'] as String?) ?? '',
    isDefault: (map['isDefault'] as bool?) ?? false,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'cardLast4': cardLast4,
    'cardBrand': cardBrand,
    'expiryDate': expiryDate,
    'isDefault': isDefault,
  };
}
