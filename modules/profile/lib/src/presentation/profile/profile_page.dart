import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';
import 'package:profile/src/domain/entities/profile_user_entity.dart';
import 'package:profile/src/presentation/edit_profile/args/edit_profile_args.dart';
import 'package:profile/src/presentation/profile/bloc/profile_bloc.dart';

class ProfilePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.profile)),
    body: SafeAreaWithMinimum(
      minimum: Dimensions.kPaddingAll16,
      child: BlocBuilder<ProfileBloc, ProfileState>(
        buildWhen: (prev, curr) => prev != curr,
        builder: (context, state) => switch (state) {
          ProfileInitialState() || ProfileLoadingState() => const Center(child: CircularProgressIndicator.adaptive()),
          ProfileUpdatedState() => _ProfileContentView(user: state.user),
          ProfileFailureState() => _ProfileFailureView(
            message: state.message,
            onReload: () => context.read<ProfileBloc>().add(const GetProfileEvent()),
          ),
          ProfileLoadedState() => _ProfileContentView(user: state.user),
          ProfileUpdatingState() => Dimensions.kZeroBox,
        },
      ),
    ),
    bottomNavigationBar: SafeAreaWithMinimum(
      minimum: Dimensions.kPaddingAll16,
      child: BlocBuilder<ProfileBloc, ProfileState>(
        buildWhen: (prev, curr) => curr is ProfileLoadedState || curr is ProfileUpdatedState,
        builder: (_, state) => switch (state) {
          ProfileLoadedState(:final version) ||
          ProfileUpdatedState(:final version) => Text(version.version, textAlign: TextAlign.center),
          _ => Dimensions.kZeroBox,
        },
      ),
    ),
  );
}

final class _ProfileFailureView extends StatelessWidget {
  const new({required this.message, required this.onReload});

  final String message;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyLarge?.copyWith(color: context.colorScheme.error),
        ),
        Dimensions.kGap16,
        CustomLoadingButton(onPressed: onReload, child: Text(context.l10n.retryButton)),
      ],
    ),
  );
}

final class _ProfileContentView extends StatelessWidget {
  const new({required this.user});

  final ProfileUserEntity user;

  String get _phone => (user.phone ?? '').trim();

  String _displayName(BuildContext context) {
    final name = '${user.firstName} ${user.lastName}'.trim();
    return name.isEmpty ? context.l10n.defaultUserName : name;
  }

  String _initials(BuildContext context) {
    final parts = _displayName(context).split(' ').where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0]).join().toUpperCase();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.profile,
          style: context.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: context.color.textPrimary,
          ),
        ),
        Dimensions.kGap24,
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: context.color.background,
                child: Text(
                  _initials(context),
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: context.color.textSecondary,
                  ),
                ),
              ),
              Dimensions.kGap16,
              Text(
                _displayName(context),
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.color.textPrimary,
                ),
              ),
              if (_phone.isNotEmpty) ...[
                Dimensions.kGap4,
                Text(
                  phoneFormat(_phone),
                  style: context.textTheme.bodyMedium?.copyWith(color: context.color.textSecondary),
                ),
              ],
              Dimensions.kGap16,
              CustomLoadingButton(
                onPressed: () async {
                  final result = await context.pushNamed(Routes.editProfile, extra: EditProfileArgs(user: user));
                  if (result is bool && result && context.mounted) {
                    context.read<ProfileBloc>().add(const GetProfileEvent());
                  }
                },
                child: Text(context.l10n.editProfile),
              ),
            ],
          ),
        ),
        Dimensions.kGap32,
        _ProfileSectionTitle(title: context.l10n.accountSectionTitle),
        _ProfileMenuItem(
          icon: Icons.settings_outlined,
          title: context.l10n.settings,
          onTap: () async {
            await context.pushNamed(Routes.settings);
          },
        ),
        _ProfileMenuItem(
          icon: Icons.notifications_outlined,
          title: context.l10n.notificationsTitle,
          onTap: () async {
            await context.pushNamed(Routes.notifications);
          },
        ),
        _ProfileMenuItem(
          icon: Icons.payment_outlined,
          title: context.l10n.paymentMethodsTitle,
          onTap: () async {
            await context.pushNamed(Routes.paymentMethods);
          },
        ),
        _ProfileMenuItem(icon: Icons.location_on_outlined, title: context.l10n.addressesTitle),
        Dimensions.kGap24,
        _ProfileSectionTitle(title: context.l10n.supportSectionTitle),
        _ProfileMenuItem(icon: Icons.help_outline, title: context.l10n.helpCenterTitle),
      ],
    ),
  );
}

final class _ProfileSectionTitle extends StatelessWidget {
  const new({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: Dimensions.kPaddingLeft4Bottom8,
    child: Text(
      title,
      style: context.textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: context.color.textSecondary,
        letterSpacing: 1,
      ),
    ),
  );
}

final class _ProfileMenuItem extends StatelessWidget {
  const new({required this.icon, required this.title, this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: context.color.textPrimary),
    title: Text(
      title,
      style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500, color: context.color.textPrimary),
    ),
    trailing: Icon(Icons.chevron_right, color: context.color.textSecondary),
  );
}
