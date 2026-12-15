import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/locale_provider.dart';
import '../providers/notice_providers.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_chips.dart';
import '../widgets/notice_search_bar.dart';

class NoticeListScreen extends ConsumerWidget {
  const NoticeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final filteredNoticesAsync = ref.watch(filteredNoticesProvider);
    final unreadCount = ref.watch(unreadCountProvider);
    final totalCount = ref.watch(totalCountProvider);
    final filterState = ref.watch(filterStateProvider);
    final primaryTeal = const Color(0xFF0891B2);

    // Listen for Rollback Events to show Snackbar + Retry
    ref.listen<RollbackEvent?>(rollbackEventStreamProvider, (previous, next) {
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFE5484D),
            content: Text(next.message),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: strings.retry,
              textColor: Colors.white,
              onPressed: () {
                if (next.noticeId == 'ALL') {
                  ref.read(noticeListProvider.notifier).markAllAsRead();
                } else if (next.intendedReadState) {
                  ref.read(noticeListProvider.notifier).markAsRead(next.noticeId);
                } else {
                  ref.read(noticeListProvider.notifier).markAsUnread(next.noticeId);
                }
              },
            ),
          ),
        );
        // Reset event after consuming
        ref.read(rollbackEventStreamProvider.notifier).state = null;
      }
    });

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        scrolledUnderElevation: 2,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryTeal.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: primaryTeal,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.appTitle,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    strings.appSubtitle,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withAlpha(160),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Mark All Read Action Button
          if (unreadCount > 0)
            IconButton(
              tooltip: strings.markAllRead,
              icon: Icon(
                Icons.done_all_rounded,
                color: primaryTeal,
              ),
              onPressed: () {
                ref.read(noticeListProvider.notifier).markAllAsRead();
              },
            ),

          // Unread Pill Badge
          if (unreadCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 16, left: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: primaryTeal,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primaryTeal.withAlpha(100),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.mark_email_unread_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    strings.formatUnread(unreadCount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          const NoticeSearchBar(),

          // Category & Filter Chips
          const NoticeFilterChips(),

          const SizedBox(height: 4),

          // Main Notices Content View
          Expanded(
            child: RefreshIndicator(
              color: primaryTeal,
              onRefresh: () async {
                await ref.read(noticeListProvider.notifier).loadNotices(isRefresh: true);
              },
              child: filteredNoticesAsync.when(
                data: (notices) {
                  if (notices.isEmpty) {
                    return _buildEmptyState(context, ref, filterState.isUnreadOnly);
                  }

                  final pinnedNotices = notices.where((n) => n.isPinned).toList();
                  final otherNotices = notices.where((n) => !n.isPinned).toList();

                  return ListView(
                    padding: const EdgeInsets.only(top: 4, bottom: 24),
                    children: [
                      // Pinned Section
                      if (pinnedNotices.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          strings.pinnedSection,
                          Icons.push_pin_rounded,
                          Colors.amber[800]!,
                          pinnedNotices.length,
                        ),
                        ...pinnedNotices.map((n) => NoticeCard(key: ValueKey(n.id), notice: n)),
                        const SizedBox(height: 12),
                      ],

                      // Recent Announcements Section
                      if (otherNotices.isNotEmpty) ...[
                        _buildSectionHeader(
                          context,
                          strings.recentSection,
                          Icons.article_rounded,
                          primaryTeal,
                          otherNotices.length,
                        ),
                        ...otherNotices.map((n) => NoticeCard(key: ValueKey(n.id), notice: n)),
                      ],

                      // Bottom Stats Counter
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            strings.formatTotal(totalCount),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.hintColor.withAlpha(140),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => _buildLoadingSkeleton(context),
                error: (err, stack) => _buildErrorState(context, ref, err.toString()),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref, bool isUnreadFilter) {
    final strings = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final primaryTeal = const Color(0xFF0891B2);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: 400,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isUnreadFilter ? Colors.green.withAlpha(30) : primaryTeal.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isUnreadFilter ? Icons.verified_outlined : Icons.search_off_rounded,
                size: 56,
                color: isUnreadFilter ? Colors.green[700] : primaryTeal,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isUnreadFilter ? strings.allCaughtUpTitle : strings.noNoticesFound,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isUnreadFilter ? strings.allCaughtUpSubtitle : strings.noNoticesSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(filterStateProvider.notifier).resetFilters();
                ref.read(noticeListProvider.notifier).loadNotices();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(strings.clearFilters),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String errorMsg) {
    final strings = ref.watch(appStringsProvider);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: 400,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFFE5484D).withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                size: 56,
                color: Color(0xFFE5484D),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              strings.errorTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFE5484D),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMsg,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(noticeListProvider.notifier).loadNotices(isRefresh: true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0891B2),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(strings.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor.withAlpha(40)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(60),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 60,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.grey.withAlpha(50),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(70),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 200,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(40),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
