import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class NoticeLocalService {
  static const String _readOverridesKey = 'notice_read_overrides_json';
  static const String _pinOverridesKey = 'notice_pin_overrides_json';

  Future<Map<String, bool>> getReadOverrides() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_readOverridesKey);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as bool));
    } catch (_) {
      return {};
    }
  }

  Future<void> setReadState(String noticeId, bool isRead) async {
    final prefs = await SharedPreferences.getInstance();
    final overrides = await getReadOverrides();
    overrides[noticeId] = isRead;
    await prefs.setString(_readOverridesKey, jsonEncode(overrides));
  }

  Future<void> setAllRead(Iterable<String> noticeIds) async {
    final prefs = await SharedPreferences.getInstance();
    final overrides = await getReadOverrides();
    for (final id in noticeIds) {
      overrides[id] = true;
    }
    await prefs.setString(_readOverridesKey, jsonEncode(overrides));
  }

  Future<Map<String, bool>> getPinOverrides() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_pinOverridesKey);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as bool));
    } catch (_) {
      return {};
    }
  }

  Future<void> setPinState(String noticeId, bool isPinned) async {
    final prefs = await SharedPreferences.getInstance();
    final overrides = await getPinOverrides();
    overrides[noticeId] = isPinned;
    await prefs.setString(_pinOverridesKey, jsonEncode(overrides));
  }
}
