import 'notice_category.dart';

class NoticeFilterState {
  final NoticeCategory selectedCategory;
  final String searchQuery;
  final bool showUnreadOnly;

  const NoticeFilterState({
    this.selectedCategory = NoticeCategory.all,
    this.searchQuery = '',
    this.showUnreadOnly = false,
  });

  NoticeFilterState copyWith({
    NoticeCategory? selectedCategory,
    String? searchQuery,
    bool? showUnreadOnly,
  }) {
    return NoticeFilterState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      showUnreadOnly: showUnreadOnly ?? this.showUnreadOnly,
    );
  }

  bool get hasActiveFilters =>
      selectedCategory != NoticeCategory.all || searchQuery.isNotEmpty || showUnreadOnly;
}
