part of '../home_page.dart';

mixin HomeMixin on State<HomePage> {
  HomeBloc get bloc => context.read<HomeBloc>();

  void _handleStates(BuildContext context, HomeState state) {
    if (state is HomeFailureState) {
      showErrorMessage(context, message: state.message);
    }
  }

  void _reloadHome() {
    bloc.add(const RefreshHomeEvent());
  }
}
