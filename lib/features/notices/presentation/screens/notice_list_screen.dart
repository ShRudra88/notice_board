import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/locale_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/notice_providers.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_chips.dart';
import '../widgets/notice_search_bar.dart';

class NoticeListScreen extends ConsumerWidget {
  const NoticeListScreen({super.key});

  String _rollbackMessage(RollbackAction action) {
    switch (action) {
      case RollbackAction.markAsRead:
        return 'rollback_mark_read'.tr();
      case RollbackAction.markAsUnread:
        return 'rollback_mark_unread'.tr();
      case RollbackAction.markAllAsRead:
        return 'rollback_mark_all_read'.tr();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;
    final semantic = context.semanticColors;
    final locale = context.locale;

    final filteredNoticesAsync = ref.watch(filteredNoticesProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final totalCount = ref.watch(totalCountProvider);
    final filterState = ref.watch(noticeFilterProvider);

    ref.listen<RollbackEvent?>(rollbackEventNotifierProvider, (previous, next) {
      if (next == null) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: semantic.snackbarSurface,
          content: Text(_rollbackMessage(next.action)),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'retry_upper'.tr(),
            textColor: semantic.snackbarAction,
            onPressed: () {
              final notifier = ref.read(noticeListProvider.notifier);
              switch (next.action) {
                case RollbackAction.markAllAsRead:
                  notifier.markAllAsRead();
                case RollbackAction.markAsRead:
                  notifier.markAsRead(next.noticeId);
                case RollbackAction.markAsUnread:
                  notifier.markAsUnread(next.noticeId);
              }
            },
          ),
        ),
      );
      ref.read(rollbackEventNotifierProvider.notifier).clear();
    });

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        scrolledUnderElevation: 2,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        title: Row(
          children: [
            Flexible(
              child: Text(
                'app_title'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            if (unreadCount > 0) ...[
              SizedBox(width: spacing.sm),
              Semantics(
                label: LocaleFormatter.formatUnreadCount(unreadCount, locale),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.sm,
                    vertical: spacing.xxs / 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(spacing.radiusPill),
                  ),
                  child: Text(
                    LocaleFormatter.formatNumber(
                      unreadCount,
                      locale.languageCode,
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: spacing.sm),
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () {
                ref.read(noticeListProvider.notifier).markAllAsRead();
              },
              child: Text(
                'mark_all_read'.tr(),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          SizedBox(width: spacing.xs),
        ],
      ),
      body: Column(
        children: [
          const NoticeSearchBar(),
          const NoticeFilterChips(),
          SizedBox(height: spacing.xxs),
          Expanded(
            child: RefreshIndicator(
              color: colorScheme.primary,
              onRefresh: () => ref.read(noticeListProvider.notifier).refresh(),
              child: filteredNoticesAsync.when(
                data: (notices) {
                  if (notices.isEmpty) {
                    return _buildEmptyState(
                      context,
                      ref,
                      isUnreadFilter: filterState.isUnreadOnly,
                      hasActiveFilters: filterState.hasActiveFilters,
                    );
                  }

                  final pinnedNotices =
                      notices.where((n) => n.isPinned).toList();
                  final otherNotices =
                      notices.where((n) => !n.isPinned).toList();

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(
                      top: spacing.xxs,
                      bottom: spacing.xl,
                    ),
                    children: [
                      if (pinnedNotices.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          'section_pinned'.tr(),
                          Icons.push_pin_rounded,
                          semantic.pinAccent,
                          pinnedNotices.length,
                        ),
                        ...pinnedNotices.map(
                          (n) => NoticeCard(key: ValueKey(n.id), notice: n),
                        ),
                        SizedBox(height: spacing.md),
                      ],
                      if (otherNotices.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          'section_recent'.tr(),
                          Icons.article_rounded,
                          colorScheme.primary,
                          otherNotices.length,
                        ),
                        ...otherNotices.map(
                          (n) => NoticeCard(key: ValueKey(n.id), notice: n),
                        ),
                      ],
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: spacing.lg),
                        child: Center(
                          child: Text(
                            LocaleFormatter.formatTotalNotices(
                              totalCount,
                              locale,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withAlpha(140),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => _buildLoadingSkeleton(context),
                error: (_, __) => _buildErrorState(context, ref),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
    Color iconColor,
    int count,
  ) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final countText =
        LocaleFormatter.formatNumber(count, context.locale.languageCode);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.lg + spacing.xxs,
        vertical: spacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          SizedBox(width: spacing.sm),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
          ),
          SizedBox(width: spacing.xs),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.sm,
              vertical: spacing.xxs / 2,
            ),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(30),
              borderRadius: BorderRadius.circular(spacing.radiusSm),
            ),
            child: Text(
              countText,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    WidgetRef ref, {
    required bool isUnreadFilter,
    required bool hasActiveFilters,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;
    final semantic = context.semanticColors;

    final IconData icon;
    final Color iconColor;
    final Color circleColor;
    final String title;
    final String subtitle;

    if (isUnreadFilter) {
      icon = Icons.verified_outlined;
      iconColor = semantic.successAccent;
      circleColor = semantic.successAccent.withAlpha(30);
      title = 'all_caught_up_title'.tr();
      subtitle = 'all_caught_up_subtitle'.tr();
    } else if (hasActiveFilters) {
      icon = Icons.search_off_rounded;
      iconColor = colorScheme.primary;
      circleColor = colorScheme.primaryContainer;
      title = 'empty_filtered_title'.tr();
      subtitle = 'empty_filtered_subtitle'.tr();
    } else {
      icon = Icons.campaign_rounded;
      iconColor = colorScheme.primary;
      circleColor = colorScheme.primaryContainer;
      title = 'empty_notices_title'.tr();
      subtitle = 'empty_notices_subtitle'.tr();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.xxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(spacing.xl),
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 52, color: iconColor),
                    ),
                    SizedBox(height: spacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withAlpha(165),
                      ),
                    ),
                    if (hasActiveFilters) ...[
                      SizedBox(height: spacing.xl),
                      ElevatedButton.icon(
                        onPressed: () {
                          ref
                              .read(noticeFilterProvider.notifier)
                              .resetFilters();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          padding: EdgeInsets.symmetric(
                            horizontal: spacing.lg,
                            vertical: spacing.md,
                          ),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text('reset_filters'.tr()),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.xxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(spacing.xl),
                      decoration: BoxDecoration(
                        color: colorScheme.error.withAlpha(28),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 52,
                        color: colorScheme.error,
                      ),
                    ),
                    SizedBox(height: spacing.lg),
                    Text(
                      'error_load_title'.tr(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    Text(
                      'error_load_subtitle'.tr(),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withAlpha(165),
                      ),
                    ),
                    SizedBox(height: spacing.xl),
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.read(noticeListProvider.notifier).refresh();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        padding: EdgeInsets.symmetric(
                          horizontal: spacing.xl,
                          vertical: spacing.md,
                        ),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text('retry'.tr()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = context.spacing;
    final semantic = context.semanticColors;

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(spacing.lg),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: spacing.md),
          padding: EdgeInsets.all(spacing.lg),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(spacing.radiusLg),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: semantic.skeletonBase,
                  borderRadius: BorderRadius.circular(spacing.radiusMd),
                ),
              ),
              SizedBox(width: spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      decoration: BoxDecoration(
                        color: semantic.skeletonBase,
                        borderRadius: BorderRadius.circular(spacing.xxs),
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    Container(
                      width: 160,
                      height: 12,
                      decoration: BoxDecoration(
                        color: semantic.skeletonHighlight,
                        borderRadius: BorderRadius.circular(spacing.xxs),
                      ),
                    ),
                    SizedBox(height: spacing.sm),
                    Container(
                      width: double.infinity,
                      height: 12,
                      decoration: BoxDecoration(
                        color: semantic.skeletonHighlight,
                        borderRadius: BorderRadius.circular(spacing.xxs),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
