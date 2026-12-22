import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repository/auth_repository.dart';
import 'package:core/core.dart';

class OtpLogin extends UsecaseWithParams<UserEntity, OtpLoginParams> {
  const new(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<UserEntity> call(OtpLoginParams params) => _repository.otpLogin(code: params.code);
}

final class OtpLoginParams {
  const new({required this.code});

  final String code;
}
