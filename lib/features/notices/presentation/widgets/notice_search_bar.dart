import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/notice_providers.dart';

class NoticeSearchBar extends ConsumerStatefulWidget {
  const NoticeSearchBar({super.key});

  @override
  ConsumerState<NoticeSearchBar> createState() => _NoticeSearchBarState();
}

class _NoticeSearchBarState extends ConsumerState<NoticeSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = context.spacing;
    final semantic = context.semanticColors;

    final debugFailActive = ref.watch(debugFailSwitchProvider);
    final searchQuery = ref.watch(
      noticeFilterProvider.select((state) => state.searchQuery),
    );

    if (searchQuery.isEmpty && _controller.text.isNotEmpty) {
      _controller.clear();
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.sm,
      ),
      child: Row(
        children: [
          // Search Input Field
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withAlpha(120),
                borderRadius: BorderRadius.circular(spacing.radiusPill),
                border: Border.all(color: theme.dividerColor),
              ),
              child: TextField(
                controller: _controller,
                onChanged: (value) {
                  ref.read(noticeFilterProvider.notifier).setSearchQuery(value);
                },
                decoration: InputDecoration(
                  hintText: 'search_placeholder'.tr(),
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withAlpha(140),
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colorScheme.primary,
                  ),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _controller.clear();
                            ref
                                .read(noticeFilterProvider.notifier)
                                .setSearchQuery('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: spacing.md),
                ),
              ),
            ),
          ),
          SizedBox(width: spacing.sm),

          // Language Switcher (EN / BN) via EasyLocalization
          Tooltip(
            message: 'language_toggle_tooltip'.tr(),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(spacing.radiusPill),
              child: InkWell(
                onTap: () {
                  final nextLocale = context.locale.languageCode == 'en'
                      ? const Locale('bn')
                      : const Locale('en');
                  context.setLocale(nextLocale);
                },
                borderRadius: BorderRadius.circular(spacing.radiusPill),
                child: Container(
                  height: 48,
                  padding: EdgeInsets.symmetric(horizontal: spacing.md),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(spacing.radiusPill),
                    border:
                        Border.all(color: colorScheme.primary.withAlpha(80)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.language_rounded,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      SizedBox(width: spacing.xs),
                      Text(
                        'language_toggle_label'.tr(),
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: spacing.xs),

          // Single-Shot Debug Fail Switch (fails the next load or save once)
          IconButton(
            tooltip: 'simulate_error_tooltip'.tr(),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  debugFailActive
                      ? Icons.bug_report_rounded
                      : Icons.bug_report_outlined,
                  color: debugFailActive
                      ? colorScheme.error
                      : colorScheme.onSurface.withAlpha(150),
                ),
                if (debugFailActive)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              ref.read(debugFailSwitchProvider.notifier).toggle();
              final isNowArmed = ref.read(debugFailSwitchProvider);

              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    backgroundColor:
                        isNowArmed ? colorScheme.error : semantic.successAccent,
                    content: Text(
                      isNowArmed ? 'debug_fail_on'.tr() : 'debug_fail_off'.tr(),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
            },
          ),
        ],
      ),
    );
  }
}
