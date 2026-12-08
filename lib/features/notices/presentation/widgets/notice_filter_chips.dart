import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../domain/notice_category.dart';
import '../../domain/notice_filter.dart';
import '../providers/notice_providers.dart';

class NoticeFilterChips extends ConsumerWidget {
  const NoticeFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);
    final filterState = ref.watch(filterStateProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final theme = Theme.of(context);

    final primaryTeal = const Color(0xFF0891B2);
    final categories = NoticeCategory.values;

    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          // All Notices Filter Chip
          FilterChip(
            selected: filterState.filterType == NoticeFilterType.all && filterState.selectedCategory == NoticeCategory.all,
            showCheckmark: false,
            avatar: Icon(
              Icons.grid_view_rounded,
              size: 16,
              color: (filterState.filterType == NoticeFilterType.all && filterState.selectedCategory == NoticeCategory.all)
                  ? Colors.white
                  : primaryTeal,
            ),
            label: Text(
              strings.allFilter,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: (filterState.filterType == NoticeFilterType.all && filterState.selectedCategory == NoticeCategory.all)
                    ? Colors.white
                    : theme.textTheme.bodyMedium?.color,
              ),
            ),
            selectedColor: primaryTeal,
            backgroundColor: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
            side: BorderSide(
              color: (filterState.filterType == NoticeFilterType.all && filterState.selectedCategory == NoticeCategory.all)
                  ? primaryTeal
                  : theme.dividerColor.withAlpha(50),
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            onSelected: (_) {
              ref.read(filterStateProvider.notifier).setFilterType(NoticeFilterType.all);
              ref.read(filterStateProvider.notifier).setCategory(NoticeCategory.all);
              ref.read(noticeListProvider.notifier).loadNotices();
            },
          ),
          const SizedBox(width: 8),

          // Unread Filter Chip
          FilterChip(
            selected: filterState.isUnreadOnly,
            showCheckmark: false,
            avatar: Icon(
              Icons.mark_email_unread_rounded,
              size: 16,
              color: filterState.isUnreadOnly ? Colors.white : primaryTeal,
            ),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  strings.unreadFilter,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: filterState.isUnreadOnly ? Colors.white : theme.textTheme.bodyMedium?.color,
                  ),
                ),
                if (unreadCount > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: filterState.isUnreadOnly ? Colors.white.withAlpha(60) : primaryTeal,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$unreadCount',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            selectedColor: primaryTeal,
            backgroundColor: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
            side: BorderSide(
              color: filterState.isUnreadOnly ? primaryTeal : theme.dividerColor.withAlpha(50),
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            onSelected: (_) {
              final newType = filterState.isUnreadOnly ? NoticeFilterType.all : NoticeFilterType.unread;
              ref.read(filterStateProvider.notifier).setFilterType(newType);
              ref.read(noticeListProvider.notifier).loadNotices();
            },
          ),
          const SizedBox(width: 8),

          // Category Chips
          ...categories.where((c) => c != NoticeCategory.all).map((category) {
            final isSelected = filterState.selectedCategory == category;
            final chipColor = category.color;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: isSelected,
                showCheckmark: false,
                avatar: Icon(
                  category.icon,
                  size: 16,
                  color: isSelected ? Colors.white : chipColor,
                ),
                label: Text(
                  language == AppLanguage.bn ? category.labelBn : category.labelEn,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color,
                  ),
                ),
                selectedColor: chipColor,
                backgroundColor: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
                side: BorderSide(
                  color: isSelected ? chipColor : theme.dividerColor.withAlpha(50),
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                onSelected: (_) {
                  ref.read(filterStateProvider.notifier).setCategory(isSelected ? NoticeCategory.all : category);
                },
              ),
            );
          }),

          // Clear Filters Button
          if (filterState.hasActiveFilters)
            ActionChip(
              onPressed: () {
                ref.read(filterStateProvider.notifier).resetFilters();
                ref.read(noticeListProvider.notifier).loadNotices();
              },
              avatar: const Icon(Icons.refresh_rounded, size: 16, color: Colors.redAccent),
              label: Text(
                strings.clearFilters,
                style: const TextStyle(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
              backgroundColor: Colors.red.withAlpha(20),
              side: BorderSide(color: Colors.red.withAlpha(60)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
        ],
      ),
    );
  }
}
