import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/notice_data_providers.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import '../../domain/notice_filter.dart';

part 'notice_providers.freezed.dart';
part 'notice_providers.g.dart';

enum RollbackAction { markAsRead, markAsUnread, markAllAsRead }

@freezed
class RollbackEvent with _$RollbackEvent {
  const factory RollbackEvent({
    required String noticeId,
    required RollbackAction action,
    required int timestamp,
  }) = _RollbackEvent;
}

@Riverpod(keepAlive: true)
class DebugFailSwitch extends _$DebugFailSwitch {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void setEnabled(bool enabled) => state = enabled;

  bool consume() {
    if (!state) return false;
    state = false;
    return true;
  }
}

@Riverpod(keepAlive: true)
class NoticeFilter extends _$NoticeFilter {
  @override
  NoticeFilterState build() => const NoticeFilterState();

  void setFilterType(NoticeFilterType type) {
    ref.read(expandedNoticesProvider.notifier).clear();
    state = state.copyWith(filterType: type);
  }

  void setCategory(NoticeCategory category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void resetFilters() {
    ref.read(expandedNoticesProvider.notifier).clear();
    state = const NoticeFilterState();
  }
}

@Riverpod(keepAlive: true)
class ExpandedNotices extends _$ExpandedNotices {
  @override
  Set<String> build() => {};

  void toggle(String noticeId) {
    final next = Set<String>.from(state);
    if (!next.add(noticeId)) {
      next.remove(noticeId);
    }
    state = next;
  }

  void clear() {
    if (state.isNotEmpty) {
      state = {};
    }
  }
}

@Riverpod(keepAlive: true)
class RollbackEventNotifier extends _$RollbackEventNotifier {
  @override
  RollbackEvent? build() => null;

  void emit(RollbackEvent event) => state = event;

  void clear() => state = null;
}

@Riverpod(keepAlive: true)
class NoticeList extends _$NoticeList {
  final Map<String, int> _operationVersions = {};
  final Set<String> _inFlightActions = {};

  @override
  Future<List<Notice>> build() async {
    return _fetchFromRepository();
  }

  Future<List<Notice>> _fetchFromRepository() async {
    final repository = ref.read(noticeRepositoryProvider);
    if (ref.read(debugFailSwitchProvider.notifier).consume()) {
      repository.triggerSingleShotFailure();
    }
    return repository.fetchNotices();
  }

  Future<void> refresh() async {
    ref.read(expandedNoticesProvider.notifier).clear();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetchFromRepository);
  }

  /// Optimistically marks a notice as read with double-tap protection and rollback.
  Future<void> markAsRead(String noticeId, {bool isUndo = false}) async {
    final actionKey = '$noticeId:read';
    if (!isUndo && _inFlightActions.contains(actionKey)) return;

    final currentData = state.valueOrNull;
    if (currentData == null) return;

    final targetIndex = currentData.indexWhere((n) => n.id == noticeId);
    if (targetIndex == -1) return;

    final originalNotice = currentData[targetIndex];
    if (originalNotice.isRead) return;

    final version = (_operationVersions[noticeId] ?? 0) + 1;
    _operationVersions[noticeId] = version;
    _inFlightActions.add(actionKey);

    final optimisticList = List<Notice>.from(currentData);
    optimisticList[targetIndex] = originalNotice.copyWith(isRead: true);
    state = AsyncValue.data(optimisticList);

    final repository = ref.read(noticeRepositoryProvider);
    if (ref.read(debugFailSwitchProvider.notifier).consume()) {
      repository.triggerSingleShotFailure();
    }

    try {
      await repository.markAsRead(noticeId);
    } catch (_) {
      if (_operationVersions[noticeId] != version) return;

      final rollbackList =
          List<Notice>.from(state.valueOrNull ?? optimisticList);
      final rollIndex = rollbackList.indexWhere((n) => n.id == noticeId);
      if (rollIndex != -1) {
        rollbackList[rollIndex] =
            rollbackList[rollIndex].copyWith(isRead: false);
        state = AsyncValue.data(rollbackList);
      }

      ref.read(rollbackEventNotifierProvider.notifier).emit(
            RollbackEvent(
              noticeId: noticeId,
              action: RollbackAction.markAsRead,
              timestamp: DateTime.now().microsecondsSinceEpoch,
            ),
          );
    } finally {
      if (_operationVersions[noticeId] == version) {
        _inFlightActions.remove(actionKey);
      }
    }
  }

