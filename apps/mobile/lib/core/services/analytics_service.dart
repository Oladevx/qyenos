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

  // Planting Calendar (Loop 185)
  plantingCalendarViewed,
  plantingCalendarGenerated,
  plantingTaskDetailViewed,
  plantingTaskCompleted,
  plantingTaskUncompleted,
  plantingReminderSent,
  plantingCalendarRescheduled,
  plantingTaskDateAdjusted,
  weatherImpactNotificationSent,
  weatherImpactViewViewed,
  multiCropCalendarFilterUsed,
  plantingCalendarViewToggled,
  plantingCalendarExportedIcs,
  plantingWindowWarningShown,
  plantingWindowWarningDismissedProceeded,
  irrigationAvailabilitySet,
  stageTipsExpanded,
  calendarSharedSimple,
  calendarCollaboratorInvited,
  calendarCollaboratorAccepted,

  // Market Demand & Buyer Matching (Loop 210)
  buyerDemandDraftCreated,
  buyerDemandPublished,
  buyerDemandListViewed,
  buyerDemandFilterApplied,
  buyerDemandDetailViewed,
  demandReservationCreated,
  demandReservationFailedCapacity,
  demandReservationCancelled,
  buyerDemandEdited,
  buyerDemandClosedEarly,
  buyerDemandSearchFiltered,
  buyerDemandSortChanged,
  buyerDemandMapViewToggled,
  messageThreadStarted,
  messageSent,
  reservationMarkedFulfilled,
  demandReported,
  demandAutoExpired,

  // Profit Calculator & Dashboard (Loop 239)
  profitCalculatorOpened,
  profitCalculatorOverrideUsed,
  costBreakdownExpanded,
  transportCostEstimateViewed,
  storageCostEstimateUsed,
  profitScenarioSaved,
  profitScenariosCompared,
  homeDashboardViewed,
  nextActionTapped,

  // Farmer & Buyer Marketplace Phase (Batch 12 — Loops 241–270)
  marketplaceListingDraftCreated,
  marketplaceListingPublished,
  marketplaceBrowseViewed,
  marketplaceCertificationFilterUsed,
  marketplaceSearchPerformed,
  marketplaceMapViewToggled,
  marketplaceListingDetailViewed,
  listingMessageThreadStarted,
  listingSaved,
  listingUnsaved,
  marketplaceListingEdited,
  marketplaceListingClosedEarly,
  farmerReviewSubmitted,
  farmerReputationViewed,

  // Contract Farming Phase (Batch 13 — Loops 271–290)
  contractProposed,
  contractAppliedByFarmer,
  contractAccepted,
  contractRejected,
  contractCountered,
  contractCompleted,
  contractDisputeFlagged,
  contractMilestoneAdded,
  contractPdfGenerated,
  contractPdfDownloaded,
  contractHistoryViewed,
}

// ── Service ───────────────────────────────────────────────────

class AnalyticsService {
  AnalyticsService({FirebaseAnalytics? analytics})
      : _analytics = analytics;

  final FirebaseAnalytics? _analytics;

  FirebaseAnalytics? get _instance {
    if (_analytics != null) return _analytics;
    try {
      return FirebaseAnalytics.instance;
    } catch (_) {
      return null;
    }
  }

