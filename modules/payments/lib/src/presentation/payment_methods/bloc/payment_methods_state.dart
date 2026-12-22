part of 'payment_methods_bloc.dart';

sealed class PaymentMethodsState extends Equatable {
  const new();
}

final class PaymentMethodsInitialState extends PaymentMethodsState {
  const new();

  @override
  List<Object?> get props => [];
}

final class PaymentMethodsLoadingState extends PaymentMethodsState {
  const new();

  @override
  List<Object?> get props => [];
}

final class PaymentMethodsLoadedState extends PaymentMethodsState {
  const new({required this.paymentMethods});

  final List<PaymentMethodEntity> paymentMethods;

  @override
  List<Object?> get props => [paymentMethods];
}

final class AddPaymentMethodSuccessState extends PaymentMethodsState {
  const new({required this.paymentMethods});

  final List<PaymentMethodEntity> paymentMethods;

  @override
  List<Object?> get props => [paymentMethods];
}

final class DeletePaymentMethodSuccessState extends PaymentMethodsState {
  const new({required this.paymentMethods});

  final List<PaymentMethodEntity> paymentMethods;

  @override
  List<Object?> get props => [paymentMethods];
}

final class PaymentMethodsFailureState extends PaymentMethodsState {
  const new({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
