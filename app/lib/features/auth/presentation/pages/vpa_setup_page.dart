import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

class VpaSetupPage extends ConsumerStatefulWidget {
  const VpaSetupPage({super.key});

  @override
  ConsumerState<VpaSetupPage> createState() => _VpaSetupPageState();
}

class _VpaSetupPageState extends ConsumerState<VpaSetupPage> {
  final _vpaController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  static const _providers = [
    '@ybl', '@okaxis', '@oksbi', '@okhdfcbank', '@paytm', '@upi', '@apl', '@ibl',
  ];

  @override
  void dispose() {
    _vpaController.dispose();
    super.dispose();
  }

  String? _validateVpa(String? value) {
    if (value == null || value.isEmpty) return null; // optional
    final vpa = value.trim();
    if (!vpa.contains('@')) return 'Enter a valid UPI VPA (e.g. yourname@ybl)';
    if (vpa.split('@').length != 2) return 'Invalid VPA format';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vpa = _vpaController.text.trim();
    if (vpa.isEmpty) {
      context.go(Routes.home);
      return;
    }

    setState(() => _loading = true);
    final user = await ref.read(currentUserProvider.future);
    if (user == null || !mounted) return;

    final result = await ref
        .read(userVpasProvider.notifier)
        .build()
        .then((_) => ref.read(_authRepoProvider2).addVpa(
              userId: user.id,
              vpa: vpa,
              isDefault: true,
            ));

    if (!mounted) return;
    setState(() => _loading = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message), backgroundColor: AppColors.negative),
      ),
      (_) => context.go(Routes.home),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),
                Text('Add your UPI ID', style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text(
                  'Friends will use this to send you money with one tap.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _vpaController,
                  validator: _validateVpa,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'UPI ID',
                    hintText: 'yourname@ybl',
                    prefixIcon: Icon(Icons.account_balance_wallet_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                // Provider suggestion chips
                Wrap(
                  spacing: 8,
                  children: _providers
                      .map(
                        (p) => ActionChip(
                          label: Text(p),
                          onPressed: () {
                            final handle = _vpaController.text.split('@').first;
                            _vpaController.text = '$handle$p';
                          },
                        ),
                      )
                      .toList(),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Save & Continue'),
                ),
                TextButton(
                  onPressed: () => context.go(Routes.home),
                  child: const Text('Skip — I\'ll add it later'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Private provider used by this page
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../../app/providers/app_providers.dart';

final _authRepoProvider2 = Provider((ref) =>
    AuthRepositoryImpl(AuthRemoteDataSource(ref.watch(supabaseClientProvider))));
