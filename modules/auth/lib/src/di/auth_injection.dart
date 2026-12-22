import 'dart:async';

import 'package:auth/src/data/datasource/auth_local_data_source.dart';
import 'package:auth/src/data/datasource/auth_remote_data_source.dart';
import 'package:auth/src/data/repository/auth_repository_impl.dart';
import 'package:auth/src/domain/repository/auth_repository.dart';
import 'package:auth/src/domain/usecases/login.dart';
import 'package:auth/src/domain/usecases/otp_login.dart';
import 'package:auth/src/presentation/login/bloc/login_bloc.dart';
import 'package:auth/src/presentation/otp_login/bloc/otp_login_bloc.dart';
import 'package:core/core.dart';

final class AuthInjection implements Injection {
  const new();

  @override
  FutureOr<void> registerDependencies({required Injector di}) {
    di
      /// data
      ..registerLazySingleton<AuthLocalDataSource>(() => AuthLocalDataSourceImpl(di.get()))
      ..registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(di.get()))
      /// domain
      ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(di.get(), di.get()))
      /// usecases
      ..registerLazySingleton<Login>(() => Login(di.get()))
      ..registerLazySingleton<OtpLogin>(() => OtpLogin(di.get()))
      /// blocs
      ..registerFactory(() => LoginBloc(di.get()))
      ..registerFactory(() => OtpLoginBloc(di.get()));
  }
}
