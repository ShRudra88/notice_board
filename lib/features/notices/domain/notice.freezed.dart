// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Notice _$NoticeFromJson(Map<String, dynamic> json) {
  return _Notice.fromJson(json);
}

/// @nodoc
mixin _$Notice {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
  NoticeCategory get category => throw _privateConstructorUsedError;
  @JsonKey(name: 'title_en')
  String get titleEn => throw _privateConstructorUsedError;
  @JsonKey(name: 'title_bn')
  String get titleBn => throw _privateConstructorUsedError;
  @JsonKey(name: 'body_en')
  String get bodyEn => throw _privateConstructorUsedError;
  @JsonKey(name: 'body_bn')
  String get bodyBn => throw _privateConstructorUsedError;
  @JsonKey(
      name: 'published_at',
      fromJson: _parsePublishedAt,
      toJson: _publishedAtToJson)
  DateTime get publishedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_read')
  bool get isRead => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_pinned')
  bool get isPinned => throw _privateConstructorUsedError;
  @JsonKey(name: 'author_en')
  String get authorEn => throw _privateConstructorUsedError;
  @JsonKey(name: 'author_bn')
  String get authorBn => throw _privateConstructorUsedError;
  @JsonKey(name: 'attachment_name')
  String? get attachmentName => throw _privateConstructorUsedError;
  @JsonKey(name: 'attachment_url')
  String? get attachmentUrl => throw _privateConstructorUsedError;

  /// Serializes this Notice to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Notice
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NoticeCopyWith<Notice> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NoticeCopyWith<$Res> {
  factory $NoticeCopyWith(Notice value, $Res Function(Notice) then) =
      _$NoticeCopyWithImpl<$Res, Notice>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
      NoticeCategory category,
      @JsonKey(name: 'title_en') String titleEn,
      @JsonKey(name: 'title_bn') String titleBn,
      @JsonKey(name: 'body_en') String bodyEn,
      @JsonKey(name: 'body_bn') String bodyBn,
      @JsonKey(
          name: 'published_at',
          fromJson: _parsePublishedAt,
          toJson: _publishedAtToJson)
      DateTime publishedAt,
      @JsonKey(name: 'is_read') bool isRead,
      @JsonKey(name: 'is_pinned') bool isPinned,
      @JsonKey(name: 'author_en') String authorEn,
      @JsonKey(name: 'author_bn') String authorBn,
      @JsonKey(name: 'attachment_name') String? attachmentName,
      @JsonKey(name: 'attachment_url') String? attachmentUrl});
}

/// @nodoc
class _$NoticeCopyWithImpl<$Res, $Val extends Notice>
    implements $NoticeCopyWith<$Res> {
  _$NoticeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Notice
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? titleEn = null,
    Object? titleBn = null,
    Object? bodyEn = null,
    Object? bodyBn = null,
    Object? publishedAt = null,
    Object? isRead = null,
    Object? isPinned = null,
    Object? authorEn = null,
    Object? authorBn = null,
    Object? attachmentName = freezed,
    Object? attachmentUrl = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as NoticeCategory,
      titleEn: null == titleEn
          ? _value.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _value.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      bodyEn: null == bodyEn
          ? _value.bodyEn
          : bodyEn // ignore: cast_nullable_to_non_nullable
              as String,
      bodyBn: null == bodyBn
          ? _value.bodyBn
          : bodyBn // ignore: cast_nullable_to_non_nullable
              as String,
      publishedAt: null == publishedAt
          ? _value.publishedAt
          : publishedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isRead: null == isRead
          ? _value.isRead
          : isRead // ignore: cast_nullable_to_non_nullable
              as bool,
      isPinned: null == isPinned
          ? _value.isPinned
          : isPinned // ignore: cast_nullable_to_non_nullable
              as bool,
      authorEn: null == authorEn
          ? _value.authorEn
          : authorEn // ignore: cast_nullable_to_non_nullable
              as String,
      authorBn: null == authorBn
          ? _value.authorBn
          : authorBn // ignore: cast_nullable_to_non_nullable
              as String,
      attachmentName: freezed == attachmentName
          ? _value.attachmentName
          : attachmentName // ignore: cast_nullable_to_non_nullable
              as String?,
      attachmentUrl: freezed == attachmentUrl
          ? _value.attachmentUrl
          : attachmentUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NoticeImplCopyWith<$Res> implements $NoticeCopyWith<$Res> {
  factory _$$NoticeImplCopyWith(
          _$NoticeImpl value, $Res Function(_$NoticeImpl) then) =
      __$$NoticeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
      NoticeCategory category,
      @JsonKey(name: 'title_en') String titleEn,
      @JsonKey(name: 'title_bn') String titleBn,
      @JsonKey(name: 'body_en') String bodyEn,
      @JsonKey(name: 'body_bn') String bodyBn,
      @JsonKey(
          name: 'published_at',
          fromJson: _parsePublishedAt,
          toJson: _publishedAtToJson)
      DateTime publishedAt,
      @JsonKey(name: 'is_read') bool isRead,
      @JsonKey(name: 'is_pinned') bool isPinned,
      @JsonKey(name: 'author_en') String authorEn,
      @JsonKey(name: 'author_bn') String authorBn,
      @JsonKey(name: 'attachment_name') String? attachmentName,
      @JsonKey(name: 'attachment_url') String? attachmentUrl});
}

