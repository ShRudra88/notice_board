// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NoticeImpl _$$NoticeImplFromJson(Map<String, dynamic> json) => _$NoticeImpl(
      id: json['id'] as String,
      category: _parseCategory(json['category']),
      titleEn: json['title_en'] as String,
      titleBn: json['title_bn'] as String,
      bodyEn: json['body_en'] as String,
      bodyBn: json['body_bn'] as String,
      publishedAt: _parsePublishedAt(json['published_at']),
      isRead: json['is_read'] as bool? ?? false,
      isPinned: json['is_pinned'] as bool? ?? false,
      authorEn: json['author_en'] as String? ?? 'Campus Administration',
      authorBn: json['author_bn'] as String? ?? 'ক্যাম্পাস প্রশাসন',
      attachmentName: json['attachment_name'] as String?,
      attachmentUrl: json['attachment_url'] as String?,
    );

Map<String, dynamic> _$$NoticeImplToJson(_$NoticeImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': _categoryToJson(instance.category),
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': _publishedAtToJson(instance.publishedAt),
      'is_read': instance.isRead,
      'is_pinned': instance.isPinned,
      'author_en': instance.authorEn,
      'author_bn': instance.authorBn,
      'attachment_name': instance.attachmentName,
      'attachment_url': instance.attachmentUrl,
    };
