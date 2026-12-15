import 'package:freezed_annotation/freezed_annotation.dart';
import 'notice_category.dart';

part 'notice_filter.freezed.dart';

enum NoticeFilterType { all, unread }

@freezed
class NoticeFilterState with _$NoticeFilterState {
  const NoticeFilterState._();

  const factory NoticeFilterState({
    @Default(NoticeFilterType.all) NoticeFilterType filterType,
    @Default(NoticeCategory.all) NoticeCategory selectedCategory,
    @Default('') String searchQuery,
  }) = _NoticeFilterState;

  bool get isUnreadOnly => filterType == NoticeFilterType.unread;

  bool get hasActiveFilters =>
      filterType != NoticeFilterType.all ||
      selectedCategory != NoticeCategory.all ||
      searchQuery.trim().isNotEmpty;
}
