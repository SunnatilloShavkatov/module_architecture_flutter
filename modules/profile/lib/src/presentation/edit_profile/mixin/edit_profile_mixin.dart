part of '../edit_profile_page.dart';

mixin EditProfileMixin on State<EditProfilePage> {
  late final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController = TextEditingController(text: widget.args.user.username ?? '');
  late final TextEditingController _phoneController = TextEditingController(text: widget.args.user.phone ?? '');
  late final TextEditingController _firstNameController = TextEditingController(text: widget.args.user.firstName);
  late final TextEditingController _lastNameController = TextEditingController(text: widget.args.user.lastName);
  late final TextEditingController _specializationController = TextEditingController(
    text: widget.args.user.specialization ?? '',
  );

  ProfileBloc get bloc => context.read<ProfileBloc>();

  void _handleStates(BuildContext context, ProfileState state) {
    if (!context.mounted) {
      return;
    } else if (state is ProfileUpdatedState) {
      showSuccessMessage(context, message: context.l10n.profileUpdatedSuccess);
      context.pop(true);
    } else if (state is ProfileFailureState) {
      showErrorMessage(context, message: state.message);
    }
  }

  void _submitPressed() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    bloc.add(
      UpdateProfileEvent(
        username: _usernameController.text.trim(),
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phone: _phoneController.text.trim(),
        specialization: _specializationController.text.trim(),
      ),
    );
  }

  void _disposeMixin() {
    _usernameController.dispose();
    _phoneController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _specializationController.dispose();
  }
}
