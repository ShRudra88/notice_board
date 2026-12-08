import '../../../../core/localization/app_localizations.dart';
import 'notice_category.dart';

class Notice {
  final String id;
  final NoticeCategory category;
  final String titleEn;
  final String titleBn;
  final String bodyEn;
  final String bodyBn;
  final DateTime publishedAt;
  final bool isRead;
  final bool isPinned;
  final String authorEn;
  final String authorBn;
  final String? attachmentName;
  final String? attachmentUrl;

  const Notice({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.bodyEn,
    required this.bodyBn,
    required this.publishedAt,
    required this.isRead,
    this.isPinned = false,
    this.authorEn = 'Campus Administration',
    this.authorBn = 'ক্যাম্পাস প্রশাসন',
    this.attachmentName,
    this.attachmentUrl,
  });

  String title(AppLanguage lang) => lang == AppLanguage.bn ? titleBn : titleEn;
  String body(AppLanguage lang) => lang == AppLanguage.bn ? bodyBn : bodyEn;
  String author(AppLanguage lang) => lang == AppLanguage.bn ? authorBn : authorEn;

  Notice copyWith({
    String? id,
    NoticeCategory? category,
    String? titleEn,
    String? titleBn,
    String? bodyEn,
    String? bodyBn,
    DateTime? publishedAt,
    bool? isRead,
    bool? isPinned,
    String? authorEn,
    String? authorBn,
    String? attachmentName,
    String? attachmentUrl,
  }) {
    return Notice(
      id: id ?? this.id,
      category: category ?? this.category,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      bodyEn: bodyEn ?? this.bodyEn,
      bodyBn: bodyBn ?? this.bodyBn,
      publishedAt: publishedAt ?? this.publishedAt,
      isRead: isRead ?? this.isRead,
      isPinned: isPinned ?? this.isPinned,
      authorEn: authorEn ?? this.authorEn,
      authorBn: authorBn ?? this.authorBn,
      attachmentName: attachmentName ?? this.attachmentName,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.name,
      'title_en': titleEn,
      'title_bn': titleBn,
      'body_en': bodyEn,
      'body_bn': bodyBn,
      'published_at': publishedAt.toIso8601String(),
      'is_read': isRead,
      'is_pinned': isPinned,
      'author_en': authorEn,
      'author_bn': authorBn,
      'attachment_name': attachmentName,
      'attachment_url': attachmentUrl,
    };
  }

  factory Notice.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    if (json['published_at'] != null) {
      final pubAtStr = json['published_at'] as String;
      if (pubAtStr.contains('T')) {
        parsedDate = DateTime.parse(pubAtStr);
      } else {
        // e.g. "09:45:00" string from assessment brief mock
        final now = DateTime.now();
        final parts = pubAtStr.split(':');
        if (parts.length >= 2) {
          parsedDate = DateTime(
            now.year,
            now.month,
            now.day,
            int.parse(parts[0]),
            int.parse(parts[1]),
            parts.length > 2 ? int.parse(parts[2].split('.')[0]) : 0,
          );
        } else {
          parsedDate = DateTime.now();
        }
      }
    } else {
      parsedDate = DateTime.now();
    }

    final catStr = json['category'] as String? ?? 'general';
    final category = NoticeCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == catStr.toLowerCase(),
      orElse: () => NoticeCategory.general,
    );

    return Notice(
      id: json['id'] as String,
      category: category,
      titleEn: json['title_en'] as String? ?? json['titleEn'] as String? ?? '',
      titleBn: json['title_bn'] as String? ?? json['titleBn'] as String? ?? '',
      bodyEn: json['body_en'] as String? ?? json['bodyEn'] as String? ?? json['contentEn'] as String? ?? '',
      bodyBn: json['body_bn'] as String? ?? json['bodyBn'] as String? ?? json['contentBn'] as String? ?? '',
      publishedAt: parsedDate,
      isRead: json['is_read'] as bool? ?? json['isRead'] as bool? ?? false,
      isPinned: json['is_pinned'] as bool? ?? json['isPinned'] as bool? ?? false,
      authorEn: json['author_en'] as String? ?? json['authorEn'] as String? ?? 'Campus Administration',
      authorBn: json['author_bn'] as String? ?? json['authorBn'] as String? ?? 'ক্যাম্পাস প্রশাসন',
      attachmentName: json['attachment_name'] as String? ?? json['attachmentName'] as String?,
      attachmentUrl: json['attachment_url'] as String? ?? json['attachmentUrl'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Notice &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          category == other.category &&
          titleEn == other.titleEn &&
          titleBn == other.titleBn &&
          bodyEn == other.bodyEn &&
          bodyBn == other.bodyBn &&
          publishedAt == other.publishedAt &&
          isRead == other.isRead &&
          isPinned == other.isPinned &&
          authorEn == other.authorEn &&
          authorBn == other.authorBn &&
          attachmentName == other.attachmentName &&
          attachmentUrl == other.attachmentUrl;

  @override
  int get hashCode =>
      id.hashCode ^
      category.hashCode ^
      titleEn.hashCode ^
      titleBn.hashCode ^
      bodyEn.hashCode ^
      bodyBn.hashCode ^
      publishedAt.hashCode ^
      isRead.hashCode ^
      isPinned.hashCode ^
      authorEn.hashCode ^
      authorBn.hashCode ^
      attachmentName.hashCode ^
      attachmentUrl.hashCode;
}
