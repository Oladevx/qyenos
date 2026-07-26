// QYENOS — Core Architecture: Offline Queue
// Tracks writes that cannot use Firestore's built-in offline persistence
// (e.g., Cloud Function callable invocations) and retries them
// when connectivity is restored.
//
// Uses Hive for persistence across app restarts.
// Uses WorkManager for background retry on Android.

import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workmanager/workmanager.dart';


/// Represents a single queued operation.
class QueuedOperation {
  QueuedOperation({
    required this.id,
    required this.type,
    required this.payload,
    required this.enqueuedAt,
    this.retryCount = 0,
  });

  /// Unique ID for deduplication.
  final String id;

  /// Operation type (e.g. 'invokeAgent', 'submitContractSignature').
  final String type;

  /// JSON-serializable payload.
  final Map<String, dynamic> payload;

  final DateTime enqueuedAt;
  final int retryCount;

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'payload': payload,
        'enqueuedAt': enqueuedAt.toIso8601String(),
        'retryCount': retryCount,
      };

  factory QueuedOperation.fromMap(Map<String, dynamic> map) => QueuedOperation(
        id: map['id'] as String,
        type: map['type'] as String,
        payload: Map<String, dynamic>.from(map['payload'] as Map),
        enqueuedAt: DateTime.parse(map['enqueuedAt'] as String),
        retryCount: (map['retryCount'] as int?) ?? 0,
      );
}

/// Handler type: receives a [QueuedOperation] and returns true if handled.
typedef OperationHandler = Future<bool> Function(QueuedOperation operation);

/// Singleton offline queue — initialized once at app startup.
class OfflineQueue {
  OfflineQueue._();
  static final OfflineQueue instance = OfflineQueue._();

  static const String _boxName = 'offline_queue';
  static const int _maxRetries = 5;
  static const String _workManagerTaskName = 'qyenos.offlineQueueDrain';

  late Box<String> _box;
  final Map<String, OperationHandler> _handlers = {};
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _isInitialized = false;

  /// Initialize the queue. Call once in main() after Hive.initFlutter().
  Future<void> initialize() async {
    if (_isInitialized) return;
    _box = await Hive.openBox<String>(_boxName);
    _isInitialized = true;
    _listenForConnectivity();
    _registerWorkManager();
  }

  /// Register a handler for a given operation type.
  void registerHandler(String type, OperationHandler handler) {
    _handlers[type] = handler;
  }

  /// Add an operation to the queue.
  Future<void> enqueue(QueuedOperation operation) async {
    _assertInitialized();
    final json = jsonEncode(operation.toMap());
    await _box.put(operation.id, json);
  }

  /// Remove an operation from the queue (after successful processing).
  Future<void> dequeue(String id) async {
    _assertInitialized();
    await _box.delete(id);
  }

  /// Returns all pending operations.
  List<QueuedOperation> get pendingOperations {
    _assertInitialized();
    return _box.values
        .map((json) => QueuedOperation.fromMap(
              Map<String, dynamic>.from(jsonDecode(json) as Map),
            ),)
        .toList()
      ..sort((a, b) => a.enqueuedAt.compareTo(b.enqueuedAt));
  }

  int get pendingCount => _box.length;

  /// Drain the queue — attempt to process all pending operations.
  Future<void> drain() async {
    _assertInitialized();
    final ops = pendingOperations;
    for (final op in ops) {
      final handler = _handlers[op.type];
      if (handler == null) continue;

      try {
        final success = await handler(op);
        if (success) {
          await dequeue(op.id);
        } else {
          await _incrementRetry(op);
        }
      } catch (_) {
        await _incrementRetry(op);
      }
    }
  }

  Future<void> _incrementRetry(QueuedOperation op) async {
    if (op.retryCount >= _maxRetries) {
      // Dead letter — remove from queue after max retries
      await dequeue(op.id);
      return;
    }
    final updated = QueuedOperation(
      id: op.id,
      type: op.type,
      payload: op.payload,
      enqueuedAt: op.enqueuedAt,
      retryCount: op.retryCount + 1,
    );
    await _box.put(updated.id, jsonEncode(updated.toMap()));
  }

  void _listenForConnectivity() {
    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      final isOnline = results.any((r) => r != ConnectivityResult.none);
      if (isOnline && pendingCount > 0) {
        drain();
      }
    });
  }

  void _registerWorkManager() {
    if (kIsWeb) return;
    Workmanager().registerPeriodicTask(
      _workManagerTaskName,
      _workManagerTaskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
  }

  void _assertInitialized() {
    assert(_isInitialized, 'OfflineQueue must be initialized before use.');
  }

  Future<void> dispose() async {
    await _connectivitySub?.cancel();
    await _box.close();
  }
}

/// WorkManager callback dispatcher — call this in main() before runApp().
@pragma('vm:entry-point')
void workManagerCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == 'qyenos.offlineQueueDrain') {
      await Hive.initFlutter();
      await OfflineQueue.instance.initialize();
      await OfflineQueue.instance.drain();
    }
    return Future.value(true);
  });
}
