import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/notice.dart';

class NoticeLocalService {
  static const String _readNoticeIdsKey = 'notice_read_ids';
  static const String _pinnedNoticeIdsKey = 'notice_pinned_ids';
  static const String _cachedNoticesKey = 'cached_notices_json';

  Future<Set<String>> getReadNoticeIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_readNoticeIdsKey) ?? [];
    return list.toSet();
  }

  Future<void> markAsRead(String noticeId) async {
    final prefs = await SharedPreferences.getInstance();
    final set = (prefs.getStringList(_readNoticeIdsKey) ?? []).toSet();
    set.add(noticeId);
    await prefs.setStringList(_readNoticeIdsKey, set.toList());
  }

  Future<void> markAsUnread(String noticeId) async {
    final prefs = await SharedPreferences.getInstance();
    final set = (prefs.getStringList(_readNoticeIdsKey) ?? []).toSet();
    set.remove(noticeId);
    await prefs.setStringList(_readNoticeIdsKey, set.toList());
  }

  Future<void> saveReadStatusSet(Set<String> readIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readNoticeIdsKey, readIds.toList());
  }

  Future<Set<String>> getPinnedNoticeIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_pinnedNoticeIdsKey) ?? [];
    return list.toSet();
  }

  Future<void> togglePin(String noticeId) async {
    final prefs = await SharedPreferences.getInstance();
    final set = (prefs.getStringList(_pinnedNoticeIdsKey) ?? []).toSet();
    if (set.contains(noticeId)) {
      set.remove(noticeId);
    } else {
      set.add(noticeId);
    }
    await prefs.setStringList(_pinnedNoticeIdsKey, set.toList());
  }

  Future<void> cacheNotices(List<Notice> notices) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = notices.map((n) => n.toJson()).toList();
    await prefs.setString(_cachedNoticesKey, jsonEncode(jsonList));
  }

  Future<List<Notice>?> getCachedNotices() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_cachedNoticesKey);
    if (rawJson == null || rawJson.isEmpty) return null;

    try {
      final List decoded = jsonDecode(rawJson);
      return decoded.map((item) => Notice.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }
}
