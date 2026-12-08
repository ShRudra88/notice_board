import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/locale_provider.dart';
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
    final language = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final isErrorSimulated = ref.watch(simulateErrorProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Search Input Field
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withAlpha(120),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: theme.dividerColor.withAlpha(60),
                ),
              ),
              child: TextField(
                controller: _controller,
                onChanged: (value) {
                  ref.read(filterStateProvider.notifier).setSearchQuery(value);
                },
                decoration: InputDecoration(
                  hintText: strings.searchPlaceholder,
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: theme.hintColor.withAlpha(160),
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  suffixIcon: _controller.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _controller.clear();
                            ref.read(filterStateProvider.notifier).setSearchQuery('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Language Switcher Button (EN / BN)
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: () {
                ref.read(languageProvider.notifier).toggleLanguage();
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withAlpha(180),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: theme.colorScheme.primary.withAlpha(80),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      language == AppLanguage.en ? 'BN' : 'EN',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Network Error Simulation Toggle Button
          IconButton(
            tooltip: strings.simulateError,
            icon: Icon(
              isErrorSimulated ? Icons.wifi_off_rounded : Icons.wifi_rounded,
              color: isErrorSimulated ? Colors.redAccent : theme.hintColor,
            ),
            onPressed: () {
              final newValue = !isErrorSimulated;
              ref.read(simulateErrorProvider.notifier).state = newValue;
              ref.read(noticeRepositoryProvider).setSimulateError(newValue);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: newValue ? Colors.red[800] : Colors.green[800],
                  content: Text(
                    newValue
                        ? 'Simulating Network Error! Pull to refresh or hit Retry.'
                        : 'Network restored to normal mode.',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );

              // Reload to reflect error state if toggle on
              ref.read(noticeListProvider.notifier).loadNotices();
            },
          ),
        ],
      ),
    );
  }
}
