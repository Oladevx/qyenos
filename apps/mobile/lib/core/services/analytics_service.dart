// QYENOS — Core Services: Analytics Service
// Typed wrapper around Firebase Analytics.
// Enforces event taxonomy via AnalyticsEvent enum registry.

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

// ── Event Taxonomy Registry ───────────────────────────────────

enum AnalyticsEvent {
  // App Lifecycle & Flavor
  appOpened,

  // Auth & Identity
  otpRequested,
  otpVerified,
  roleSelected,
  signedOut,

  // Connectivity
  connectivityChanged,

  // Navigation
  screenView,

  // Farm Onboarding
  farmCreated,
  farmUpdated,

  // AI & Weather
  weatherViewed,
  cropRecommendationRequested,
  cropRecommendationGenerated,
  cropRecommendationShared,
  cropRecommendationDetailViewed,
  cropRecommendationFeedbackPlanted,
  cropRecommendationFeedbackOutcome,
  cropComparisonViewed,
  agentFallbackTriggered,

  // Market & Buyers
  demandViewed,
  demandReserved,

  // Errors & System
  cacheMigrationFailed,
  errorStateShown,
}

// ── Service ───────────────────────────────────────────────────

class AnalyticsService {
  AnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  /// Log a typed event from the [AnalyticsEvent] registry.
  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<String, Object>? parameters,
  }) async {
    try {
      final name = _eventNameToString(event);
      await _analytics.logEvent(name: name, parameters: parameters);
      if (kDebugMode) {
        debugPrint('📊 Analytics: $name params: $parameters');
      }
    } catch (e) {
      // Analytics failures must never crash the app
      if (kDebugMode) {
        debugPrint('⚠️ Analytics logging failed: $e');
      }
    }
  }

  /// Log screen view navigation event.
  Future<void> logScreenView(String screenName) async {
    await logEvent(
      AnalyticsEvent.screenView,
      parameters: {'screen_name': screenName},
    );
  }

  /// Set user context properties (role, locale, country).
  Future<void> setUserContext({
    required String role,
    required String locale,
    String country = 'NG',
  }) async {
    try {
      await _analytics.setUserProperty(name: 'user_role', value: role);
      await _analytics.setUserProperty(name: 'user_locale', value: locale);
      await _analytics.setUserProperty(name: 'user_country', value: country);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ Analytics setUserContext failed: $e');
      }
    }
  }

  String _eventNameToString(AnalyticsEvent event) => switch (event) {
        AnalyticsEvent.appOpened => 'app_opened',
        AnalyticsEvent.otpRequested => 'otp_requested',
        AnalyticsEvent.otpVerified => 'otp_verified',
        AnalyticsEvent.roleSelected => 'role_selected',
        AnalyticsEvent.signedOut => 'signed_out',
        AnalyticsEvent.connectivityChanged => 'connectivity_changed',
        AnalyticsEvent.screenView => 'screen_view',
        AnalyticsEvent.farmCreated => 'farm_created',
        AnalyticsEvent.farmUpdated => 'farm_updated',
        AnalyticsEvent.weatherViewed => 'weather_viewed',
        AnalyticsEvent.cropRecommendationRequested =>
          'crop_recommendation_requested',
        AnalyticsEvent.cropRecommendationGenerated =>
          'crop_recommendation_generated',
        AnalyticsEvent.cropRecommendationShared =>
          'crop_recommendation_shared',
        AnalyticsEvent.cropRecommendationDetailViewed =>
          'crop_recommendation_detail_viewed',
        AnalyticsEvent.cropRecommendationFeedbackPlanted =>
          'crop_recommendation_feedback_planted',
        AnalyticsEvent.cropRecommendationFeedbackOutcome =>
          'crop_recommendation_feedback_outcome',
        AnalyticsEvent.cropComparisonViewed =>
          'crop_comparison_viewed',
        AnalyticsEvent.agentFallbackTriggered => 'agent_fallback_triggered',
        AnalyticsEvent.demandViewed => 'demand_viewed',
        AnalyticsEvent.demandReserved => 'demand_reserved',
        AnalyticsEvent.cacheMigrationFailed => 'cache_migration_failed',
        AnalyticsEvent.errorStateShown => 'error_state_shown',
      };
}
