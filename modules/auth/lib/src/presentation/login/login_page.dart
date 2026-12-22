import 'package:auth/src/presentation/login/bloc/login_bloc.dart';
import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';

part 'mixin/login_mixin.dart';

class LoginPage extends StatefulWidget {
  const new({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with LoginMixin {
  @override
  void dispose() {
    _disposeMixin();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LoginBloc, LoginState>(
    buildWhen: (prev, curr) => curr is LoginLoadingState || prev is LoginLoadingState,
    listenWhen: (prev, curr) => curr is LoginFailureState || curr is LoginSuccessState,
    listener: _handleStates,
    builder: (context, state) => Scaffold(
      body: SafeAreaWithMinimum(
        minimum: Dimensions.kPaddingAll16,
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              padding: Dimensions.kPaddingAll24,
              decoration: BoxDecoration(
                color: context.colorScheme.surface,
                borderRadius: Dimensions.kRadius20,
                boxShadow: [
                  BoxShadow(
                    color: context.color.onBackground.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.l10n.appName, textAlign: TextAlign.center, style: context.textTheme.headlineSmall),
                    Dimensions.kGap8,
                    Text(context.l10n.loginTitle, textAlign: TextAlign.center, style: context.textTheme.titleLarge),
                    Dimensions.kGap8,
                    Text(
                      context.l10n.loginSubtitle,
                      textAlign: TextAlign.center,
                      style: context.textStyle.defaultW400x14.copyWith(color: context.color.textSecondary),
                    ),
                    Dimensions.kGap20,
                    TextFormField(
                      controller: _emailController,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: context.l10n.emailLabel,
                        hintText: 'email@example.com',
                        filled: true,
                        fillColor: context.color.background,
                        border: const OutlineInputBorder(
                          borderRadius: Dimensions.kBorderRadius12,
                          borderSide: BorderSide.none,
                        ),
                      ),
                      validator: _emailValidator,
                    ),
                    Dimensions.kGap12,
                    TextFormField(
                      controller: _passwordController,
                      textInputAction: TextInputAction.done,
                      obscureText: _isPasswordObscured,
                      decoration: InputDecoration(
                        labelText: context.l10n.passwordLabel,
                        hintText: context.l10n.passwordHint,
                        filled: true,
                        fillColor: context.color.background,
                        border: const OutlineInputBorder(
                          borderRadius: Dimensions.kBorderRadius12,
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          onPressed: _togglePasswordVisibility,
                          icon: Icon(_isPasswordObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        ),
                      ),
                      validator: _passwordValidator,
                      onFieldSubmitted: (_) => _submitPressed(),
                    ),
                    Dimensions.kGap12,
                    Row(
                      children: [
                        ConstrainedBox(
                          constraints: Dimensions.kBoxConstraints24,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (value) => _setRememberMe(isChecked: value ?? false),
                            activeColor: context.color.primary,
                          ),
                        ),
                        Dimensions.kGap8,
                        Text(context.l10n.rememberMe),
                      ],
                    ),
                    if (_errorMessage != null) ...[
                      Dimensions.kGap8,
                      Text(
                        _errorMessage!,
                        style: context.textStyle.defaultW400x14.copyWith(color: context.colorScheme.error),
                      ),
                    ],
                    Dimensions.kGap12,
                    CustomLoadingButton(
                      isLoading: state is LoginLoadingState,
                      onPressed: _submitPressed,
                      child: Text(context.l10n.loginButton),
                    ),
                    Dimensions.kGap8,
                    TextButton(onPressed: _openOtpPage, child: Text(context.l10n.telegramLogin)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
