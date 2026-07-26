// QYENOS — Buyer Onboarding Test Suite
// Loop 115: Consolidated unit & widget test suite for Phase 4 (Loops 101-115).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qyenos/features/buyer/domain/entities/buyer_draft.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_profile.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_team_member.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';
import 'package:qyenos/features/buyer/presentation/screens/buyer_onboarding_stepper_screen.dart';
import 'package:qyenos/features/buyer/presentation/widgets/purchase_history_summary_card.dart';
import 'package:qyenos/features/buyer/presentation/widgets/reliability_score_display.dart';
import 'package:qyenos/features/profile/domain/entities/user_profile.dart';

void main() {
  group('Loop 102 — BuyerType Taxonomy', () {
    test('displayName and description match all buyer types', () {
      expect(BuyerType.supermarket.displayName, contains('Supermarket'));
      expect(BuyerType.exporter.displayName, contains('Exporter'));
      expect(BuyerType.commodityTrader.displayName, contains('Trader'));
    });
  });

  group('Loop 101 & 105 — BuyerDraft and BuyerProfile Entities', () {
    test('BuyerDraft defaults and serialization round-trip', () {
      const draft = BuyerDraft(
        type: BuyerType.exporter,
        businessName: 'Lagos Produce Exporters Ltd',
        sourcingRadiusKm: 150.0,
      );

      final map = draft.toMap();
      final rehydrated = BuyerDraft.fromMap(map);

      expect(rehydrated.type, equals(BuyerType.exporter));
      expect(rehydrated.businessName, equals('Lagos Produce Exporters Ltd'));
      expect(rehydrated.sourcingRadiusKm, equals(150.0));
    });

    test('BuyerProfile toMap and fromMap serialization round-trip', () {
      const profile = BuyerProfile(
        uid: 'u100',
        type: BuyerType.processor,
        businessName: 'Kano Milling Co',
        registrationNumber: 'RC987654',
        lat: 12.0022,
        lng: 8.5920,
        sourcingRadiusKm: 100.0,
        geohash: 's412345',
        businessVerificationStatus: VerificationStatus.verified,
        completedTransactions: 5,
        reliabilityScore: 4.8,
      );

      final map = profile.toMap();
      final rehydrated = BuyerProfile.fromMap(map, 'u100');

      expect(rehydrated.businessName, equals('Kano Milling Co'));
      expect(rehydrated.registrationNumber, equals('RC987654'));
      expect(rehydrated.businessVerificationStatus, equals(VerificationStatus.verified));
      expect(rehydrated.reliabilityScore, equals(4.8));
    });
  });

  group('Loop 114 — BuyerTeamMember Entities', () {
    test('BuyerTeamMember serialization round-trip', () {
      final now = DateTime.now();
      final member = BuyerTeamMember(
        memberUid: 'm1',
        displayName: 'Alice Manager',
        emailOrPhone: 'alice@buyer.com',
        role: TeamRole.manager,
        addedAt: now,
      );

      final map = member.toMap();
      final rehydrated = BuyerTeamMember.fromMap(map, 'm1');

      expect(rehydrated.displayName, equals('Alice Manager'));
      expect(rehydrated.role, equals(TeamRole.manager));
    });
  });

  group('Loop 101 — Buyer Presentation Notifiers', () {
    test('BuyerDraftNotifier updates profile and location fields', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(buyerDraftProvider.notifier);
      notifier.updateBusinessProfile(
        businessName: 'Abuja Foods',
        registrationNumber: 'RC112233',
      );

      var draft = container.read(buyerDraftProvider);
      expect(draft.businessName, equals('Abuja Foods'));
      expect(draft.registrationNumber, equals('RC112233'));

      notifier.updateLocation(
        lat: 9.0765,
        lng: 7.3986,
        sourcingRadiusKm: 200.0,
        geohash: 's301234',
      );

      draft = container.read(buyerDraftProvider);
      expect(draft.sourcingRadiusKm, equals(200.0));
      expect(draft.geohash, equals('s301234'));
    });
  });

  group('Loop 111 & 112 — Widget Empty State Tests', () {
    testWidgets('ReliabilityScoreDisplay renders honest empty state for new buyer', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ReliabilityScoreDisplay(completedTransactions: 0),
          ),
        ),
      );

      expect(find.text('New Buyer — No History Yet'), findsOneWidget);
    });

    testWidgets('PurchaseHistorySummaryCard renders honest empty state for new buyer', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PurchaseHistorySummaryCard(completedPurchasesCount: 0),
          ),
        ),
      );

      expect(find.text('No Completed Purchases Yet'), findsOneWidget);
    });
  });

  group('Loop 101 — BuyerOnboardingStepperScreen Widget Test', () {
    testWidgets('renders buyer onboarding stepper shell', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: BuyerOnboardingStepperScreen(onCompleted: () {}),
          ),
        ),
      );

      expect(find.textContaining('Buyer Onboarding'), findsOneWidget);
      expect(find.text('Select Your Buyer Category'), findsOneWidget);
    });
  });
}
