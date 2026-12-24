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

/// Community announcement or coordinator notice.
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
  });

  final String id;
  final String title;
  final String body;
  final AnnouncementCategory category;
  final String authorName;
  final UserRole authorRole;
  final String publishedLabel;
  final bool isPinned;

  Announcement copyWith({bool? isPinned}) {
    return Announcement(
      id: id,
      title: title,
      body: body,
      category: category,
      authorName: authorName,
      authorRole: authorRole,
      publishedLabel: publishedLabel,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}
