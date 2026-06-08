import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';

// ---------------------------------------------------------------------------
// Supabase client provider
// ---------------------------------------------------------------------------
final supabaseClientProvider = Provider((_) => Supabase.instance.client);

// ---------------------------------------------------------------------------
// Auth state stream
// ---------------------------------------------------------------------------
final authStateProvider = StreamProvider<AuthState>(
  (ref) => Supabase.instance.client.auth.onAuthStateChange,
);

// ---------------------------------------------------------------------------
// Theme mode — persisted in Hive settings box
// ---------------------------------------------------------------------------
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  final box = Hive.box<dynamic>(AppConstants.hiveSettingsBox);
  final stored = box.get('theme_mode', defaultValue: 'system') as String;
  return switch (stored) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});
