import '../enums/user_role.dart';

/// Categories for local community notices and bulletins.
enum AnnouncementCategory { safety, maintenance, event, general }

extension AnnouncementCategoryX on AnnouncementCategory {
  String get label {
    switch (this) {
      case AnnouncementCategory.safety:
        return 'Safety';
      case AnnouncementCategory.maintenance:
        return 'Utilities';
      case AnnouncementCategory.event:
        return 'Event';
      case AnnouncementCategory.general:
        return 'General';
    }
  }
}

/// Community announcement or coordinator notice with media, scheduling,
/// pinning, author metadata, and read tracking (Phase 13).
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.authorName,
    required this.authorRole,
    required this.publishedLabel,
    required this.isPinned,
    this.imageUrl = '',
    this.imageCaption = '',
    this.scheduledForLabel,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final AnnouncementCategory category;
  final String authorName;
  final UserRole authorRole;
  final String publishedLabel;
  final bool isPinned;
  final String imageUrl;
  final String imageCaption;
  final String? scheduledForLabel;
  final bool isRead;

  bool get isScheduled =>
      scheduledForLabel != null && scheduledForLabel!.trim().isNotEmpty;

  bool get hasMedia =>
      imageUrl.trim().isNotEmpty || imageCaption.trim().isNotEmpty;

  Announcement copyWith({
    bool? isPinned,
    bool? isRead,
    String? scheduledForLabel,
  }) {
    return Announcement(
      id: id,
      title: title,
      body: body,
      category: category,
      authorName: authorName,
      authorRole: authorRole,
      publishedLabel: publishedLabel,
      isPinned: isPinned ?? this.isPinned,
      imageUrl: imageUrl,
      imageCaption: imageCaption,
      scheduledForLabel: scheduledForLabel ?? this.scheduledForLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}
