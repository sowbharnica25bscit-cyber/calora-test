/// Whether a message thread is private (1:1) or group-based (Phase 16).
enum MessageChannelType { privateDirect, group }

/// Moderation state for a community chat message.
enum MessageModerationStatus { visible, flagged, removed }

/// Represents a private or group messaging channel in Callora.
class MessageThread {
  const MessageThread({
    required this.id,
    required this.title,
    required this.type,
    required this.participantNames,
    this.safetyNotice =
        'Keep threads respectful, factual, and free of unverified rumors.',
  });

  final String id;
  final String title;
  final MessageChannelType type;
  final List<String> participantNames;
  final String safetyNotice;
}

/// Represents a message inside a private or group Callora thread.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderName,
    required this.text,
    required this.timestampLabel,
    this.imageUrl = '',
    this.imageCaption = '',
    this.isRead = false,
    this.isFromCurrentUser = false,
    this.moderationStatus = MessageModerationStatus.visible,
    this.moderationNote = '',
  });

  final String id;
  final String threadId;
  final String senderName;
  final String text;
  final String timestampLabel;
  final String imageUrl;
  final String imageCaption;
  final bool isRead;
  final bool isFromCurrentUser;
  final MessageModerationStatus moderationStatus;
  final String moderationNote;

  bool get hasImage =>
      imageUrl.trim().isNotEmpty || imageCaption.trim().isNotEmpty;

  ChatMessage copyWith({
    bool? isRead,
    MessageModerationStatus? moderationStatus,
    String? moderationNote,
  }) {
    return ChatMessage(
      id: id,
      threadId: threadId,
      senderName: senderName,
      text: text,
      timestampLabel: timestampLabel,
      imageUrl: imageUrl,
      imageCaption: imageCaption,
      isRead: isRead ?? this.isRead,
      isFromCurrentUser: isFromCurrentUser,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      moderationNote: moderationNote ?? this.moderationNote,
    );
  }
}
