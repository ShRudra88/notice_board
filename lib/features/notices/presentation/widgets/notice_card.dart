import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import '../providers/notice_providers.dart';

class NoticeCard extends ConsumerStatefulWidget {
  final Notice notice;

  const NoticeCard({
    super.key,
    required this.notice,
  });

  @override
  ConsumerState<NoticeCard> createState() => _NoticeCardState();
}

class _NoticeCardState extends ConsumerState<NoticeCard> {
  bool _isExpanded = false;

  void _handleTap() {
    setState(() {
      _isExpanded = !_isExpanded;
    });

    if (!widget.notice.isRead) {
      ref.read(noticeListProvider.notifier).markAsRead(widget.notice.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final notice = widget.notice;
    final category = notice.category;

    final title = notice.title(language);
    final body = notice.body(language);
    final author = notice.author(language);
    final timeStr = strings.formatTime(notice.publishedAt);

    final primaryTeal = const Color(0xFF0891B2);
    final unreadBgColor = theme.brightness == Brightness.light
        ? const Color(0xFFE6F6FA)
        : const Color(0xFF0F2530);

    return Dismissible(
      key: ValueKey('dismiss_${notice.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        final wasRead = notice.isRead;
        if (wasRead) {
          ref.read(noticeListProvider.notifier).markAsUnread(notice.id);
        } else {
          ref.read(noticeListProvider.notifier).markAsRead(notice.id);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              wasRead ? strings.swipeToMarkUnread : strings.swipeToMarkRead,
            ),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: strings.undo,
              textColor: primaryTeal,
              onPressed: () {
                if (wasRead) {
                  ref.read(noticeListProvider.notifier).markAsRead(notice.id);
                } else {
                  ref.read(noticeListProvider.notifier).markAsUnread(notice.id);
                }
              },
            ),
          ),
        );

        return false; // Don't remove card from tree
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: primaryTeal.withAlpha(50),
        child: Icon(
          notice.isRead ? Icons.mark_email_unread_rounded : Icons.mark_email_read_rounded,
          color: primaryTeal,
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: primaryTeal.withAlpha(50),
        child: Icon(
          notice.isRead ? Icons.mark_email_unread_rounded : Icons.mark_email_read_rounded,
          color: primaryTeal,
        ),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: notice.isRead ? theme.cardColor : unreadBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withAlpha(40)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(notice.isRead ? 6 : 14),
              blurRadius: _isExpanded ? 10 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: notice.isRead ? 3.0 : 5.0,
                  color: notice.isRead ? category.color.withAlpha(100) : primaryTeal,
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _handleTap,
                  splashColor: primaryTeal.withAlpha(25),
                  highlightColor: primaryTeal.withAlpha(12),
                  child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Category Chip, Pin Icon, Unread Indicator & Time
                    Row(
                      children: [
                        // Category Chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: category.color.withAlpha(25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: category.color.withAlpha(60)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(category.icon, size: 14, color: category.color),
                              const SizedBox(width: 5),
                              Text(
                                language == AppLanguage.bn ? category.labelBn : category.labelEn,
                                style: TextStyle(
                                  color: category.color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Pinned Indicator Badge
                        if (notice.isPinned)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withAlpha(35),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.push_pin_rounded, size: 13, color: Colors.amber),
                                SizedBox(width: 3),
                                Text(
                                  'Pinned',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const Spacer(),

                        // Unread Status Indicator (Obvious without color alone: Badge Icon + Glowing Dot)
                        if (!notice.isRead) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: primaryTeal.withAlpha(25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: primaryTeal,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryTeal.withAlpha(180),
                                        blurRadius: 4,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'NEW',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: primaryTeal,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],

                        // Relative Time
                        Text(
                          timeStr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withAlpha(160),
                            fontWeight: notice.isRead ? FontWeight.normal : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Notice Title
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: notice.isRead ? FontWeight.w600 : FontWeight.bold,
                        fontSize: 16,
                        height: 1.3,
                        color: notice.isRead
                            ? theme.textTheme.titleMedium?.color
                            : (theme.brightness == Brightness.light ? const Color(0xFF0F2530) : Colors.white),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Content: Short snippet when collapsed vs full text when expanded
                    AnimatedCrossFade(
                      firstChild: Text(
                        body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodyMedium?.color?.withAlpha(200),
                          height: 1.4,
                        ),
                      ),
                      secondChild: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            body,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Divider
                          Divider(color: theme.dividerColor.withAlpha(50)),
                          const SizedBox(height: 8),

                          // Author Info
                          Row(
                            children: [
                              Icon(
                                Icons.account_circle_outlined,
                                size: 18,
                                color: theme.textTheme.bodySmall?.color?.withAlpha(180),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${strings.postedBy}: $author',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Attachment Chip (Bonus requirement!)
                          if (notice.attachmentName != null) ...[
                            const SizedBox(height: 10),
                            InkWell(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Downloading ${notice.attachmentName}...'),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: primaryTeal.withAlpha(20),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: primaryTeal.withAlpha(60)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.attachment_rounded, color: primaryTeal, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            strings.attachment,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              color: theme.textTheme.bodySmall?.color?.withAlpha(150),
                                            ),
                                          ),
                                          Text(
                                            notice.attachmentName!,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: primaryTeal,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.download_rounded, color: primaryTeal, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 12),

                          // Action Buttons Bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Toggle Read / Unread
                              TextButton.icon(
                                onPressed: () {
                                  if (notice.isRead) {
                                    ref.read(noticeListProvider.notifier).markAsUnread(notice.id);
                                  } else {
                                    ref.read(noticeListProvider.notifier).markAsRead(notice.id);
                                  }
                                },
                                icon: Icon(
                                  notice.isRead
                                      ? Icons.mark_email_unread_outlined
                                      : Icons.mark_email_read_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  notice.isRead ? strings.markAsUnread : strings.markAsRead,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Pin / Unpin
                              TextButton.icon(
                                onPressed: () {
                                  ref.read(noticeListProvider.notifier).togglePin(notice.id);
                                },
                                icon: Icon(
                                  notice.isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
                                  size: 18,
                                  color: notice.isPinned ? Colors.amber[800] : null,
                                ),
                                label: Text(
                                  notice.isPinned ? strings.unpin : strings.pin,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: notice.isPinned ? Colors.amber[800] : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 250),
                    ),

                    const SizedBox(height: 4),

                    // Expand / Collapse Chevron
                    Center(
                      child: Icon(
                        _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: theme.hintColor.withAlpha(120),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);
  }
}
