part of '../login_page.dart';

mixin LoginMixin on State<LoginPage> {
  late final TextEditingController _emailController = TextEditingController();
  late final TextEditingController _passwordController = TextEditingController();
  late final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isPasswordObscured = true;
  bool _rememberMe = false;
  String? _errorMessage;

  LoginBloc get bloc => context.read<LoginBloc>();

  String? _emailValidator(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return context.l10n.emailRequired;
    }
    return null;
  }

  String? _passwordValidator(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return context.l10n.passwordRequired;
    }
    return null;
  }

  void _togglePasswordVisibility() {
    setState(() => _isPasswordObscured = !_isPasswordObscured);
  }

  void _setRememberMe({required bool isChecked}) {
    setState(() => _rememberMe = isChecked);
  }

  void _handleStates(BuildContext context, LoginState state) {
    if (state is LoginFailureState) {
      // No setState: leaving LoginLoadingState already rebuilds the page.
      _errorMessage = state.message;
      return;
    } else if (state is LoginSuccessState) {
      if (!context.mounted) {
        return;
      }
      showSuccessMessage(context, message: '${context.l10n.loginSuccessMessage}: ${state.user.email}');
      context.goNamed(Routes.mainHome);
    }
  }

  void _submitPressed() {
    final currentForm = _formKey.currentState;
    if (currentForm == null || !currentForm.validate()) {
      return;
    }
    _errorMessage = null;
    bloc.add(SubmitLoginEvent(email: _emailController.text.trim(), password: _passwordController.text.trim()));
  }

  void _openOtpPage() {
    context.pushNamed(Routes.otpLogin).ignore();
  }

  void _disposeMixin() {
    _emailController.dispose();
    _passwordController.dispose();
  }
}
