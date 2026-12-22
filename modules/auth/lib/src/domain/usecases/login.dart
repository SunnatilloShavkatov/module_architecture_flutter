import 'package:auth/src/domain/entities/user_entity.dart';
import 'package:auth/src/domain/repository/auth_repository.dart';
import 'package:core/core.dart';

class Login extends UsecaseWithParams<UserEntity, LoginParams> {
  const new(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<UserEntity> call(LoginParams params) =>
      _repository.login(email: params.email, password: params.password);
}

final class LoginParams {
  const new({required this.email, required this.password});

  final String email;
  final String password;
}