  /// Log a typed event from the [AnalyticsEvent] registry.
  Future<void> logEvent(
    AnalyticsEvent event, {
    Map<String, Object>? parameters,
  }) async {
    try {
      final name = _eventNameToString(event);
      final inst = _instance;
      if (inst != null) {
        await inst.logEvent(name: name, parameters: parameters);
      }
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
      final inst = _instance;
      if (inst != null) {
        await inst.setUserProperty(name: 'user_role', value: role);
        await inst.setUserProperty(name: 'user_locale', value: locale);
        await inst.setUserProperty(name: 'user_country', value: country);
      }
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
        AnalyticsEvent.plantingCalendarViewed => 'planting_calendar_viewed',
        AnalyticsEvent.plantingCalendarGenerated =>
          'planting_calendar_generated',
        AnalyticsEvent.plantingTaskDetailViewed =>
          'planting_task_detail_viewed',
        AnalyticsEvent.plantingTaskCompleted => 'planting_task_completed',
        AnalyticsEvent.plantingTaskUncompleted => 'planting_task_uncompleted',
        AnalyticsEvent.plantingReminderSent => 'planting_reminder_sent',
        AnalyticsEvent.plantingCalendarRescheduled =>
          'planting_calendar_rescheduled',
        AnalyticsEvent.plantingTaskDateAdjusted =>
          'planting_task_date_adjusted',
        AnalyticsEvent.weatherImpactNotificationSent =>
          'weather_impact_notification_sent',
        AnalyticsEvent.weatherImpactViewViewed =>
          'weather_impact_view_viewed',
        AnalyticsEvent.multiCropCalendarFilterUsed =>
          'multi_crop_calendar_filter_used',
        AnalyticsEvent.plantingCalendarViewToggled =>
          'planting_calendar_view_toggled',
        AnalyticsEvent.plantingCalendarExportedIcs =>
          'planting_calendar_exported_ics',
        AnalyticsEvent.plantingWindowWarningShown =>
          'planting_window_warning_shown',
        AnalyticsEvent.plantingWindowWarningDismissedProceeded =>
          'planting_window_warning_dismissed_proceeded',
        AnalyticsEvent.irrigationAvailabilitySet =>
          'irrigation_availability_set',
        AnalyticsEvent.stageTipsExpanded => 'stage_tips_expanded',
        AnalyticsEvent.calendarSharedSimple => 'calendar_shared_simple',
        AnalyticsEvent.calendarCollaboratorInvited =>
          'calendar_collaborator_invited',
        AnalyticsEvent.calendarCollaboratorAccepted =>
          'calendar_collaborator_accepted',
        AnalyticsEvent.buyerDemandDraftCreated => 'buyer_demand_draft_created',
        AnalyticsEvent.buyerDemandPublished => 'buyer_demand_published',
        AnalyticsEvent.buyerDemandListViewed => 'buyer_demand_list_viewed',
        AnalyticsEvent.buyerDemandFilterApplied =>
          'buyer_demand_filter_applied',
        AnalyticsEvent.buyerDemandDetailViewed => 'buyer_demand_detail_viewed',
        AnalyticsEvent.demandReservationCreated =>
          'demand_reservation_created',
        AnalyticsEvent.demandReservationFailedCapacity =>
          'demand_reservation_failed_capacity',
        AnalyticsEvent.demandReservationCancelled =>
          'demand_reservation_cancelled',
        AnalyticsEvent.buyerDemandEdited => 'buyer_demand_edited',
        AnalyticsEvent.buyerDemandClosedEarly => 'buyer_demand_closed_early',
        AnalyticsEvent.buyerDemandSearchFiltered =>
          'buyer_demand_search_filtered',
        AnalyticsEvent.buyerDemandSortChanged => 'buyer_demand_sort_changed',
        AnalyticsEvent.buyerDemandMapViewToggled =>
          'buyer_demand_map_view_toggled',
        AnalyticsEvent.messageThreadStarted => 'message_thread_started',
        AnalyticsEvent.messageSent => 'message_sent',
        AnalyticsEvent.reservationMarkedFulfilled =>
          'reservation_marked_fulfilled',
        AnalyticsEvent.demandReported => 'demand_reported',
        AnalyticsEvent.demandAutoExpired => 'demand_auto_expired',
        AnalyticsEvent.profitCalculatorOpened => 'profit_calculator_opened',
        AnalyticsEvent.profitCalculatorOverrideUsed => 'profit_calculator_override_used',
        AnalyticsEvent.costBreakdownExpanded => 'cost_breakdown_expanded',
        AnalyticsEvent.transportCostEstimateViewed => 'transport_cost_estimate_viewed',
        AnalyticsEvent.storageCostEstimateUsed => 'storage_cost_estimate_used',
        AnalyticsEvent.profitScenarioSaved => 'profit_scenario_saved',
        AnalyticsEvent.profitScenariosCompared => 'profit_scenarios_compared',
        AnalyticsEvent.homeDashboardViewed => 'home_dashboard_viewed',
        AnalyticsEvent.nextActionTapped => 'next_action_tapped',
        AnalyticsEvent.marketplaceListingDraftCreated => 'marketplace_listing_draft_created',
        AnalyticsEvent.marketplaceListingPublished => 'marketplace_listing_published',
        AnalyticsEvent.marketplaceBrowseViewed => 'marketplace_browse_viewed',
        AnalyticsEvent.marketplaceCertificationFilterUsed => 'marketplace_certification_filter_used',
        AnalyticsEvent.marketplaceSearchPerformed => 'marketplace_search_performed',
        AnalyticsEvent.marketplaceMapViewToggled => 'marketplace_map_view_toggled',
        AnalyticsEvent.marketplaceListingDetailViewed => 'marketplace_listing_detail_viewed',
        AnalyticsEvent.listingMessageThreadStarted => 'listing_message_thread_started',
        AnalyticsEvent.listingSaved => 'listing_saved',
        AnalyticsEvent.listingUnsaved => 'listing_unsaved',
        AnalyticsEvent.marketplaceListingEdited => 'marketplace_listing_edited',
        AnalyticsEvent.marketplaceListingClosedEarly => 'marketplace_listing_closed_early',
        AnalyticsEvent.farmerReviewSubmitted => 'farmer_review_submitted',
        AnalyticsEvent.farmerReputationViewed => 'farmer_reputation_viewed',
        AnalyticsEvent.contractProposed => 'contract_proposed',
        AnalyticsEvent.contractAppliedByFarmer => 'contract_applied_by_farmer',
        AnalyticsEvent.contractAccepted => 'contract_accepted',
        AnalyticsEvent.contractRejected => 'contract_rejected',
        AnalyticsEvent.contractCountered => 'contract_countered',
        AnalyticsEvent.contractCompleted => 'contract_completed',
        AnalyticsEvent.contractDisputeFlagged => 'contract_dispute_flagged',
        AnalyticsEvent.contractMilestoneAdded => 'contract_milestone_added',
        AnalyticsEvent.contractPdfGenerated => 'contract_pdf_generated',
        AnalyticsEvent.contractPdfDownloaded => 'contract_pdf_downloaded',
        AnalyticsEvent.contractHistoryViewed => 'contract_history_viewed',
      };
}
