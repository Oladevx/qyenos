// QYENOS — Message Thread Domain Entity
// Loop 215: Thread container for participant conversations.

class MessageThread {
  const MessageThread({
    required this.threadId,
    required this.participants,
    required this.lastMessageAt,
    this.contextType,
    this.contextId,
    this.lastMessagePreview,
    this.unreadCount = 0,
  });

  factory MessageThread.fromMap(Map<String, dynamic> map, String threadId) {
    return MessageThread(
      threadId: threadId,
      participants: (map['participants'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      lastMessageAt: DateTime.tryParse(map['lastMessageAt'] as String? ?? '') ??
          DateTime.now(),
      contextType: map['contextType'] as String?,
      contextId: map['contextId'] as String?,
      lastMessagePreview: map['lastMessagePreview'] as String?,
      unreadCount: (map['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }

  final String threadId;
  final List<String> participants;
  final DateTime lastMessageAt;
  final String? contextType; // e.g. "demand"
  final String? contextId;
  final String? lastMessagePreview;
  final int unreadCount;

  Map<String, dynamic> toMap() {
    return {
      'participants': participants,
      'lastMessageAt': lastMessageAt.toIso8601String(),
      if (contextType != null) 'contextType': contextType,
      if (contextId != null) 'contextId': contextId,
      if (lastMessagePreview != null) 'lastMessagePreview': lastMessagePreview,
      'unreadCount': unreadCount,
    };
  }
}
