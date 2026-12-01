import 'package:home/src/domain/entities/home_business_entity.dart';

class HomeBusinessModel extends HomeBusinessEntity {
  const new({
    required super.id,
    required super.name,
    required super.rating,
    required super.reviewCount,
    required super.imageUrl,
    required super.distance,
    required super.waitTime,
    required super.isOpen,
    required super.description,
    required super.workingHours,
    required super.phoneNumber,
    required super.address,
  });

  factory fromMap(Map<String, dynamic> map) => HomeBusinessModel(
    id: '${map['id'] ?? ''}',
    name: (map['name'] as String?) ?? '',
    rating: (map['rating'] is num) ? (map['rating'] as num).toDouble() : 0.0,
    reviewCount: (map['reviewCount'] as int?) ?? 0,
    imageUrl: (map['imageUrl'] as String?) ?? '',
    distance: (map['distance'] as String?) ?? 'N/A',
    waitTime: (map['waitTime'] as String?) ?? 'Unknown',
    isOpen: (map['isOpen'] as bool?) ?? false,
    description: (map['description'] as String?) ?? '',
    workingHours: (map['workingHours'] as String?) ?? '9AM - 8PM',
    phoneNumber: (map['phoneNumber'] as String?) ?? '',
    address: (map['address'] as String?) ?? '',
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'rating': rating,
    'reviewCount': reviewCount,
    'imageUrl': imageUrl,
    'distance': distance,
    'waitTime': waitTime,
    'isOpen': isOpen,
    'description': description,
    'workingHours': workingHours,
    'phoneNumber': phoneNumber,
    'address': address,
  };
}
