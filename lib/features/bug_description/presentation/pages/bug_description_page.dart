import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/screen_shell.dart';
import '../../../../core/widgets/step_progress.dart';
import '../../../feedback_flow/feedback_flow_cubit.dart';
import '../bloc/bug_description_bloc.dart';

class BugDescriptionPage extends StatelessWidget {
  const BugDescriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BugDescriptionBloc(getIt<FeedbackFlowCubit>()),
      child: const _BugDescriptionView(),
    );
  }
}

class _BugDescriptionView extends StatefulWidget {
  const _BugDescriptionView();

  @override
  State<_BugDescriptionView> createState() => _BugDescriptionViewState();
}

class _BugDescriptionViewState extends State<_BugDescriptionView> {
  late final TextEditingController _controller;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
        text: context.read<BugDescriptionBloc>().state.text);
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocListener<BugDescriptionBloc, BugDescriptionState>(
      listenWhen: (p, c) => !p.proceed && c.proceed,
      listener: (context, _) {
        FocusScope.of(context).unfocus();
        Navigator.of(context).pushNamed(AppRoutes.media);
      },
      child: BlocBuilder<BugDescriptionBloc, BugDescriptionState>(
        builder: (context, state) {
          final nearLimit = state.length > state.maxLength * 0.9;
          return ScreenShell(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            bottom: Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Back',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    label: 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context
                        .read<BugDescriptionBloc>()
                        .add(const BugDescriptionSubmitted()),
                  ),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FadeSlideIn(child: StepProgress(current: 1)),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 70),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("What went wrong?",
                          style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'The more detail, the faster it can be fixed.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 140),
                  child: AnimatedContainer(
                    duration: AppMotion.fast,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: state.error != null
                            ? AppColors.error
                            : _focus.hasFocus
                                ? AppColors.accent
                                : AppColors.border,
                        width: _focus.hasFocus || state.error != null ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _controller,
                          focusNode: _focus,
                          minLines: 9,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          textCapitalization: TextCapitalization.sentences,
                          cursorColor: AppColors.accent,
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: AppColors.ink),
                          onChanged: (v) => context
                              .read<BugDescriptionBloc>()
                              .add(BugDescriptionChanged(v)),
                          decoration: const InputDecoration(
                            hintText: 'Describe the issue…\n\n'
                                '• What were you trying to do?\n'
                                '• What happened instead?\n'
                                '• Steps to reproduce it',
                            hintMaxLines: 8,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${state.length} / ${state.maxLength}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: nearLimit
                                    ? AppColors.error
                                    : AppColors.inkTertiary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: AppMotion.fast,
                  curve: AppMotion.curve,
                  alignment: Alignment.topLeft,
                  child: state.error == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.only(top: 8, left: 2),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  size: 14, color: AppColors.error),
                              const SizedBox(width: 6),
                              Text(state.error!,
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(color: AppColors.error)),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
