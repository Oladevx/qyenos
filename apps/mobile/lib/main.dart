// QYENOS — Default Entry Point (Dev Flavor)
// Automatically initializes dev flavor when running `flutter run`.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:qyenos/app.dart';
import 'package:qyenos/core/architecture/offline_queue.dart';
import 'package:qyenos/core/config/app_config.dart';
import 'package:qyenos/firebase_options_dev.dart';
import 'package:workmanager/workmanager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.initialize(AppFlavor.dev);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase dev init note: $e');
  }

  await Hive.initFlutter();

  if (!kIsWeb) {
    await Workmanager().initialize(workManagerCallbackDispatcher, isInDebugMode: true);
  }

  await OfflineQueue.instance.initialize();

  runApp(const ProviderScope(child: QyenosApp()));
}
