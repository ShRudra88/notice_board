import 'package:freezed_annotation/freezed_annotation.dart';
import 'notice_category.dart';

part 'notice.freezed.dart';
part 'notice.g.dart';

DateTime _parsePublishedAt(dynamic raw) {
  if (raw is DateTime) return raw;
  if (raw is String && raw.isNotEmpty) {
    if (raw.contains('T')) {
      return DateTime.parse(raw);
    }
    // Supports "HH:mm:ss" time-only strings from the assessment brief starter JSON.
    // If that time is still ahead of the current clock today, treat it as yesterday.
    final now = DateTime.now();
    final parts = raw.split(':');
    if (parts.length >= 2) {
      var parsed = DateTime(
        now.year,
        now.month,
        now.day,
        int.tryParse(parts[0]) ?? 0,
        int.tryParse(parts[1]) ?? 0,
        parts.length > 2 ? (int.tryParse(parts[2].split('.')[0]) ?? 0) : 0,
      );
      if (parsed.isAfter(now)) {
        parsed = parsed.subtract(const Duration(days: 1));
      }
      return parsed;
    }
  }
  return DateTime.now();
}

String _publishedAtToJson(DateTime dateTime) => dateTime.toIso8601String();

NoticeCategory _parseCategory(dynamic raw) =>
    NoticeCategory.fromJsonValue(raw as String?);

String _categoryToJson(NoticeCategory category) => category.name;

@freezed
class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
    required NoticeCategory category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(
      name: 'published_at',
      fromJson: _parsePublishedAt,
      toJson: _publishedAtToJson,
    )
    required DateTime publishedAt,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'is_pinned') @Default(false) bool isPinned,
    @JsonKey(name: 'author_en')
    @Default('Campus Administration')
    String authorEn,
    @JsonKey(name: 'author_bn') @Default('ক্যাম্পাস প্রশাসন') String authorBn,
    @JsonKey(name: 'attachment_name') String? attachmentName,
    @JsonKey(name: 'attachment_url') String? attachmentUrl,
  }) = _Notice;

  factory Notice.fromJson(Map<String, dynamic> json) => _$NoticeFromJson(json);

  String localizedTitle(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  String localizedBody(String languageCode) =>
      languageCode == 'bn' ? bodyBn : bodyEn;

  String localizedAuthor(String languageCode) =>
      languageCode == 'bn' ? authorBn : authorEn;

  bool get hasAttachment =>
      attachmentName != null && attachmentName!.isNotEmpty;
}
