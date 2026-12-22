part of 'otp_login_bloc.dart';

sealed class OtpLoginEvent extends Equatable {
  const new();
}

final class SubmitOtpLoginEvent extends OtpLoginEvent {
  const new({required this.code});

  final String code;

  @override
  List<Object?> get props => [code];
}
