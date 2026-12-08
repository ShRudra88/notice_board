import 'notice_category.dart';

enum NoticeFilterType { all, unread }

class NoticeFilterState {
  final NoticeFilterType filterType;
  final NoticeCategory selectedCategory;
  final String searchQuery;

  const NoticeFilterState({
    this.filterType = NoticeFilterType.all,
    this.selectedCategory = NoticeCategory.all,
    this.searchQuery = '',
  });

  bool get isUnreadOnly => filterType == NoticeFilterType.unread;

  NoticeFilterState copyWith({
    NoticeFilterType? filterType,
    NoticeCategory? selectedCategory,
    String? searchQuery,
  }) {
    return NoticeFilterState(
      filterType: filterType ?? this.filterType,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  bool get hasActiveFilters =>
      filterType != NoticeFilterType.all ||
      selectedCategory != NoticeCategory.all ||
      searchQuery.trim().isNotEmpty;
}
