import 'package:profile/src/domain/entities/profile_user_entity.dart';

class ProfileUserModel extends ProfileUserEntity {
  const new({
    required super.id,
    required super.email,
    required super.firstName,
    required super.lastName,
    required super.role,
    super.phone,
    super.username,
    super.specialization,
  });

  factory fromMap(Map<String, dynamic> map) => ProfileUserModel(
    id: ((map['userId'] ?? map['id']) as int?) ?? 0,
    email: (map['email'] as String?) ?? '',
    firstName: (map['firstName'] as String?) ?? '',
    lastName: (map['lastName'] as String?) ?? '',
    role: (map['role'] as String?) ?? 'CLIENT',
    phone: map['phone'] as String?,
    username: map['username'] as String?,
    specialization: map['specialization'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'userId': id,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
    'role': role,
    'phone': phone,
    'username': username,
    'specialization': specialization,
  };
}
