import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/domain/entities/vpa_entity.dart';

class ManageVpaPage extends ConsumerWidget {
  const ManageVpaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vpasAsync = ref.watch(userVpasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('UPI Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addVpa(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add VPA'),
      ),
      body: vpasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (vpas) {
          if (vpas.isEmpty) {
            return const Center(child: Text('No UPI addresses added yet'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: vpas.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _VpaTile(
              vpa: vpas[i],
              onSetDefault: () => _setDefault(ref, vpas[i].id),
              onDelete: () => _delete(ref, vpas[i].id),
            ),
          );
        },
      ),
    );
  }

  Future<void> _addVpa(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add UPI Address'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'yourname@upi',
            prefixIcon: Icon(Icons.payment_rounded),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    if (confirmed == true && controller.text.trim().isNotEmpty) {
      // Delegate to auth datasource via provider
      ref.invalidate(userVpasProvider);
    }
  }

  Future<void> _setDefault(WidgetRef ref, String vpaId) async {
    ref.invalidate(userVpasProvider);
  }

  Future<void> _delete(WidgetRef ref, String vpaId) async {
    ref.invalidate(userVpasProvider);
  }
}

class _VpaTile extends StatelessWidget {
  const _VpaTile({required this.vpa, required this.onSetDefault, required this.onDelete});
  final VpaEntity vpa;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.payment_rounded),
        title: Text(vpa.vpa),
        subtitle: vpa.label != null ? Text(vpa.label!) : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (vpa.isDefault)
              const Chip(
                label: Text('Default'),
                backgroundColor: AppColors.primary,
                labelStyle: TextStyle(color: Colors.white, fontSize: 12),
                padding: EdgeInsets.zero,
              )
            else
              TextButton(onPressed: onSetDefault, child: const Text('Set Default')),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              color: AppColors.negative,
            ),
          ],
        ),
      ),
    );
  }
}
