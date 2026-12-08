import '../../../../core/localization/app_localizations.dart';
import 'notice_category.dart';

class Notice {
  final String id;
  final String titleEn;
  final String titleBn;
  final String contentEn;
  final String contentBn;
  final NoticeCategory category;
  final DateTime postedAt;
  final String authorEn;
  final String authorBn;
  final bool isRead;
  final bool isPinned;
  final String? attachmentName;
  final String? attachmentUrl;

  const Notice({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.contentEn,
    required this.contentBn,
    required this.category,
    required this.postedAt,
    required this.authorEn,
    required this.authorBn,
    this.isRead = false,
    this.isPinned = false,
    this.attachmentName,
    this.attachmentUrl,
  });

  String title(AppLanguage lang) => lang == AppLanguage.bn ? titleBn : titleEn;
  String content(AppLanguage lang) => lang == AppLanguage.bn ? contentBn : contentEn;
  String author(AppLanguage lang) => lang == AppLanguage.bn ? authorBn : authorEn;

  Notice copyWith({
    String? id,
    String? titleEn,
    String? titleBn,
    String? contentEn,
    String? contentBn,
    NoticeCategory? category,
    DateTime? postedAt,
    String? authorEn,
    String? authorBn,
    bool? isRead,
    bool? isPinned,
    String? attachmentName,
    String? attachmentUrl,
  }) {
    return Notice(
      id: id ?? this.id,
      titleEn: titleEn ?? this.titleEn,
      titleBn: titleBn ?? this.titleBn,
      contentEn: contentEn ?? this.contentEn,
      contentBn: contentBn ?? this.contentBn,
      category: category ?? this.category,
      postedAt: postedAt ?? this.postedAt,
      authorEn: authorEn ?? this.authorEn,
      authorBn: authorBn ?? this.authorBn,
      isRead: isRead ?? this.isRead,
      isPinned: isPinned ?? this.isPinned,
      attachmentName: attachmentName ?? this.attachmentName,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titleEn': titleEn,
      'titleBn': titleBn,
      'contentEn': contentEn,
      'contentBn': contentBn,
      'category': category.name,
      'postedAt': postedAt.toIso8601String(),
      'authorEn': authorEn,
      'authorBn': authorBn,
      'isRead': isRead,
      'isPinned': isPinned,
      'attachmentName': attachmentName,
      'attachmentUrl': attachmentUrl,
    };
  }

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id'] as String,
      titleEn: json['titleEn'] as String,
      titleBn: json['titleBn'] as String,
      contentEn: json['contentEn'] as String,
      contentBn: json['contentBn'] as String,
      category: NoticeCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => NoticeCategory.general,
      ),
      postedAt: DateTime.parse(json['postedAt'] as String),
      authorEn: json['authorEn'] as String,
      authorBn: json['authorBn'] as String,
      isRead: json['isRead'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      attachmentName: json['attachmentName'] as String?,
      attachmentUrl: json['attachmentUrl'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Notice &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          titleEn == other.titleEn &&
          titleBn == other.titleBn &&
          contentEn == other.contentEn &&
          contentBn == other.contentBn &&
          category == other.category &&
          postedAt == other.postedAt &&
          authorEn == other.authorEn &&
          authorBn == other.authorBn &&
          isRead == other.isRead &&
          isPinned == other.isPinned &&
          attachmentName == other.attachmentName &&
          attachmentUrl == other.attachmentUrl;

  @override
  int get hashCode =>
      id.hashCode ^
      titleEn.hashCode ^
      titleBn.hashCode ^
      contentEn.hashCode ^
      contentBn.hashCode ^
      category.hashCode ^
      postedAt.hashCode ^
      authorEn.hashCode ^
      authorBn.hashCode ^
      isRead.hashCode ^
      isPinned.hashCode ^
      attachmentName.hashCode ^
      attachmentUrl.hashCode;
}