/// @nodoc
class __$$NoticeImplCopyWithImpl<$Res>
    extends _$NoticeCopyWithImpl<$Res, _$NoticeImpl>
    implements _$$NoticeImplCopyWith<$Res> {
  __$$NoticeImplCopyWithImpl(
      _$NoticeImpl _value, $Res Function(_$NoticeImpl) _then)
      : super(_value, _then);

  /// Create a copy of Notice
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? titleEn = null,
    Object? titleBn = null,
    Object? bodyEn = null,
    Object? bodyBn = null,
    Object? publishedAt = null,
    Object? isRead = null,
    Object? isPinned = null,
    Object? authorEn = null,
    Object? authorBn = null,
    Object? attachmentName = freezed,
    Object? attachmentUrl = freezed,
  }) {
    return _then(_$NoticeImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as NoticeCategory,
      titleEn: null == titleEn
          ? _value.titleEn
          : titleEn // ignore: cast_nullable_to_non_nullable
              as String,
      titleBn: null == titleBn
          ? _value.titleBn
          : titleBn // ignore: cast_nullable_to_non_nullable
              as String,
      bodyEn: null == bodyEn
          ? _value.bodyEn
          : bodyEn // ignore: cast_nullable_to_non_nullable
              as String,
      bodyBn: null == bodyBn
          ? _value.bodyBn
          : bodyBn // ignore: cast_nullable_to_non_nullable
              as String,
      publishedAt: null == publishedAt
          ? _value.publishedAt
          : publishedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isRead: null == isRead
          ? _value.isRead
          : isRead // ignore: cast_nullable_to_non_nullable
              as bool,
      isPinned: null == isPinned
          ? _value.isPinned
          : isPinned // ignore: cast_nullable_to_non_nullable
              as bool,
      authorEn: null == authorEn
          ? _value.authorEn
          : authorEn // ignore: cast_nullable_to_non_nullable
              as String,
      authorBn: null == authorBn
          ? _value.authorBn
          : authorBn // ignore: cast_nullable_to_non_nullable
              as String,
      attachmentName: freezed == attachmentName
          ? _value.attachmentName
          : attachmentName // ignore: cast_nullable_to_non_nullable
              as String?,
      attachmentUrl: freezed == attachmentUrl
          ? _value.attachmentUrl
          : attachmentUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NoticeImpl extends _Notice {
  const _$NoticeImpl(
      {required this.id,
      @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
      required this.category,
      @JsonKey(name: 'title_en') required this.titleEn,
      @JsonKey(name: 'title_bn') required this.titleBn,
      @JsonKey(name: 'body_en') required this.bodyEn,
      @JsonKey(name: 'body_bn') required this.bodyBn,
      @JsonKey(
          name: 'published_at',
          fromJson: _parsePublishedAt,
          toJson: _publishedAtToJson)
      required this.publishedAt,
      @JsonKey(name: 'is_read') this.isRead = false,
      @JsonKey(name: 'is_pinned') this.isPinned = false,
      @JsonKey(name: 'author_en') this.authorEn = 'Campus Administration',
      @JsonKey(name: 'author_bn') this.authorBn = 'ক্যাম্পাস প্রশাসন',
      @JsonKey(name: 'attachment_name') this.attachmentName,
      @JsonKey(name: 'attachment_url') this.attachmentUrl})
      : super._();

  factory _$NoticeImpl.fromJson(Map<String, dynamic> json) =>
      _$$NoticeImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
  final NoticeCategory category;
  @override
  @JsonKey(name: 'title_en')
  final String titleEn;
  @override
  @JsonKey(name: 'title_bn')
  final String titleBn;
  @override
  @JsonKey(name: 'body_en')
  final String bodyEn;
  @override
  @JsonKey(name: 'body_bn')
  final String bodyBn;
  @override
  @JsonKey(
      name: 'published_at',
      fromJson: _parsePublishedAt,
      toJson: _publishedAtToJson)
  final DateTime publishedAt;
  @override
  @JsonKey(name: 'is_read')
  final bool isRead;
  @override
  @JsonKey(name: 'is_pinned')
  final bool isPinned;
  @override
  @JsonKey(name: 'author_en')
  final String authorEn;
  @override
  @JsonKey(name: 'author_bn')
  final String authorBn;
  @override
  @JsonKey(name: 'attachment_name')
  final String? attachmentName;
  @override
  @JsonKey(name: 'attachment_url')
  final String? attachmentUrl;

  @override
  String toString() {
    return 'Notice(id: $id, category: $category, titleEn: $titleEn, titleBn: $titleBn, bodyEn: $bodyEn, bodyBn: $bodyBn, publishedAt: $publishedAt, isRead: $isRead, isPinned: $isPinned, authorEn: $authorEn, authorBn: $authorBn, attachmentName: $attachmentName, attachmentUrl: $attachmentUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NoticeImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.titleEn, titleEn) || other.titleEn == titleEn) &&
            (identical(other.titleBn, titleBn) || other.titleBn == titleBn) &&
            (identical(other.bodyEn, bodyEn) || other.bodyEn == bodyEn) &&
            (identical(other.bodyBn, bodyBn) || other.bodyBn == bodyBn) &&
            (identical(other.publishedAt, publishedAt) ||
                other.publishedAt == publishedAt) &&
            (identical(other.isRead, isRead) || other.isRead == isRead) &&
            (identical(other.isPinned, isPinned) ||
                other.isPinned == isPinned) &&
            (identical(other.authorEn, authorEn) ||
                other.authorEn == authorEn) &&
            (identical(other.authorBn, authorBn) ||
                other.authorBn == authorBn) &&
            (identical(other.attachmentName, attachmentName) ||
                other.attachmentName == attachmentName) &&
            (identical(other.attachmentUrl, attachmentUrl) ||
                other.attachmentUrl == attachmentUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      category,
      titleEn,
      titleBn,
      bodyEn,
      bodyBn,
      publishedAt,
      isRead,
      isPinned,
      authorEn,
      authorBn,
      attachmentName,
      attachmentUrl);

  /// Create a copy of Notice
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NoticeImplCopyWith<_$NoticeImpl> get copyWith =>
      __$$NoticeImplCopyWithImpl<_$NoticeImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NoticeImplToJson(
      this,
    );
  }
}

abstract class _Notice extends Notice {
  const factory _Notice(
          {required final String id,
          @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
          required final NoticeCategory category,
          @JsonKey(name: 'title_en') required final String titleEn,
          @JsonKey(name: 'title_bn') required final String titleBn,
          @JsonKey(name: 'body_en') required final String bodyEn,
          @JsonKey(name: 'body_bn') required final String bodyBn,
          @JsonKey(
              name: 'published_at',
              fromJson: _parsePublishedAt,
              toJson: _publishedAtToJson)
          required final DateTime publishedAt,
          @JsonKey(name: 'is_read') final bool isRead,
          @JsonKey(name: 'is_pinned') final bool isPinned,
          @JsonKey(name: 'author_en') final String authorEn,
          @JsonKey(name: 'author_bn') final String authorBn,
          @JsonKey(name: 'attachment_name') final String? attachmentName,
          @JsonKey(name: 'attachment_url') final String? attachmentUrl}) =
      _$NoticeImpl;
  const _Notice._() : super._();

  factory _Notice.fromJson(Map<String, dynamic> json) = _$NoticeImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(fromJson: _parseCategory, toJson: _categoryToJson)
  NoticeCategory get category;
  @override
  @JsonKey(name: 'title_en')
  String get titleEn;
  @override
  @JsonKey(name: 'title_bn')
  String get titleBn;
  @override
  @JsonKey(name: 'body_en')
  String get bodyEn;
  @override
  @JsonKey(name: 'body_bn')
  String get bodyBn;
  @override
  @JsonKey(
      name: 'published_at',
      fromJson: _parsePublishedAt,
      toJson: _publishedAtToJson)
  DateTime get publishedAt;
  @override
  @JsonKey(name: 'is_read')
  bool get isRead;
  @override
  @JsonKey(name: 'is_pinned')
  bool get isPinned;
  @override
  @JsonKey(name: 'author_en')
  String get authorEn;
  @override
  @JsonKey(name: 'author_bn')
  String get authorBn;
  @override
  @JsonKey(name: 'attachment_name')
  String? get attachmentName;
  @override
  @JsonKey(name: 'attachment_url')
  String? get attachmentUrl;

  /// Create a copy of Notice
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NoticeImplCopyWith<_$NoticeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
