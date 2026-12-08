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

class _NoticeCardState extends ConsumerState<NoticeCard> with SingleTickerProviderStateMixin {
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
    final content = notice.content(language);
    final author = notice.author(language);
    final timeStr = strings.formatTime(notice.postedAt);

    final unreadColor = const Color(0xFF0052CC);
    final cardBgColor = notice.isRead
        ? theme.cardColor
        : theme.colorScheme.primaryContainer.withAlpha(20);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notice.isRead
              ? theme.dividerColor.withAlpha(80)
              : unreadColor.withAlpha(120),
          width: notice.isRead ? 1.0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(notice.isRead ? 8 : 15),
            blurRadius: _isExpanded ? 12 : 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _handleTap,
            splashColor: category.color.withAlpha(30),
            highlightColor: category.color.withAlpha(15),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Category Chip, Pin Icon, Unread Indicator, Posted Time
                  Row(
                    children: [
                      // Category Tag
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: category.color.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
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
                            color: Colors.amber.withAlpha(40),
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
                                  fontWeight: FontWeight.w600,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const Spacer(),

                      // Unread Glowing Dot
                      if (!notice.isRead)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: unreadColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: unreadColor.withAlpha(150),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),

                      // Posted Time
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
                          : theme.colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Collapsed Snippet or Full Expanded Content
                  AnimatedCrossFade(
                    firstChild: Text(
                      content,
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
                          content,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Author & Details Divider
                        Divider(color: theme.dividerColor.withAlpha(50)),
                        const SizedBox(height: 8),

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

                        // Attachment section if available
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
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: theme.dividerColor.withAlpha(60)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.picture_as_pdf_rounded, color: Colors.redAccent, size: 22),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          strings.attachment,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: theme.textTheme.bodySmall?.color?.withAlpha(150),
                                          ),
                                        ),
                                        Text(
                                          notice.attachmentName!,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.download_rounded, size: 20),
                                ],
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 12),

                        // Action Buttons Bar (Mark Read/Unread, Pin/Unpin)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Mark Read/Unread Toggle Button
                            TextButton.icon(
                              onPressed: () {
                                if (notice.isRead) {
                                  ref.read(noticeListProvider.notifier).markAsUnread(notice.id);
                                } else {
                                  ref.read(noticeListProvider.notifier).markAsRead(notice.id);
                                }
                              },
                              icon: Icon(
                                notice.isRead ? Icons.mark_email_unread_outlined : Icons.mark_email_read_outlined,
                                size: 18,
                              ),
                              label: Text(
                                notice.isRead ? strings.markAsUnread : strings.markAsRead,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Pin / Unpin Button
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

                  const SizedBox(height: 6),

                  // Expand / Collapse Chevron Indicator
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
      ),
    );
  }
}
