import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/providers/app_providers.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/vpa_entity.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/request_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';

// ---------------------------------------------------------------------------
// Dependency providers
// ---------------------------------------------------------------------------
final _authDataSourceProvider = Provider((ref) =>
    AuthRemoteDataSource(ref.watch(supabaseClientProvider)));

final _authRepoProvider = Provider((ref) =>
    AuthRepositoryImpl(ref.watch(_authDataSourceProvider)));

final requestOtpProvider = Provider((ref) =>
    RequestOtpUseCase(ref.watch(_authRepoProvider)));

final verifyOtpProvider = Provider((ref) =>
    VerifyOtpUseCase(ref.watch(_authRepoProvider)));

final logoutProvider = Provider((ref) =>
    LogoutUseCase(ref.watch(_authRepoProvider)));

// ---------------------------------------------------------------------------
// Current user — re-emits on auth state change
// ---------------------------------------------------------------------------
final currentUserProvider = FutureProvider<UserEntity?>((ref) async {
  // Re-run when auth state changes
  ref.watch(authStateProvider);
  final repo = ref.watch(_authRepoProvider);
  final result = await repo.getCurrentUser();
  return result.fold((_) => null, (u) => u);
});

// ---------------------------------------------------------------------------
// VPA list for the current user
// ---------------------------------------------------------------------------
final userVpasProvider = FutureProvider<List<VpaEntity>>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) return [];
  final repo = ref.watch(_authRepoProvider);
  final result = await repo.getVpas(user.id);
  return result.fold((_) => [], (v) => v);
});

// ---------------------------------------------------------------------------
// Auth state helpers
// ---------------------------------------------------------------------------
final isAuthenticatedProvider = Provider<bool>((ref) {
  return Supabase.instance.client.auth.currentUser != null;
});
