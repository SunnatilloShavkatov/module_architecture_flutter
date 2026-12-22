part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const new();
}

final class GetHomeEvent extends HomeEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class RefreshHomeEvent extends HomeEvent {
  const new();

  @override
  List<Object?> get props => [];
}
