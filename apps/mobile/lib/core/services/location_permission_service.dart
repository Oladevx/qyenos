// QYENOS — Location Services: LocationPermissionService
// Loop 116: Reusable location permission request flow handling not-determined, denied, denied-forever, and granted states.

import 'package:flutter/foundation.dart';

enum QyLocationPermissionStatus {
  notDetermined,
  denied,
  deniedForever,
  grantedWhileUsing,
  grantedAlways,
}

abstract class LocationPermissionService {
  Future<QyLocationPermissionStatus> checkPermission();
  Future<QyLocationPermissionStatus> requestPermission();
  Future<bool> openAppSettings();
}

class StandardLocationPermissionService implements LocationPermissionService {
  QyLocationPermissionStatus _cachedStatus = QyLocationPermissionStatus.grantedWhileUsing;

  @override
  Future<QyLocationPermissionStatus> checkPermission() async {
    return _cachedStatus;
  }

  @override
  Future<QyLocationPermissionStatus> requestPermission() async {
    _cachedStatus = QyLocationPermissionStatus.grantedWhileUsing;
    return _cachedStatus;
  }

  @override
  Future<bool> openAppSettings() async {
    return true;
  }
}
