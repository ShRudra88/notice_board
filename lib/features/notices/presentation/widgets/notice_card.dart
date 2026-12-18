import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/locale_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import '../providers/notice_providers.dart';

class NoticeCard extends ConsumerWidget {
  final Notice notice;

  const NoticeCard({
    super.key,
    required this.notice,
  });

  void _handleTap(WidgetRef ref) {
    ref.read(expandedNoticesProvider.notifier).toggle(notice.id);

    if (!notice.isRead) {
      ref.read(noticeListProvider.notifier).markAsRead(notice.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;
    final semantic = context.semanticColors;
    final locale = context.locale;
    final lang = locale.languageCode;

    final isExpanded = ref.watch(
      expandedNoticesProvider.select((ids) => ids.contains(notice.id)),
    );

    final category = notice.category;
    final categoryColor = category.colorOf(context);
    final title = notice.localizedTitle(lang);
    final body = notice.localizedBody(lang);
    final author = notice.localizedAuthor(lang);
    final timeStr = LocaleFormatter.formatRelativeTime(
      notice.publishedAt,
      locale,
    );

    final cardBackground =
        notice.isRead ? semantic.readSurface : semantic.unreadSurface;
    final contentOpacity = notice.isRead && !isExpanded ? 0.72 : 1.0;

    return Dismissible(
      key: ValueKey('dismiss_${notice.id}'),
      direction: DismissDirection.horizontal,
      confirmDismiss: (_) async {
        final wasRead = notice.isRead;
        final notifier = ref.read(noticeListProvider.notifier);

        if (wasRead) {
          notifier.markAsUnread(notice.id);
        } else {
          notifier.markAsRead(notice.id);
        }

        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            backgroundColor: semantic.snackbarSurface,
            content: Text(
              wasRead ? 'marked_as_unread'.tr() : 'marked_as_read'.tr(),
            ),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'undo'.tr(),
              textColor: semantic.snackbarAction,
              onPressed: () {
                if (wasRead) {
                  notifier.markAsRead(notice.id, isUndo: true);
                } else {
                  notifier.markAsUnread(notice.id, isUndo: true);
                }
              },
            ),
          ),
        );

        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: spacing.xl),
        color: colorScheme.primary.withAlpha(35),
        child: Icon(
          notice.isRead
              ? Icons.mark_email_unread_rounded
              : Icons.mark_email_read_rounded,
          color: colorScheme.primary,
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: spacing.xl),
        color: colorScheme.primary.withAlpha(35),
        child: Icon(
          notice.isRead
              ? Icons.mark_email_unread_rounded
              : Icons.mark_email_read_rounded,
          color: colorScheme.primary,
        ),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: contentOpacity,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: EdgeInsets.symmetric(
            horizontal: spacing.lg,
            vertical: spacing.xs,
          ),
          decoration: BoxDecoration(
            color: cardBackground,
            borderRadius: BorderRadius.circular(spacing.radiusLg),
            border: Border.all(
              color: notice.isRead
                  ? theme.dividerColor
                  : colorScheme.primary.withAlpha(80),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.onSurface.withAlpha(notice.isRead ? 6 : 16),
                blurRadius: isExpanded ? 10 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(spacing.radiusLg),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: notice.isRead ? 3.0 : 5.0,
                    color: notice.isRead
                        ? categoryColor.withAlpha(90)
                        : colorScheme.primary,
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _handleTap(ref),
                    splashColor: colorScheme.primary.withAlpha(25),
                    highlightColor: colorScheme.primary.withAlpha(12),
                    child: Padding(
                      padding: EdgeInsets.all(spacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header: Category Chip, Pin Badge, Unread Indicator & Time
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: spacing.sm,
                              runSpacing: spacing.xs,
                              children: [
                                Wrap(
                                  spacing: spacing.xs,
                                  runSpacing: spacing.xxs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal:
                                            spacing.sm + spacing.xxs / 2,
                                        vertical: spacing.xxs,
                                      ),
                                      decoration: BoxDecoration(
                                        color: categoryColor.withAlpha(25),
                                        borderRadius: BorderRadius.circular(
                                          spacing.radiusPill,
                                        ),
                                        border: Border.all(
                                          color: categoryColor.withAlpha(60),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            category.icon,
                                            size: 14,
                                            color: categoryColor,
                                          ),
                                          SizedBox(width: spacing.xs),
                                          Text(
                                            category.localizedLabel,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: categoryColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (notice.isPinned)
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: spacing.sm,
                                          vertical: spacing.xxs,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              semantic.pinAccent.withAlpha(32),
                                          borderRadius: BorderRadius.circular(
                                            spacing.radiusPill,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.push_pin_rounded,
                                              size: 13,
                                              color: semantic.pinAccent,
                                            ),
                                            SizedBox(width: spacing.xxs),
                                            Text(
                                              'pinned_badge'.tr(),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: semantic.pinAccent,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                // Unread indicator (obvious without color alone: dot + text badge) & time
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!notice.isRead) ...[
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: spacing.sm,
                                          vertical: spacing.xxs / 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              colorScheme.primary.withAlpha(28),
                                          borderRadius: BorderRadius.circular(
                                            spacing.radiusSm,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 7,
                                              height: 7,
                                              decoration: BoxDecoration(
                                                color: colorScheme.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            SizedBox(width: spacing.xxs),
                                            Text(
                                              'new_badge'.tr(),
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: colorScheme.primary,
                                                letterSpacing: 0.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: spacing.xs),
                                    ],
                                    Text(
                                      timeStr,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurface
                                            .withAlpha(155),
                                        fontWeight: notice.isRead
                                            ? FontWeight.normal
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: spacing.md),

                          // Notice Title
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: notice.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: notice.isRead
                                  ? colorScheme.onSurface.withAlpha(190)
                                  : colorScheme.onSurface,
                            ),
                          ),

                          SizedBox(height: spacing.sm),

                          // Collapsed snippet vs expanded full notice body
                          AnimatedCrossFade(
                            firstChild: Text(
                              body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface.withAlpha(185),
                                height: 1.4,
                              ),
                            ),
                            secondChild: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: spacing.xxs),
                                Text(
                                  body,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                                SizedBox(height: spacing.md),
                                Divider(color: theme.dividerColor),
                                SizedBox(height: spacing.sm),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.account_circle_outlined,
                                      size: 18,
                                      color:
                                          colorScheme.onSurface.withAlpha(165),
                                    ),
                                    SizedBox(width: spacing.xs),
                                    Expanded(
                                      child: Text(
                                        'posted_by'.tr(
                                          namedArgs: {'author': author},
                                        ),
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (notice.hasAttachment) ...[
                                  SizedBox(height: spacing.md),
                                  InkWell(
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'downloading_attachment'.tr(
                                                namedArgs: {
                                                  'name':
                                                      notice.attachmentName!,
                                                },
                                              ),
                                            ),
                                            duration:
                                                const Duration(seconds: 2),
                                          ),
                                        );
                                    },
                                    borderRadius: BorderRadius.circular(
                                      spacing.radiusSm,
                                    ),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: spacing.md,
                                        vertical: spacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            colorScheme.primary.withAlpha(20),
                                        borderRadius: BorderRadius.circular(
                                          spacing.radiusSm,
                                        ),
                                        border: Border.all(
                                          color:
                                              colorScheme.primary.withAlpha(60),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.attachment_rounded,
                                            color: colorScheme.primary,
                                            size: 20,
                                          ),
                                          SizedBox(width: spacing.sm),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'attachment'.tr(),
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: colorScheme.onSurface
                                                        .withAlpha(150),
                                                  ),
                                                ),
                                                Text(
                                                  notice.attachmentName!,
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: colorScheme.primary,
                                                  ),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            Icons.download_rounded,
                                            color: colorScheme.primary,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                                SizedBox(height: spacing.md),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Wrap(
                                    alignment: WrapAlignment.end,
                                    spacing: spacing.sm,
                                    runSpacing: spacing.xxs,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () {
                                          final notifier = ref.read(
                                            noticeListProvider.notifier,
                                          );
                                          if (notice.isRead) {
                                            notifier.markAsUnread(notice.id);
                                          } else {
                                            notifier.markAsRead(notice.id);
                                          }
                                        },
                                        icon: Icon(
                                          notice.isRead
                                              ? Icons.mark_email_unread_outlined
                                              : Icons.mark_email_read_outlined,
                                          size: 18,
                                        ),
                                        label: Text(
                                          notice.isRead
                                              ? 'mark_as_unread'.tr()
                                              : 'mark_as_read'.tr(),
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: () {
                                          ref
                                              .read(noticeListProvider.notifier)
                                              .togglePin(notice.id);
                                        },
                                        icon: Icon(
                                          notice.isPinned
                                              ? Icons.push_pin_outlined
                                              : Icons.push_pin_rounded,
                                          size: 18,
                                          color: notice.isPinned
                                              ? semantic.pinAccent
                                              : null,
                                        ),
                                        label: Text(
                                          notice.isPinned
                                              ? 'unpin'.tr()
                                              : 'pin'.tr(),
                                          style: TextStyle(
                                            color: notice.isPinned
                                                ? semantic.pinAccent
                                                : null,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            crossFadeState: isExpanded
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 250),
                          ),

                          SizedBox(height: spacing.xxs),
                          Center(
                            child: Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 20,
                              color: colorScheme.onSurface.withAlpha(110),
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
      ),
    );
  }
}
