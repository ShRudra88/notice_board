import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../domain/notice_category.dart';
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

    final categories = NoticeCategory.values;

    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1 + (filterState.hasActiveFilters ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          // Reset Filters Button
          if (filterState.hasActiveFilters && index == categories.length + 1) {
            return ActionChip(
              onPressed: () {
                ref.read(filterStateProvider.notifier).resetFilters();
              },
              avatar: const Icon(Icons.refresh_rounded, size: 16, color: Colors.redAccent),
              label: Text(
                strings.clearFilters,
                style: const TextStyle(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.w600),
              ),
              backgroundColor: Colors.red.withAlpha(20),
              side: BorderSide(color: Colors.red.withAlpha(60)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            );
          }

          // Unread Only Chip
          if (index == categories.length) {
            final isSelected = filterState.showUnreadOnly;
            return FilterChip(
              selected: isSelected,
              showCheckmark: false,
              avatar: Icon(
                Icons.mark_email_unread_rounded,
                size: 16,
                color: isSelected ? Colors.white : const Color(0xFF0052CC),
              ),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.unreadOnly,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : theme.textTheme.bodyMedium?.color,
                    ),
                  ),
                  if (unreadCount > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white.withAlpha(60) : const Color(0xFF0052CC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$unreadCount',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              selectedColor: const Color(0xFF0052CC),
              backgroundColor: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
              side: BorderSide(
                color: isSelected ? const Color(0xFF0052CC) : theme.dividerColor.withAlpha(50),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              onSelected: (_) {
                ref.read(filterStateProvider.notifier).toggleUnreadOnly();
              },
            );
          }

          // Category Chips
          final category = categories[index];
          final isSelected = filterState.selectedCategory == category;
          final chipColor = category.color;

          return FilterChip(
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
              ref.read(filterStateProvider.notifier).setCategory(category);
            },
          );
        },
      ),
    );
  }
}
