import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'dio_mock_adapter.dart';
import 'notice_local_service.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  final DioMockAdapter dioMockAdapter;
  final NoticeLocalService localService;

  bool _isHydrated = false;

  NoticeRepositoryImpl({
    required this.dioMockAdapter,
    required this.localService,
  });

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    final readOverrides = await localService.getReadOverrides();
    final pinOverrides = await localService.getPinOverrides();

    if (!_isHydrated) {
      await dioMockAdapter.hydrateReadOverrides(readOverrides);
      _isHydrated = true;
    }

    final path = unreadOnly ? '/notices?filter=unread' : '/notices';
    final response = await dioMockAdapter.dio.get(path);

    if (response.statusCode == 200 && response.data != null) {
      final rawList = (response.data['notices'] as List<dynamic>? ?? []);
      var notices = rawList.map((item) {
        final notice = Notice.fromJson(item as Map<String, dynamic>);
        return notice.copyWith(
          isRead: readOverrides[notice.id] ?? notice.isRead,
          isPinned: pinOverrides[notice.id] ?? notice.isPinned,
        );
      }).toList();

      if (unreadOnly) {
        notices = notices.where((n) => !n.isRead).toList();
      }

      notices.sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        return b.publishedAt.compareTo(a.publishedAt);
      });

      return notices;
    }

    throw Exception('Failed to load notices');
  }

  @override
  Future<void> markAsRead(String noticeId) async {
    await dioMockAdapter.dio.post('/notices/$noticeId/read');
    await localService.setReadState(noticeId, true);
  }

  @override
  Future<void> markAsUnread(String noticeId) async {
    await dioMockAdapter.dio.post('/notices/$noticeId/unread');
    await localService.setReadState(noticeId, false);
  }

  @override
  Future<void> markAllAsRead(List<String> allNoticeIds) async {
    await dioMockAdapter.dio.post('/notices/read-all');
    await localService.setAllRead(allNoticeIds);
  }

  @override
  Future<void> togglePin(String noticeId, {required bool isPinned}) async {
    await localService.setPinState(noticeId, isPinned);
  }

  @override
  void triggerSingleShotFailure() {
    dioMockAdapter.shouldFailNextRequest = true;
  }
}
