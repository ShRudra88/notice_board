import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/localization/locale_formatter.dart';
import 'package:notice_board/features/notices/data/dio_mock_adapter.dart';
import 'package:notice_board/features/notices/data/notice_data_providers.dart';
import 'package:notice_board/features/notices/data/notice_local_service.dart';
import 'package:notice_board/features/notices/data/notice_repository.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_category.dart';
import 'package:notice_board/features/notices/domain/notice_filter.dart';
import 'package:notice_board/features/notices/presentation/providers/notice_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  });

  group('Freezed Notice Model & Category Tests', () {
    test('parses both time-only (HH:mm:ss) and ISO-8601 published_at', () {
      final timeOnlyNotice = Notice.fromJson({
        'id': 'n_001',
        'category': 'classes',
        'title_en': 'Class rescheduled',
        'title_bn': 'ক্লাসের সময় পরিবর্তন',
        'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
        'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
        'published_at': '09:45:00',
        'is_read': false,
      });

      expect(timeOnlyNotice.id, 'n_001');
      expect(timeOnlyNotice.category, NoticeCategory.classes);
      expect(timeOnlyNotice.publishedAt.hour, 9);
      expect(timeOnlyNotice.publishedAt.minute, 45);
      expect(timeOnlyNotice.localizedTitle('en'), 'Class rescheduled');
      expect(timeOnlyNotice.localizedTitle('bn'), 'ক্লাসের সময় পরিবর্তন');
      expect(timeOnlyNotice.isRead, false);

      final isoNotice = Notice.fromJson({
        'id': 'n_999',
        'category': 'exams',
        'title_en': 'Exam',
        'title_bn': 'পরীক্ষা',
        'body_en': 'Body EN',
        'body_bn': 'Body BN',
        'published_at': '2026-12-15T10:30:00.000',
        'is_read': true,
        'attachment_name': 'routine.pdf',
      });

      expect(isoNotice.publishedAt.year, 2026);
      expect(isoNotice.hasAttachment, true);
      expect(isoNotice.copyWith(isRead: false).isRead, false);
      expect(isoNotice.toJson()['is_read'], true);
    });
  });

  group('DioMockAdapter & NoticeRepositoryImpl Tests', () {
    test('loads 12 mock notices from assets/mock/notices.json', () async {
      final adapter = DioMockAdapter()..simulatedDelay = Duration.zero;
      final repository = NoticeRepositoryImpl(
        dioMockAdapter: adapter,
        localService: NoticeLocalService(),
      );

      final notices = await repository.fetchNotices();
      expect(notices.length, 12);
    });

    test('GET /notices?filter=unread returns only unread notices', () async {
      final adapter = DioMockAdapter()..simulatedDelay = Duration.zero;
      final repository = NoticeRepositoryImpl(
        dioMockAdapter: adapter,
        localService: NoticeLocalService(),
      );

      final unread = await repository.fetchNotices(unreadOnly: true);
      expect(unread.isNotEmpty, true);
      expect(unread.every((n) => !n.isRead), true);
    });

    test('persists both read and unread overrides across restart', () async {
      final localService = NoticeLocalService();

      // Session 1: mark n_001 read and n_002 (initially read) unread
      final adapter1 = DioMockAdapter()..simulatedDelay = Duration.zero;
      final repo1 = NoticeRepositoryImpl(
        dioMockAdapter: adapter1,
        localService: localService,
      );
      await repo1.fetchNotices();
      await repo1.markAsRead('n_001');
      await repo1.markAsUnread('n_002');

      // Session 2 (simulated restart with fresh DioMockAdapter)
      final adapter2 = DioMockAdapter()..simulatedDelay = Duration.zero;
      final repo2 = NoticeRepositoryImpl(
        dioMockAdapter: adapter2,
        localService: localService,
      );
      final notices = await repo2.fetchNotices();
      expect(notices.firstWhere((n) => n.id == 'n_001').isRead, true);
      expect(notices.firstWhere((n) => n.id == 'n_002').isRead, false);

      final unreadOnly = await repo2.fetchNotices(unreadOnly: true);
      expect(unreadOnly.any((n) => n.id == 'n_001'), false);
      expect(unreadOnly.any((n) => n.id == 'n_002'), true);
    });
  });

  group('Riverpod Codegen NoticeList & Filter Tests', () {
    ProviderContainer createContainer({
      Duration delay = Duration.zero,
    }) {
      return ProviderContainer(
        overrides: [
          dioMockAdapterProvider.overrideWith((ref) {
            return DioMockAdapter()..simulatedDelay = delay;
          }),
        ],
      );
    }

    test('optimistic markAsRead updates state and unread count immediately',
        () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container.read(noticeListProvider.future);
      final initialUnread = container.read(unreadCountProvider);

      await container.read(noticeListProvider.notifier).markAsRead('n_001');

      final notices = container.read(noticeListProvider).requireValue;
      expect(notices.firstWhere((n) => n.id == 'n_001').isRead, true);
      expect(container.read(unreadCountProvider), initialUnread - 1);
    });

    test('single-shot debug failure rolls back markAsRead and emits event',
        () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container.read(noticeListProvider.future);
      container.read(debugFailSwitchProvider.notifier).setEnabled(true);

      await container.read(noticeListProvider.notifier).markAsRead('n_003');

      final event = container.read(rollbackEventNotifierProvider);
      expect(event, isNotNull);
      expect(event!.noticeId, 'n_003');
      expect(event.action, RollbackAction.markAsRead);

      final notices = container.read(noticeListProvider).requireValue;
      expect(notices.firstWhere((n) => n.id == 'n_003').isRead, false);
      expect(container.read(debugFailSwitchProvider), false);
    });

    test('single-shot debug failure rolls back markAllAsRead', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container.read(noticeListProvider.future);
      final beforeUnread = container.read(unreadCountProvider);

      container.read(debugFailSwitchProvider.notifier).setEnabled(true);
      await container.read(noticeListProvider.notifier).markAllAsRead();

      expect(container.read(unreadCountProvider), beforeUnread);
      final event = container.read(rollbackEventNotifierProvider);
      expect(event?.action, RollbackAction.markAllAsRead);
    });

    test('single-shot debug failure on refresh transitions to AsyncError',
        () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container.read(noticeListProvider.future);

      container.read(debugFailSwitchProvider.notifier).setEnabled(true);
      await container.read(noticeListProvider.notifier).refresh();

      expect(container.read(noticeListProvider).hasError, true);
      expect(container.read(debugFailSwitchProvider), false);
    });

    test('swipe undo works even while markAsRead is still in flight', () async {
      final container = createContainer(
        delay: const Duration(milliseconds: 120),
      );
      addTearDown(container.dispose);

      await container.read(noticeListProvider.future);
      final notifier = container.read(noticeListProvider.notifier);

      // Start markAsRead (in-flight for 120ms)
      final readFuture = notifier.markAsRead('n_001');
      expect(
        container
            .read(noticeListProvider)
            .requireValue
            .firstWhere((n) => n.id == 'n_001')
            .isRead,
        true,
      );

      // Tap Undo immediately while markAsRead is still pending
      final undoFuture = notifier.markAsUnread('n_001', isUndo: true);
      expect(
        container
            .read(noticeListProvider)
            .requireValue
            .firstWhere((n) => n.id == 'n_001')
            .isRead,
        false,
      );

      await Future.wait([readFuture, undoFuture]);

      expect(
        container
            .read(noticeListProvider)
            .requireValue
            .firstWhere((n) => n.id == 'n_001')
            .isRead,
        false,
      );
    });

    test('expanded notice remains visible in Unread filter until collapsed',
        () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container.read(noticeListProvider.future);
      container
          .read(noticeFilterProvider.notifier)
          .setFilterType(NoticeFilterType.unread);

      // Tap n_001: expand + mark read
      container.read(expandedNoticesProvider.notifier).toggle('n_001');
      await container.read(noticeListProvider.notifier).markAsRead('n_001');

      final visibleWhileExpanded =
          container.read(filteredNoticesProvider).requireValue;
      expect(visibleWhileExpanded.any((n) => n.id == 'n_001'), true);

      // Collapse n_001: now leaves Unread list
      container.read(expandedNoticesProvider.notifier).toggle('n_001');
      final visibleAfterCollapse =
          container.read(filteredNoticesProvider).requireValue;
      expect(visibleAfterCollapse.any((n) => n.id == 'n_001'), false);
    });
  });

  group('LocaleFormatter Tests', () {
    test('formats English and Bangla numerals accurately', () {
      expect(LocaleFormatter.formatNumber(12, 'en'), '12');
      expect(LocaleFormatter.formatNumber(12, 'bn'), '১২');
      expect(LocaleFormatter.formatNumber(0, 'bn'), '০');
    });
  });
}
