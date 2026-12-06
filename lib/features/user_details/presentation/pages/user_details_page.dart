import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/screen_shell.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../feedback_flow/feedback_flow_cubit.dart';
import '../bloc/user_details_bloc.dart';

class UserDetailsPage extends StatelessWidget {
  const UserDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserDetailsBloc(getIt<FeedbackFlowCubit>()),
      child: const _UserDetailsView(),
    );
  }
}

class _UserDetailsView extends StatefulWidget {
  const _UserDetailsView();

  @override
  State<_UserDetailsView> createState() => _UserDetailsViewState();
}

class _UserDetailsViewState extends State<_UserDetailsView> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final s = context.read<UserDetailsBloc>().state;
    _name = TextEditingController(text: s.name);
    _email = TextEditingController(text: s.email);
    _phone = TextEditingController(text: s.phone);
    void blur(FocusNode n, UserField f) => n.addListener(() {
          if (!n.hasFocus) {
            context.read<UserDetailsBloc>().add(UserDetailsBlurred(f));
          }
        });
    blur(_nameFocus, UserField.name);
    blur(_emailFocus, UserField.email);
    blur(_phoneFocus, UserField.phone);
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone]) {
      c.dispose();
    }
    for (final f in [_nameFocus, _emailFocus, _phoneFocus]) {
      f.dispose();
    }
    super.dispose();
  }

  void _submit() => context.read<UserDetailsBloc>().add(const UserDetailsSubmitted());

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need to sign in again to continue.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sign out')),
        ],
      ),
    );
    if (ok == true && mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocListener<UserDetailsBloc, UserDetailsState>(
      listenWhen: (p, c) =>
          p.status != c.status && c.status == UserDetailsStatus.valid,
      listener: (context, state) {
        FocusScope.of(context).unfocus();
        Navigator.of(context).pushNamed(AppRoutes.bugDescription);
      },
      child: BlocBuilder<UserDetailsBloc, UserDetailsState>(
        builder: (context, state) {
          final bloc = context.read<UserDetailsBloc>();
          return ScreenShell(
            appBar: AppBar(
              title: Text(AppConstants.appName,
                  style: theme.textTheme.titleMedium),
              actions: [
                IconButton(
                  tooltip: 'History',
                  icon: const Icon(Icons.history_rounded),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.history),
                ),
                IconButton(
                  tooltip: 'Export',
                  icon: const Icon(Icons.ios_share_rounded),
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.export),
                ),
                IconButton(
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: _confirmLogout,
                ),
                const SizedBox(width: 4),
              ],
            ),
            bottom: AppButton(
              label: 'Continue',
              icon: Icons.arrow_forward_rounded,
              onPressed: _submit,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FadeSlideIn(child: StepProgress(current: 0)),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 70),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Who is sharing feedback?',
                          style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'We use these details so the owner can follow up if needed.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 140),
                  child: Column(
                    children: [
                      AppTextField(
                        label: 'Full name',
                        hint: 'Jane Cooper',
                        controller: _name,
                        focusNode: _nameFocus,
                        errorText: state.nameError,
                        prefixIcon: Icons.person_outline_rounded,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        onChanged: (v) =>
                            bloc.add(UserDetailsChanged(UserField.name, v)),
                        onSubmitted: (_) => _emailFocus.requestFocus(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: 'Email address',
                        hint: 'jane@example.com',
                        controller: _email,
                        focusNode: _emailFocus,
                        errorText: state.emailError,
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        onChanged: (v) =>
                            bloc.add(UserDetailsChanged(UserField.email, v)),
                        onSubmitted: (_) => _phoneFocus.requestFocus(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        label: 'Contact number',
                        hint: '+1 555 010 0199',
                        controller: _phone,
                        focusNode: _phoneFocus,
                        errorText: state.phoneError,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9+\-\s().]')),
                          LengthLimitingTextInputFormatter(20),
                        ],
                        onChanged: (v) =>
                            bloc.add(UserDetailsChanged(UserField.phone, v)),
                        onSubmitted: (_) => _submit(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        size: 14, color: AppColors.inkTertiary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Stored only on this device.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
