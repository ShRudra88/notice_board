import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/locale_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/notice_category.dart';
import '../../domain/notice_filter.dart';
import '../providers/notice_providers.dart';

class NoticeFilterChips extends ConsumerWidget {
  const NoticeFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;
    final locale = context.locale;

    final filterState = ref.watch(noticeFilterProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final categories = NoticeCategory.values;

    final isAllSelected = filterState.filterType == NoticeFilterType.all &&
        filterState.selectedCategory == NoticeCategory.all;

    return Container(
      height: 44,
      margin: EdgeInsets.symmetric(vertical: spacing.xxs),
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: spacing.lg),
        scrollDirection: Axis.horizontal,
        children: [
          // All Filter Chip
          FilterChip(
            selected: isAllSelected,
            showCheckmark: false,
            avatar: Icon(
              Icons.grid_view_rounded,
              size: 16,
              color:
                  isAllSelected ? colorScheme.onPrimary : colorScheme.primary,
            ),
            label: Text(
              'filter_all'.tr(),
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isAllSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurface,
              ),
            ),
            selectedColor: colorScheme.primary,
            backgroundColor: colorScheme.surfaceContainerHighest.withAlpha(110),
            side: BorderSide(
              color: isAllSelected ? colorScheme.primary : theme.dividerColor,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(spacing.radiusPill),
            ),
            onSelected: (_) {
              ref
                  .read(noticeFilterProvider.notifier)
                  .setFilterType(NoticeFilterType.all);
              ref
                  .read(noticeFilterProvider.notifier)
                  .setCategory(NoticeCategory.all);
            },
          ),
          SizedBox(width: spacing.sm),

          // Unread Filter Chip
          FilterChip(
            selected: filterState.isUnreadOnly,
            showCheckmark: false,
            avatar: Icon(
              Icons.mark_email_unread_rounded,
              size: 16,
              color: filterState.isUnreadOnly
                  ? colorScheme.onPrimary
                  : colorScheme.primary,
            ),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'filter_unread'.tr(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: filterState.isUnreadOnly
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
                ),
                if (unreadCount > 0) ...[
                  SizedBox(width: spacing.xs),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing.xs,
                      vertical: spacing.xxs / 2,
                    ),
                    decoration: BoxDecoration(
                      color: filterState.isUnreadOnly
                          ? colorScheme.onPrimary.withAlpha(55)
                          : colorScheme.primary,
                      borderRadius: BorderRadius.circular(spacing.radiusSm),
                    ),
                    child: Text(
                      LocaleFormatter.formatNumber(
                        unreadCount,
                        locale.languageCode,
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            selectedColor: colorScheme.primary,
            backgroundColor: colorScheme.surfaceContainerHighest.withAlpha(110),
            side: BorderSide(
              color: filterState.isUnreadOnly
                  ? colorScheme.primary
                  : theme.dividerColor,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(spacing.radiusPill),
            ),
            onSelected: (_) {
              final nextType = filterState.isUnreadOnly
                  ? NoticeFilterType.all
                  : NoticeFilterType.unread;
              ref.read(noticeFilterProvider.notifier).setFilterType(nextType);
            },
          ),
          SizedBox(width: spacing.sm),

          // Bonus Category Chips
          ...categories.where((c) => c != NoticeCategory.all).map((category) {
            final isSelected = filterState.selectedCategory == category;
            final chipColor = category.colorOf(context);

            return Padding(
              padding: EdgeInsets.only(right: spacing.sm),
              child: FilterChip(
                selected: isSelected,
                showCheckmark: false,
                avatar: Icon(
                  category.icon,
                  size: 16,
                  color: isSelected ? colorScheme.onPrimary : chipColor,
                ),
                label: Text(
                  category.localizedLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
                ),
                selectedColor: chipColor,
                backgroundColor:
                    colorScheme.surfaceContainerHighest.withAlpha(110),
                side: BorderSide(
                  color: isSelected ? chipColor : theme.dividerColor,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(spacing.radiusPill),
                ),
                onSelected: (_) {
                  ref.read(noticeFilterProvider.notifier).setCategory(
                        isSelected ? NoticeCategory.all : category,
                      );
                },
              ),
            );
          }),

          if (filterState.hasActiveFilters)
            ActionChip(
              onPressed: () {
                ref.read(noticeFilterProvider.notifier).resetFilters();
              },
              avatar: Icon(
                Icons.refresh_rounded,
                size: 16,
                color: colorScheme.error,
              ),
              label: Text(
                'reset_filters'.tr(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: colorScheme.error.withAlpha(20),
              side: BorderSide(color: colorScheme.error.withAlpha(65)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(spacing.radiusPill),
              ),
            ),
        ],
      ),
    );
  }
}
