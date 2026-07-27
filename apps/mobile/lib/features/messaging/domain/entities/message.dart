// QYENOS — Message Domain Entity
// Loop 215: Message record within a thread.

class Message {
  const Message({
    required this.messageId,
    required this.threadId,
    required this.senderUid,
    required this.text,
    required this.sentAt,
    this.readBy = const [],
  });

  factory Message.fromMap(Map<String, dynamic> map, String messageId) {
    return Message(
      messageId: messageId,
      threadId: map['threadId'] as String? ?? '',
      senderUid: map['senderUid'] as String? ?? '',
      text: map['text'] as String? ?? '',
      sentAt: DateTime.tryParse(map['sentAt'] as String? ?? '') ??
          DateTime.now(),
      readBy: (map['readBy'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  final String messageId;
  final String threadId;
  final String senderUid;
  final String text;
  final DateTime sentAt;
  final List<String> readBy;

  Map<String, dynamic> toMap() {
    return {
      'threadId': threadId,
      'senderUid': senderUid,
      'text': text,
      'sentAt': sentAt.toIso8601String(),
      'readBy': readBy,
    };
  }
}
