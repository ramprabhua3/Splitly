import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    Routes.home,
    Routes.activity,
    Routes.settle,
    Routes.profile,
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    for (int i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i])) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _currentIndex(context);

    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _onAddTap(context),
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index > 1 ? index + 1 : index, // skip FAB slot
        onDestinationSelected: (i) {
          final realIndex = i > 1 ? i - 1 : i;
          context.go(_tabs[realIndex]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: SizedBox.shrink(), // FAB placeholder
            label: '',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments_rounded),
            label: 'Settle',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_circle_outlined),
            selectedIcon: Icon(Icons.account_circle_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _onAddTap(BuildContext context) {
    // Show bottom sheet with Manual / Scan options
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const _AddExpenseSheet(),
    );
  }
}

class _AddExpenseSheet extends StatelessWidget {
  const _AddExpenseSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.edit_rounded)),
            title: const Text('Manual Entry'),
            subtitle: const Text('Type in the expense details'),
            onTap: () {
              Navigator.pop(context);
              // Navigate to add expense — groupId resolved in AddExpensePage
              context.push('${Routes.home}/add-expense');
            },
          ),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.camera_alt_rounded)),
            title: const Text('Scan Receipt'),
            subtitle: const Text('Auto-fill from a photo'),
            onTap: () {
              Navigator.pop(context);
              context.push('/ocr/scan');
            },
          ),
        ],
      ),
    );
  }
}
