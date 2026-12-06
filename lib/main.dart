import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_button.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/pages/login_page.dart';
import 'features/feedback_flow/feedback_flow_cubit.dart';
import 'features/user_details/presentation/pages/user_details_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const _Bootstrap());
}

/// Initialises storage/DI, showing a retry screen if the database can't open.
class _Bootstrap extends StatefulWidget {
  const _Bootstrap();

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  late Future<void> _init = configureDependencies();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _init,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: const Scaffold(body: SizedBox.shrink()),
          );
        }
        if (snap.hasError) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.storage_rounded,
                            size: 40, color: AppColors.error),
                        const SizedBox(height: 16),
                        Text('Storage unavailable',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(
                          'FeedbackHub could not open its local database.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          label: 'Retry',
                          expand: false,
                          onPressed: () =>
                              setState(() => _init = configureDependencies()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return const FeedbackHubApp();
      },
    );
  }
}

class FeedbackHubApp extends StatelessWidget {
  const FeedbackHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(
            value: getIt<AuthBloc>()..add(const AuthStarted())),
        BlocProvider<FeedbackFlowCubit>.value(
            value: getIt<FeedbackFlowCubit>()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        navigatorKey: AppRouter.navigatorKey,
        onGenerateRoute: AppRouter.onGenerateRoute,
        // Logging out from anywhere unwinds the stack back to the auth gate.
        builder: (context, child) => BlocListener<AuthBloc, AuthState>(
          listenWhen: (p, c) =>
              p.isAuthenticated && c.status == AuthStatus.unauthenticated,
          listener: (_, _) {
            getIt<FeedbackFlowCubit>().reset();
            AppRouter.navigatorKey.currentState?.popUntil((r) => r.isFirst);
          },
          child: child!,
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (p, c) =>
          p.isAuthenticated != c.isAuthenticated ||
          (p.status == AuthStatus.unknown) != (c.status == AuthStatus.unknown),
      builder: (context, auth) {
        final Widget child;
        if (auth.status == AuthStatus.unknown) {
          child =
              const Scaffold(key: ValueKey('splash'), body: SizedBox.shrink());
        } else if (auth.isAuthenticated) {
          // Re-keyed per submission so "Submit another" gets a pristine form.
          child = BlocSelector<FeedbackFlowCubit, FeedbackDraft, String>(
            key: const ValueKey('home'),
            selector: (d) => d.submissionId,
            builder: (_, id) => UserDetailsPage(key: ValueKey(id)),
          );
        } else {
          child = const LoginPage(key: ValueKey('login'));
        }
        return AnimatedSwitcher(
          duration: AppMotion.medium,
          switchInCurve: AppMotion.curve,
          child: child,
        );
      },
    );
  }
}
