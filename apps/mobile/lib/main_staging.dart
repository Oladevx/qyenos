// QYENOS — Staging Entry Point
// Connects to qyenos-staging Firebase project.
// Run with: flutter run --flavor staging -t lib/main_staging.dart

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:qyenos/app.dart';
import 'package:qyenos/core/architecture/offline_queue.dart';
import 'package:qyenos/core/config/app_config.dart';
import 'package:qyenos/firebase_options_staging.dart';
import 'package:workmanager/workmanager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.initialize(AppFlavor.staging);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase staging init note: $e');
  }

  await Hive.initFlutter();
  if (!kIsWeb) {
    await Workmanager().initialize(workManagerCallbackDispatcher, isInDebugMode: false);
  }
  await OfflineQueue.instance.initialize();

  runApp(const ProviderScope(child: QyenosApp()));
}
