import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/groups_provider.dart';

class JoinGroupPage extends ConsumerStatefulWidget {
  const JoinGroupPage({super.key, required this.token});
  final String token;

  @override
  ConsumerState<JoinGroupPage> createState() => _JoinGroupPageState();
}

class _JoinGroupPageState extends ConsumerState<JoinGroupPage> {
  bool _loading = false;

  Future<void> _join() async {
    setState(() => _loading = true);
    final result = await ref.read(groupsRepoProvider).joinGroup(widget.token);
    if (!mounted) return;
    setState(() => _loading = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message), backgroundColor: AppColors.negative),
      ),
      (group) {
        ref.invalidate(myGroupsProvider);
        context.go('${Routes.home}/group/${group.id}');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join Group')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.group_add_rounded, size: 72, color: AppColors.primary),
            const SizedBox(height: 24),
            Text("You've been invited!", style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Tap below to join the group and start splitting expenses.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 40),
            FilledButton(
              onPressed: _loading ? null : _join,
              child: _loading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('Join Group'),
            ),
          ],
        ),
      ),
    );
  }
}
