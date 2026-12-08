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
    final debugFailActive = ref.watch(debugFailSwitchProvider);
    final primaryTeal = const Color(0xFF0891B2);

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
                    color: primaryTeal,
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

          // Language Switcher (EN / BN)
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
                  color: primaryTeal.withAlpha(20),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: primaryTeal.withAlpha(80),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.language_rounded,
                      size: 18,
                      color: primaryTeal,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      language == AppLanguage.en ? 'BN' : 'EN',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Single-Shot Debug Fail Switch Button
          IconButton(
            tooltip: strings.simulateErrorToggle,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  debugFailActive ? Icons.bug_report_rounded : Icons.bug_report_outlined,
                  color: debugFailActive ? Colors.redAccent : theme.hintColor,
                ),
                if (debugFailActive)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              final newFailState = !debugFailActive;
              ref.read(debugFailSwitchProvider.notifier).state = newFailState;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: newFailState ? Colors.red[800] : Colors.green[800],
                  content: Text(
                    newFailState
                        ? 'Single-Shot Debug Failure ON! Next load or save will fail & rollback.'
                        : 'Single-Shot Debug Failure OFF.',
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
