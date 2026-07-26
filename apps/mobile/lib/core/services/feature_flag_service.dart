// QYENOS — Core Services: Feature Flag Service & Registry
// Loop 017: Remote Config feature flags with offline-safe bundled defaults.

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

// ── Feature Flag Enum Registry ────────────────────────────────

enum FeatureFlag {
  // AI Agents
  cropRecommendation,
  diseaseDetection,
  aiFarmAdvisor,
  pricePrediction,
  buyerMatching,

  // Market & Finance
  marketplaceListings,
  contractFarming,
  agriculturalFinance,
  warehouseReceipts,

  // Intelligence & Satellite
  satelliteNDVI,
  commodityPrices,

  // Platform
  biometricAppLock,
  referralProgram,
}

// ── Service ───────────────────────────────────────────────────

class FeatureFlagService {
  FeatureFlagService({FirebaseRemoteConfig? remoteConfig})
      : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _remoteConfig;

  /// Bundled offline-safe defaults for every flag.
  static final Map<String, dynamic> _defaults = {
    'cropRecommendation': true,
    'diseaseDetection': false,
    'aiFarmAdvisor': false,
    'pricePrediction': false,
    'buyerMatching': true,
    'marketplaceListings': true,
    'contractFarming': false,
    'agriculturalFinance': false,
    'warehouseReceipts': false,
    'satelliteNDVI': false,
    'commodityPrices': true,
    'biometricAppLock': true,
    'referralProgram': true,
  };

  /// Initialize and fetch remote config defaults.
  Future<void> initialize() async {
    try {
      await _remoteConfig.setDefaults(_defaults);
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: kDebugMode
              ? const Duration(minutes: 1)
              : const Duration(hours: 12),
        ),
      );
      await _remoteConfig.fetchAndActivate();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ Remote Config fetch failed — using bundled defaults: $e');
      }
    }
  }

  /// Check if a typed [FeatureFlag] is enabled.
  bool isEnabled(FeatureFlag flag) {
    final key = flag.name;
    try {
      return _remoteConfig.getBool(key);
    } catch (_) {
      return (_defaults[key] as bool?) ?? false;
    }
  }
}
