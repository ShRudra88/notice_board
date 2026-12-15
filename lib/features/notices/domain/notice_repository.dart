import 'notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String noticeId);

  Future<void> markAsUnread(String noticeId);

  Future<void> markAllAsRead(List<String> allNoticeIds);

  Future<void> togglePin(String noticeId, {required bool isPinned});

  void triggerSingleShotFailure();
}
