// QYENOS — Core Services: Connectivity Service
// Wraps connectivity_plus to provide a reactive online/offline stream
// and a synchronous isOnline check throughout the app.
// Code-gen providers added after build_runner runs (Loop 006).

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Service ───────────────────────────────────────────────────

class ConnectivityService {
  ConnectivityService() {
    _init();
  }

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _onlineController =
      StreamController<bool>.broadcast();

  bool _isOnline = true;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  bool get isOnline => _isOnline;
  Stream<bool> get onlineStream => _onlineController.stream;

  Future<void> _init() async {
    final results = await _connectivity.checkConnectivity();
    _isOnline = _resultsToOnline(results);

    _sub = _connectivity.onConnectivityChanged.listen((results) {
      final online = _resultsToOnline(results);
      if (online != _isOnline) {
        _isOnline = online;
        _onlineController.add(_isOnline);
      }
    });
  }

  bool _resultsToOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  Future<void> dispose() async {
    await _sub?.cancel();
    await _onlineController.close();
  }
}

// ── Riverpod Providers ────────────────────────────────────────
// Manual providers (code-gen version added when build_runner runs in Loop 006)

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(service.dispose);
  return service;
});

/// Stream provider for reactive online/offline state.
/// Used by SyncStatusBanner and isOnlineProvider update.
final isOnlineStreamProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onlineStream;
});
