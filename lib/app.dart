import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_notifier.dart';
import 'features/auth/presentation/sign_in_screen.dart';
import 'features/auth/presentation/sign_up_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/budget/presentation/budget_screen.dart';
import 'features/reports/presentation/reports_screen.dart';
import 'features/settings/presentation/settings_notifier.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/transactions/presentation/transactions_screen.dart';
import 'shared/widgets/main_scaffold.dart';

part 'app.g.dart';

// ---------------------------------------------------------------------------
// Router
// ---------------------------------------------------------------------------

@riverpod
GoRouter router(Ref ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/auth/signin',
    redirect: (context, state) {
      final isAuth = authState.valueOrNull != null;
      final isLoading = authState.isLoading;
      final location = state.uri.toString();

      if (isLoading) return null; // Wait — no flicker to sign-in.

      final onAuthRoute = location.startsWith('/auth');

      if (!isAuth && !onAuthRoute) return '/auth/signin';
      if (isAuth && onAuthRoute) return '/dashboard';
      return null;
    },
    routes: [
      // Auth routes (no scaffold)
      GoRoute(path: '/auth/signin', builder: (context, state) => const SignInScreen()),
      GoRoute(path: '/auth/signup', builder: (context, state) => const SignUpScreen()),

      // App shell — all /dashboard/* share the BottomNavigationBar
      ShellRoute(
        builder: (context, state, child) => MainScaffold(
          location: state.uri.toString(),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/dashboard/transactions',
            builder: (context, state) => const TransactionsScreen(),
          ),
          GoRoute(
            path: '/dashboard/budget',
            builder: (context, state) => const BudgetScreen(),
          ),
          GoRoute(
            path: '/dashboard/reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/dashboard/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/dashboard/wallets',
            builder: (context, state) => const _PlaceholderScreen(title: 'Wallets'),
          ),
        ],
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// App widget
// ---------------------------------------------------------------------------

class MoneyTrackerApp extends ConsumerWidget {
  const MoneyTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp.router(
      title: 'MoneyTracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

// ---------------------------------------------------------------------------
// Placeholder — replaced per sprint
// ---------------------------------------------------------------------------

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          '$title — coming soon',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
