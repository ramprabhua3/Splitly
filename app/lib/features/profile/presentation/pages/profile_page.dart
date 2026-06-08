import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (user) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _AvatarSection(
              name: user?.displayName ?? 'User',
              phone: user?.phone ?? '',
              avatarUrl: user?.avatarUrl,
              onEdit: () => context.push(Routes.editProfile),
            ),
            const SizedBox(height: 24),
            _SectionHeader('Account'),
            _Tile(
              icon: Icons.payment_rounded,
              label: 'UPI / VPA Addresses',
              onTap: () => context.push(Routes.manageVpa),
            ),
            _Tile(
              icon: Icons.download_rounded,
              label: 'Export Expenses (CSV)',
              onTap: () => context.push(Routes.export),
            ),
            const SizedBox(height: 16),
            _SectionHeader('Preferences'),
            _Tile(
              icon: themeMode == ThemeMode.dark
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              label: 'Appearance',
              trailing: _ThemeToggle(),
            ),
            const SizedBox(height: 16),
            _SectionHeader('Support'),
            _Tile(icon: Icons.help_outline_rounded, label: 'Help & FAQ', onTap: () {}),
            _Tile(icon: Icons.privacy_tip_rounded, label: 'Privacy Policy', onTap: () {}),
            _Tile(icon: Icons.description_rounded, label: 'Terms of Service', onTap: () {}),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.negative),
              title: const Text('Sign Out', style: TextStyle(color: AppColors.negative)),
              onTap: () => _signOut(context, ref),
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'Splitly v1.0.0',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    await ref.read(supabaseClientProvider).auth.signOut();
    if (context.mounted) context.go(Routes.onboarding);
  }
}

class _AvatarSection extends StatelessWidget {
  const _AvatarSection({
    required this.name,
    required this.phone,
    this.avatarUrl,
    required this.onEdit,
  });

  final String name;
  final String phone;
  final String? avatarUrl;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
              backgroundColor: AppColors.primary.withOpacity(0.12),
              child: avatarUrl == null
                  ? Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 32, color: AppColors.primary),
                    )
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: onEdit,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                  child: const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(name, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(phone, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.2),
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, this.onTap, this.trailing});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded) : null),
        onTap: onTap,
      );
}

class _ThemeToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return Switch(
      value: mode == ThemeMode.dark,
      onChanged: (v) {
        ref.read(themeModeProvider.notifier).state =
            v ? ThemeMode.dark : ThemeMode.light;
      },
    );
  }
}
