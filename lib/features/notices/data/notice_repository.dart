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

  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    final readIds = await localService.getReadNoticeIds();
    final pinnedIds = await localService.getPinnedNoticeIds();

    try {
      final path = unreadOnly ? '/notices?filter=unread' : '/notices';
      final response = await dioMockAdapter.dio.get(path);

      if (response.statusCode == 200 && response.data != null) {
        final List rawList = response.data['notices'] as List;
        final serverNotices = rawList.map((item) {
          final notice = Notice.fromJson(item as Map<String, dynamic>);
          final isReadLocally = readIds.contains(notice.id);
          final isPinnedLocally = pinnedIds.contains(notice.id);
          return notice.copyWith(
            isRead: isReadLocally || notice.isRead,
            isPinned: isPinnedLocally || notice.isPinned,
          );
        }).toList();

        // Sort: Pinned first, then newest publishedAt
        serverNotices.sort((a, b) {
          if (a.isPinned != b.isPinned) {
            return a.isPinned ? -1 : 1;
          }
          return b.publishedAt.compareTo(a.publishedAt);
        });

        // Update local cache
        await localService.cacheNotices(serverNotices);
        return serverNotices;
      }
      throw Exception('Failed to parse notices from mock backend response');
    } catch (e) {
      // Offline fallback from SharedPreferences cache
      final cached = await localService.getCachedNotices();
      if (cached != null && cached.isNotEmpty) {
        var syncedCached = cached.map((notice) {
          final isReadLocally = readIds.contains(notice.id);
          final isPinnedLocally = pinnedIds.contains(notice.id);
          return notice.copyWith(
            isRead: isReadLocally || notice.isRead,
            isPinned: isPinnedLocally || notice.isPinned,
          );
        }).toList();

        if (unreadOnly) {
          syncedCached = syncedCached.where((n) => !n.isRead).toList();
        }

        syncedCached.sort((a, b) {
          if (a.isPinned != b.isPinned) {
            return a.isPinned ? -1 : 1;
          }
          return b.publishedAt.compareTo(a.publishedAt);
        });

        return syncedCached;
      }
      rethrow;
    }
  }

  Future<void> markAsRead(String noticeId) async {
    try {
      await dioMockAdapter.dio.post('/notices/$noticeId/read');
      await localService.markAsRead(noticeId);
    } catch (e) {
      // Re-throw to allow optimistic UI rollback handling
      rethrow;
    }
  }

  Future<void> markAsUnread(String noticeId) async {
    try {
      await dioMockAdapter.dio.post('/notices/$noticeId/unread');
      await localService.markAsUnread(noticeId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAllAsRead(List<String> allNoticeIds) async {
    try {
      await dioMockAdapter.dio.post('/notices/read-all');
      await localService.saveReadStatusSet(allNoticeIds.toSet());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> togglePin(String noticeId) async {
    await localService.togglePin(noticeId);
  }

  void triggerSingleShotFailure() {
    dioMockAdapter.shouldFailNextRequest = true;
  }
}
