import '../domain/notice.dart';
import 'dio_mock_adapter.dart';
import 'notice_local_service.dart';

class NoticeRepository {
  final DioMockAdapter dioMockAdapter;
  final NoticeLocalService localService;

  NoticeRepository({
    required this.dioMockAdapter,
    required this.localService,
  });

  Future<List<Notice>> fetchNotices() async {
    final readIds = await localService.getReadNoticeIds();
    final pinnedIds = await localService.getPinnedNoticeIds();

    try {
      final response = await dioMockAdapter.dio.get('/api/v1/notices');
      if (response.statusCode == 200 && response.data != null) {
        final List rawList = response.data['data'] as List;
        final serverNotices = rawList.map((item) {
          final notice = Notice.fromJson(item as Map<String, dynamic>);
          return notice.copyWith(
            isRead: readIds.contains(notice.id) || notice.isRead,
            isPinned: pinnedIds.contains(notice.id) ? true : notice.isPinned,
          );
        }).toList();

        // Sort: Pinned first, then newest postedAt date
        serverNotices.sort((a, b) {
          if (a.isPinned != b.isPinned) {
            return a.isPinned ? -1 : 1;
          }
          return b.postedAt.compareTo(a.postedAt);
        });

        // Persist to local cache for offline usage
        await localService.cacheNotices(serverNotices);
        return serverNotices;
      }
      throw Exception('Unexpected server response format');
    } catch (e) {
      // Fallback to offline cache
      final cached = await localService.getCachedNotices();
      if (cached != null && cached.isNotEmpty) {
        final syncedCached = cached.map((notice) {
          return notice.copyWith(
            isRead: readIds.contains(notice.id) || notice.isRead,
            isPinned: pinnedIds.contains(notice.id) ? true : notice.isPinned,
          );
        }).toList();

        syncedCached.sort((a, b) {
          if (a.isPinned != b.isPinned) {
            return a.isPinned ? -1 : 1;
          }
          return b.postedAt.compareTo(a.postedAt);
        });

        return syncedCached;
      }
      rethrow;
    }
  }

  Future<void> markAsRead(String noticeId) async {
    await localService.markAsRead(noticeId);
  }

  Future<void> markAsUnread(String noticeId) async {
    await localService.markAsUnread(noticeId);
  }

  Future<void> togglePin(String noticeId) async {
    await localService.togglePin(noticeId);
  }

  void setSimulateError(bool value) {
    dioMockAdapter.shouldSimulateError = value;
  }
}
