import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notice_board/features/notices/data/dio_mock_adapter.dart';
import 'package:notice_board/features/notices/data/notice_local_service.dart';
import 'package:notice_board/features/notices/data/notice_repository.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_category.dart';
import 'package:notice_board/features/notices/presentation/providers/notice_providers.dart';
import 'package:notice_board/core/localization/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  });

  group('Notice Model & Category Tests', () {
    test('Notice JSON parsing & serialization works', () {
      final jsonMap = {
        'id': 'n_999',
        'category': 'classes',
        'title_en': 'Test Class Title',
        'title_bn': 'টেস্ট ক্লাস টাইটেল',
        'body_en': 'Test Class Body',
        'body_bn': 'টেস্ট ক্লাস বডি',
        'published_at': '2025-01-01T10:00:00.000',
        'is_read': false,
        'is_pinned': true,
        'author_en': 'Test Author',
        'author_bn': 'টেস্ট লেখক',
        'attachment_name': 'test.pdf',
        'attachment_url': 'https://example.com/test.pdf',
      };

      final notice = Notice.fromJson(jsonMap);
      expect(notice.id, 'n_999');
      expect(notice.category, NoticeCategory.classes);
      expect(notice.title(AppLanguage.en), 'Test Class Title');
      expect(notice.title(AppLanguage.bn), 'টেস্ট ক্লাস টাইটেল');
      expect(notice.body(AppLanguage.en), 'Test Class Body');
      expect(notice.body(AppLanguage.bn), 'টেস্ট ক্লাস বডি');
      expect(notice.isRead, false);
      expect(notice.isPinned, true);

      final exportedJson = notice.toJson();
      expect(exportedJson['id'], 'n_999');
      expect(exportedJson['category'], 'classes');
      expect(exportedJson['is_read'], false);
    });

    test('NoticeCategory labels and colors are defined', () {
      expect(NoticeCategory.classes.labelEn, 'Classes');
      expect(NoticeCategory.classes.labelBn, 'ক্লাস');
      expect(NoticeCategory.exams.labelEn, 'Exams');
      expect(NoticeCategory.exams.labelBn, 'পরীক্ষা');
    });
  });

  group('DioMockAdapter & NoticeRepository Tests', () {
    test('Repository fetches 12 mock notices from DioMockAdapter', () async {
      final mockAdapter = DioMockAdapter();
      mockAdapter.simulatedDelay = Duration.zero;
      final localService = NoticeLocalService();
      final repository = NoticeRepository(dioMockAdapter: mockAdapter, localService: localService);

      final notices = await repository.fetchNotices();
      expect(notices.length, 12);
    });

    test('Repository filters unread notices', () async {
      final mockAdapter = DioMockAdapter();
      mockAdapter.simulatedDelay = Duration.zero;
      final localService = NoticeLocalService();
      final repository = NoticeRepository(dioMockAdapter: mockAdapter, localService: localService);

      final unreadNotices = await repository.fetchNotices(unreadOnly: true);
      expect(unreadNotices.every((n) => !n.isRead), true);
    });

    test('LocalService persists read status across restart simulation', () async {
      final localService = NoticeLocalService();
      await localService.markAsRead('n_001');

      final readIds = await localService.getReadNoticeIds();
      expect(readIds.contains('n_001'), true);

      await localService.markAsUnread('n_001');
      final updatedIds = await localService.getReadNoticeIds();
      expect(updatedIds.contains('n_001'), false);
    });
  });

  group('NoticeListNotifier Optimistic Updates & Rollback Tests', () {
    test('Optimistic markAsRead updates state immediately', () async {
      final container = ProviderContainer();
      final mockAdapter = container.read(dioMockAdapterProvider);
      mockAdapter.simulatedDelay = Duration.zero;

      final notifier = container.read(noticeListProvider.notifier);
      await notifier.loadNotices();

      await notifier.markAsRead('n_001');

      final state = container.read(noticeListProvider);
      state.whenData((notices) {
        final notice001 = notices.firstWhere((n) => n.id == 'n_001');
        expect(notice001.isRead, true);
      });
    });

    test('Single-shot failure triggers rollback and rollback event', () async {
      final container = ProviderContainer();
      final mockAdapter = container.read(dioMockAdapterProvider);
      mockAdapter.simulatedDelay = Duration.zero;

      final notifier = container.read(noticeListProvider.notifier);
      await notifier.loadNotices();

      // Enable single-shot debug failure directly on repository
      container.read(noticeRepositoryProvider).triggerSingleShotFailure();

      // Try marking unread notice n_003 as read (should fail & rollback)
      await notifier.markAsRead('n_003');

      // Verify rollback event was emitted
      final rollbackEvent = container.read(rollbackEventStreamProvider);
      expect(rollbackEvent, isNotNull);
      expect(rollbackEvent?.noticeId, 'n_003');

      // Verify notice n_003 was rolled back to unread
      final state = container.read(noticeListProvider);
      state.whenData((notices) {
        final notice003 = notices.firstWhere((n) => n.id == 'n_003');
        expect(notice003.isRead, false);
      });
    });

    test('Mark all read optimistic update works', () async {
      final container = ProviderContainer();
      final mockAdapter = container.read(dioMockAdapterProvider);
      mockAdapter.simulatedDelay = Duration.zero;

      final notifier = container.read(noticeListProvider.notifier);
      await notifier.loadNotices();

      await notifier.markAllAsRead();

      final state = container.read(noticeListProvider);
      state.whenData((notices) {
        expect(notices.every((n) => n.isRead), true);
      });
    });
  });

  group('AppLocalizations & Strings Tests', () {
    test('English and Bangla formatted unread string', () {
      final enStrings = AppStrings(AppLanguage.en);
      final bnStrings = AppStrings(AppLanguage.bn);

      expect(enStrings.formatUnread(5), '5 unread');
      expect(bnStrings.formatUnread(5), '৫ টি অপঠিত');
    });

    test('Relative time formatting in EN and BN', () {
      final enStrings = AppStrings(AppLanguage.en);
      final bnStrings = AppStrings(AppLanguage.bn);

      final now = DateTime.now();
      final tenMinAgo = now.subtract(const Duration(minutes: 10));

      expect(enStrings.formatTime(tenMinAgo), '10m ago');
      expect(bnStrings.formatTime(tenMinAgo), '১০ মিনিট আগে');
    });
  });
}