  /// Optimistically marks a notice as unread with double-tap protection and rollback.
  Future<void> markAsUnread(String noticeId, {bool isUndo = false}) async {
    final actionKey = '$noticeId:unread';
    if (!isUndo && _inFlightActions.contains(actionKey)) return;

    final currentData = state.valueOrNull;
    if (currentData == null) return;

    final targetIndex = currentData.indexWhere((n) => n.id == noticeId);
    if (targetIndex == -1) return;

    final originalNotice = currentData[targetIndex];
    if (!originalNotice.isRead) return;

    final version = (_operationVersions[noticeId] ?? 0) + 1;
    _operationVersions[noticeId] = version;
    _inFlightActions.add(actionKey);

    final optimisticList = List<Notice>.from(currentData);
    optimisticList[targetIndex] = originalNotice.copyWith(isRead: false);
    state = AsyncValue.data(optimisticList);

    final repository = ref.read(noticeRepositoryProvider);
    if (ref.read(debugFailSwitchProvider.notifier).consume()) {
      repository.triggerSingleShotFailure();
    }

    try {
      await repository.markAsUnread(noticeId);
    } catch (_) {
      if (_operationVersions[noticeId] != version) return;

      final rollbackList =
          List<Notice>.from(state.valueOrNull ?? optimisticList);
      final rollIndex = rollbackList.indexWhere((n) => n.id == noticeId);
      if (rollIndex != -1) {
        rollbackList[rollIndex] =
            rollbackList[rollIndex].copyWith(isRead: true);
        state = AsyncValue.data(rollbackList);
      }

      ref.read(rollbackEventNotifierProvider.notifier).emit(
            RollbackEvent(
              noticeId: noticeId,
              action: RollbackAction.markAsUnread,
              timestamp: DateTime.now().microsecondsSinceEpoch,
            ),
          );
    } finally {
      if (_operationVersions[noticeId] == version) {
        _inFlightActions.remove(actionKey);
      }
    }
  }

  /// Optimistically marks all notices as read with double-tap protection and rollback.
  Future<void> markAllAsRead() async {
    const actionKey = 'ALL';
    if (_inFlightActions.contains(actionKey)) return;

    final currentData = state.valueOrNull;
    if (currentData == null || currentData.isEmpty) return;

    final hasUnread = currentData.any((n) => !n.isRead);
    if (!hasUnread) return;

    _inFlightActions.add(actionKey);
    final originalList = List<Notice>.from(currentData);

    final optimisticList =
        currentData.map((n) => n.copyWith(isRead: true)).toList();
    state = AsyncValue.data(optimisticList);

    final repository = ref.read(noticeRepositoryProvider);
    if (ref.read(debugFailSwitchProvider.notifier).consume()) {
      repository.triggerSingleShotFailure();
    }

    try {
      final allIds = currentData.map((n) => n.id).toList();
      await repository.markAllAsRead(allIds);
    } catch (_) {
      state = AsyncValue.data(originalList);

      ref.read(rollbackEventNotifierProvider.notifier).emit(
            RollbackEvent(
              noticeId: 'ALL',
              action: RollbackAction.markAllAsRead,
              timestamp: DateTime.now().microsecondsSinceEpoch,
            ),
          );
    } finally {
      _inFlightActions.remove(actionKey);
    }
  }

  Future<void> togglePin(String noticeId) async {
    final currentData = state.valueOrNull;
    if (currentData == null) return;

    var newPinnedState = false;
    final updated = currentData.map((n) {
      if (n.id == noticeId) {
        newPinnedState = !n.isPinned;
        return n.copyWith(isPinned: newPinnedState);
      }
      return n;
    }).toList();

    updated.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.publishedAt.compareTo(a.publishedAt);
    });

    state = AsyncValue.data(updated);
    await ref
        .read(noticeRepositoryProvider)
        .togglePin(noticeId, isPinned: newPinnedState);
  }
}

@riverpod
AsyncValue<List<Notice>> filteredNotices(Ref ref) {
  final noticesAsync = ref.watch(noticeListProvider);
  final filter = ref.watch(noticeFilterProvider);
  final expandedIds = ref.watch(expandedNoticesProvider);

  return noticesAsync.whenData((notices) {
    return notices.where((notice) {
      // Keep currently expanded notices visible in the Unread filter while being read.
      if (filter.isUnreadOnly &&
          notice.isRead &&
          !expandedIds.contains(notice.id)) {
        return false;
      }

      if (filter.selectedCategory != NoticeCategory.all &&
          notice.category != filter.selectedCategory) {
        return false;
      }

      if (filter.searchQuery.trim().isNotEmpty) {
        final query = filter.searchQuery.toLowerCase().trim();
        final matches = notice.titleEn.toLowerCase().contains(query) ||
            notice.titleBn.toLowerCase().contains(query) ||
            notice.bodyEn.toLowerCase().contains(query) ||
            notice.bodyBn.toLowerCase().contains(query) ||
            notice.authorEn.toLowerCase().contains(query) ||
            notice.authorBn.toLowerCase().contains(query);
        if (!matches) return false;
      }

      return true;
    }).toList();
  });
}

@riverpod
int unreadCount(Ref ref) {
  final noticesAsync = ref.watch(noticeListProvider);
  return noticesAsync.maybeWhen(
    data: (notices) => notices.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
}

@riverpod
int totalCount(Ref ref) {
  final noticesAsync = ref.watch(noticeListProvider);
  return noticesAsync.maybeWhen(
    data: (notices) => notices.length,
    orElse: () => 0,
  );
}
