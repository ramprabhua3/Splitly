import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/phone_input_page.dart';
import '../../features/auth/presentation/pages/otp_page.dart';
import '../../features/auth/presentation/pages/profile_setup_page.dart';
import '../../features/auth/presentation/pages/vpa_setup_page.dart';
import '../../features/groups/presentation/pages/home_page.dart';
import '../../features/groups/presentation/pages/group_detail_page.dart';
import '../../features/groups/presentation/pages/create_group_page.dart';
import '../../features/groups/presentation/pages/join_group_page.dart';
import '../../features/expenses/presentation/pages/add_expense_page.dart';
import '../../features/expenses/presentation/pages/expense_detail_page.dart';
import '../../features/settlements/presentation/pages/settlements_page.dart';
import '../../features/settlements/presentation/pages/settlement_detail_page.dart';
import '../../features/activity/presentation/pages/activity_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/manage_vpa_page.dart';
import '../../features/profile/presentation/pages/export_page.dart';
import '../widgets/app_shell.dart';

// ---------------------------------------------------------------------------
// Route names (use these constants everywhere instead of raw strings)
// ---------------------------------------------------------------------------
abstract final class Routes {
  static const splash = '/splash';
  static const phoneInput = '/onboarding/phone';
  static const otp = '/onboarding/otp';
  static const profileSetup = '/onboarding/profile';
  static const vpaSetup = '/onboarding/vpa';
  static const home = '/home';
  static const groupDetail = '/home/group/:gid';
  static const addExpense = '/home/group/:gid/add-expense';
  static const expenseDetail = '/home/group/:gid/expense/:eid';
  static const groupSettings = '/home/group/:gid/settings';
  static const activity = '/activity';
  static const settle = '/settle';
  static const settlementDetail = '/settle/:sid';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const manageVpa = '/profile/vpa';
  static const notifications = '/profile/notifications';
  static const exportData = '/profile/export';
  static const export = '/profile/export';
  static const onboarding = '/onboarding/phone';
  static const join = '/join/:token';
}

// ---------------------------------------------------------------------------
// Router provider
// ---------------------------------------------------------------------------
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final user = Supabase.instance.client.auth.currentUser;
      final isAuth = user != null;
      final path = state.uri.path;

      final onboarding = path.startsWith('/onboarding');
      final isJoin = path.startsWith('/join');
      final isSplash = path == Routes.splash;

      if (isSplash || isJoin) return null;
      if (!isAuth && !onboarding) return Routes.phoneInput;
      if (isAuth && onboarding) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, __) => const SplashPage(),
      ),

      // Onboarding
      GoRoute(path: Routes.phoneInput, builder: (_, __) => const PhoneInputPage()),
      GoRoute(
        path: Routes.otp,
        builder: (_, state) => OtpPage(phone: state.uri.queryParameters['phone'] ?? ''),
      ),
      GoRoute(path: Routes.profileSetup, builder: (_, __) => const ProfileSetupPage()),
      GoRoute(path: Routes.vpaSetup, builder: (_, __) => const VpaSetupPage()),

      // Join via shareable link (public — no auth guard)
      GoRoute(
        path: Routes.join,
        builder: (_, state) => JoinGroupPage(token: state.pathParameters['token'] ?? ''),
      ),

      // Main shell (bottom nav)
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: Routes.home,
            pageBuilder: (_, __) => const NoTransitionPage(child: HomePage()),
            routes: [
              GoRoute(
                path: 'group/:gid',
                builder: (_, state) =>
                    GroupDetailPage(groupId: state.pathParameters['gid']!),
                routes: [
                  GoRoute(
                    path: 'add-expense',
                    builder: (_, state) =>
                        AddExpensePage(groupId: state.pathParameters['gid']!),
                  ),
                  GoRoute(
                    path: 'expense/:eid',
                    builder: (_, state) => ExpenseDetailPage(
                      groupId: state.pathParameters['gid']!,
                      expenseId: state.pathParameters['eid']!,
                    ),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (_, state) =>
                        GroupDetailPage(groupId: state.pathParameters['gid']!, showSettings: true),
                  ),
                ],
              ),
              GoRoute(
                path: 'create-group',
                builder: (_, __) => const CreateGroupPage(),
              ),
            ],
          ),
          GoRoute(
            path: Routes.activity,
            pageBuilder: (_, __) => const NoTransitionPage(child: ActivityPage()),
          ),
          GoRoute(
            path: Routes.settle,
            pageBuilder: (_, __) => const NoTransitionPage(child: SettlementsPage()),
            routes: [
              GoRoute(
                path: ':sid',
                builder: (_, state) =>
                    SettlementDetailPage(settlementId: state.pathParameters['sid']!),
              ),
            ],
          ),
          GoRoute(
            path: Routes.profile,
            pageBuilder: (_, __) => const NoTransitionPage(child: ProfilePage()),
            routes: [
              GoRoute(path: 'edit', builder: (_, __) => const EditProfilePage()),
              GoRoute(path: 'vpa', builder: (_, __) => const ManageVpaPage()),
              GoRoute(path: 'notifications', builder: (_, __) => const NotificationsPage()),
              GoRoute(path: 'export', builder: (_, __) => const ExportPage()),
            ],
          ),
        ],
      ),
    ],
  );
});

// Listens to Supabase auth state and triggers GoRouter redirect on change.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(Ref ref) {
    Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      notifyListeners();
    });
  }
}
