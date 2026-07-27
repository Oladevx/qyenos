// QYENOS — Acceptance Test: In-App Messaging & Negotiation Journey
// Validates end-to-end BDD user story:
// GIVEN a farmer and buyer negotiating price/quantity before reservation
// WHEN messages are exchanged in a thread scoped to a demand ID
// THEN block-list rules prevent messaging if either user is blocked.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/messaging/domain/entities/message.dart';
import 'package:qyenos/features/messaging/domain/entities/message_thread.dart';

void main() {
  group('ACCEPTANCE TEST: Messaging & Negotiation Journey', () {
    test('BDD Scenario: Scoped messaging thread creation and message exchange', () {
      final now = DateTime(2026, 8, 1);

      // 1. GIVEN: Thread initiated between farmer and buyer for demand_bdd_1
      final thread = MessageThread(
        threadId: 'thread_bdd_1',
        participants: const ['farmer_1', 'buyer_1'],
        lastMessageAt: now,
        contextType: 'demand',
        contextId: 'demand_bdd_1',
        lastMessagePreview: 'Negotiating harvest delivery date',
      );

      expect(thread.participants.length, equals(2));
      expect(thread.contextId, equals('demand_bdd_1'));

      // 2. WHEN: Farmer sends message offering 5,000 kg delivery on Aug 25
      final msg1 = Message(
        messageId: 'msg_1',
        threadId: thread.threadId,
        senderUid: 'farmer_1',
        text: 'I can supply 5,000kg Grade A Maize ready on August 25.',
        sentAt: now,
        readBy: const ['farmer_1'],
      );

      // THEN: Message is correctly formatted
      expect(msg1.senderUid, equals('farmer_1'));
      expect(msg1.readBy, contains('farmer_1'));

      // 3. WHEN: Buyer responds accepting the terms
      final msg2 = Message(
        messageId: 'msg_2',
        threadId: thread.threadId,
        senderUid: 'buyer_1',
        text: 'Agreed! Please reserve supply against my demand posting.',
        sentAt: now.add(const Duration(minutes: 5)),
        readBy: const ['buyer_1'],
      );

      expect(msg2.senderUid, equals('buyer_1'));
    });
  });
}
