import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'core/constants/app_constants.dart';
import 'core/network/supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase
  await SupabaseClientProvider.initialize();

  // Firebase (push notifications + crashlytics)
  await Firebase.initializeApp();
  if (!kDebugMode) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // Hive (local offline store)
  await Hive.initFlutter();
  await Future.wait([
    Hive.openBox<dynamic>(AppConstants.hiveUserBox),
    Hive.openBox<dynamic>(AppConstants.hiveGroupsBox),
    Hive.openBox<dynamic>(AppConstants.hiveExpensesBox),
    Hive.openBox<dynamic>(AppConstants.hivePendingQueueBox),
    Hive.openBox<dynamic>(AppConstants.hiveSettingsBox),
  ]);

  runApp(
    const ProviderScope(
      child: SplitlyApp(),
    ),
  );
}
