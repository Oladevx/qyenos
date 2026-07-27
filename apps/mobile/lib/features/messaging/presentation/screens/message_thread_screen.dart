// QYENOS — MessageThreadScreen Widget
// Loop 216: In-app chat thread screen with context header and send action.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class MessageThreadScreen extends ConsumerStatefulWidget {
  const MessageThreadScreen({
    super.key,
    required this.threadId,
    this.demandId,
    this.buyerUid,
  });

  final String threadId;
  final String? demandId;
  final String? buyerUid;

  @override
  ConsumerState<MessageThreadScreen> createState() => _MessageThreadScreenState();
}

class _MessageThreadScreenState extends ConsumerState<MessageThreadScreen> {
  final _controller = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'sender': 'buyer',
      'text': 'Hello! Thanks for reaching out regarding the maize demand. What is your expected harvest date?',
      'time': '10:15 AM',
    },
    {
      'sender': 'farmer',
      'text': 'Hi! My maize crop will be ready for harvest in approximately 3 weeks (around August 18).',
      'time': '10:18 AM',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final currentUid = authState.value?.uid ?? 'dev-farmer-1';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Buyer Conversation', style: TextStyle(fontSize: 16)),
            if (widget.demandId != null)
              Text(
                'Re: Demand #${widget.demandId}',
                style: const TextStyle(fontSize: 11, color: QyColors.primary200),
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Context Header Banner
          if (widget.demandId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: QyColors.primary50,
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: QyColors.primary900),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Discussion scoped to open buyer demand. Prices and quantities can be discussed here before formal reservation.',
                      style: TextStyle(fontSize: 11, color: QyColors.primary900),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['sender'] == 'farmer';

                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isMe ? QyColors.primary900 : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['text']!,
                          style: TextStyle(
                            fontSize: 13,
                            color: isMe ? Colors.white : QyColors.neutral900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          msg['time']!,
                          style: TextStyle(
                            fontSize: 10,
                            color: isMe ? QyColors.primary200 : QyColors.neutral600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message to buyer...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: QyColors.primary900),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        'sender': 'farmer',
        'text': text,
        'time': 'Just now',
      });
      _controller.clear();
    });
  }
}
