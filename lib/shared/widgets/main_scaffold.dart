import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../features/dashboard/presentation/dashboard_notifier.dart';
import '../../features/transactions/presentation/quick_add_sheet.dart';

class MainScaffold extends StatelessWidget {
  const MainScaffold({
    super.key,
    required this.child,
    required this.location,
  });

  final Widget child;
  final String location;

  static const _tabs = [
    _TabItem(label: 'Home', icon: Icons.home_outlined, route: '/dashboard'),
    _TabItem(label: 'Transactions', icon: Icons.swap_horiz, route: '/dashboard/transactions'),
    _TabItem(label: 'Budget', icon: Icons.pie_chart_outline, route: '/dashboard/budget'),
    _TabItem(label: 'Reports', icon: Icons.bar_chart, route: '/dashboard/reports'),
    _TabItem(label: 'Settings', icon: Icons.settings_outlined, route: '/dashboard/settings'),
  ];

  int get _currentIndex {
    for (var i = _tabs.length - 1; i >= 0; i--) {
      if (location.startsWith(_tabs[i].route)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      floatingActionButton: _showFab ? _Fab(location: location) : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => context.go(_tabs[i].route),
        items: _tabs
            .map((t) => BottomNavigationBarItem(icon: Icon(t.icon), label: t.label))
            .toList(),
      ),
    );
  }

  /// Show FAB on screens where quick-add makes sense.
  bool get _showFab =>
      location == '/dashboard' || location.startsWith('/dashboard/transactions');
}

class _Fab extends ConsumerWidget {
  const _Fab({required this.location});
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FloatingActionButton(
      backgroundColor: AppColors.moneyGreen,
      foregroundColor: Colors.black,
      onPressed: () async {
        final saved = await showQuickAddSheet(context);
        if (saved) {
          // Refresh the dashboard analytics so the new transaction is reflected.
          ref.invalidate(dashboardAnalyticsProvider);
        }
      },
      child: const Icon(Icons.add),
    );
  }
}

class _TabItem {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}
