// QYENOS — Core Services: FCM Notification Service
// Loop 027: FCM Token management, pre-permission soft ask, and message handling listeners.

import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  NotificationService({FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;
  final StreamController<String> _tokenController = StreamController<String>.broadcast();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;
  Stream<String> get onTokenRefresh => _tokenController.stream;

  /// Soft ask value proposition prompt — called before trigger OS prompt.
  Future<NotificationSettings> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      await _retrieveToken();
    }

    return settings;
  }

  /// Retrieve FCM token and listen for token rotations.
  Future<void> _retrieveToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      if (_fcmToken != null && kDebugMode) {
        debugPrint('🔔 FCM Token acquired: $_fcmToken');
      }

      _messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        _tokenController.add(newToken);
        if (kDebugMode) {
          debugPrint('🔄 FCM Token refreshed: $newToken');
        }
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ FCM Token retrieval failed: $e');
      }
    }
  }
}
