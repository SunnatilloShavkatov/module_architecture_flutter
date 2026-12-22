part of '../otp_login_page.dart';

mixin OtpLoginMixin on State<OtpLoginPage> {
  late final TextEditingController _codeController = TextEditingController();
  String? _errorMessage;

  OtpLoginBloc get bloc => context.read<OtpLoginBloc>();

  Future<void> _openTelegramBot() async {
    final Uri url = Uri.parse(AppEnvironment.instance.config.telegramBotUrl);
    final bool opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (opened || !mounted) {
      return;
    }
    showErrorMessage(context, message: context.l10n.telegramAppNotFound);
  }

  void _handleStates(BuildContext context, OtpLoginState state) {
    if (state is OtpLoginFailureState) {
      _errorMessage = state.message;
    } else if (state is OtpLoginSuccessState) {
      if (!context.mounted) {
        return;
      }
      showSuccessMessage(context, message: '${context.l10n.loginSuccessMessage}: ${state.user.email}');
      context.goNamed(Routes.mainHome);
    }
  }

  void _submitPressed() {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      // setState: no event is sent on this path, so nothing else rebuilds the page.
      setState(() => _errorMessage = context.l10n.otpCodeRequired);
      return;
    }
    // No setState: entering OtpLoginLoadingState already rebuilds the page.
    _errorMessage = null;
    bloc.add(SubmitOtpLoginEvent(code: code));
  }

  void _goBackToLogin() {
    context.pop();
  }

  void _disposeMixin() {
    _codeController.dispose();
  }
}
