import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dio_mock_adapter.dart';
import '../../data/notice_local_service.dart';
import '../../data/notice_repository.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import '../../domain/notice_filter.dart';

// Dependencies Providers
final dioMockAdapterProvider = Provider<DioMockAdapter>((ref) => DioMockAdapter());
final noticeLocalServiceProvider = Provider<NoticeLocalService>((ref) => NoticeLocalService());

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  final adapter = ref.watch(dioMockAdapterProvider);
  final local = ref.watch(noticeLocalServiceProvider);
  return NoticeRepository(dioMockAdapter: adapter, localService: local);
});

// Single-Shot Debug Fail Switch Provider
final debugFailSwitchProvider = StateProvider<bool>((ref) => false);

// Filter State Provider
class NoticeFilterNotifier extends StateNotifier<NoticeFilterState> {
  NoticeFilterNotifier() : super(const NoticeFilterState());

  void setFilterType(NoticeFilterType type) {
    state = state.copyWith(filterType: type);
  }

  void setCategory(NoticeCategory category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void resetFilters() {
    state = const NoticeFilterState();
  }
}

final filterStateProvider = StateNotifierProvider<NoticeFilterNotifier, NoticeFilterState>((ref) {
  return NoticeFilterNotifier();
});

// Rollback Event Notification Class
class RollbackEvent {
  final String message;
  final String noticeId;
  final bool intendedReadState;

  RollbackEvent({
    required this.message,
    required this.noticeId,
    required this.intendedReadState,
  });
}

final rollbackEventStreamProvider = StateProvider<RollbackEvent?>((ref) => null);

// Notices List State Notifier
class NoticeListNotifier extends StateNotifier<AsyncValue<List<Notice>>> {
  final NoticeRepository _repository;
  final Ref _ref;

  // Double-tap protection set
  final Set<String> _inProgressOperations = {};

  NoticeListNotifier(this._repository, this._ref) : super(const AsyncValue.loading()) {
    loadNotices();
  }

  Future<void> loadNotices({bool isRefresh = false}) async {
    if (!isRefresh && state is AsyncData) {
      // Keep displaying existing data if background fetching
    } else {
      state = const AsyncValue.loading();
    }

    try {
      final filter = _ref.read(filterStateProvider);
      final notices = await _repository.fetchNotices(unreadOnly: filter.isUnreadOnly);
      state = AsyncValue.data(notices);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Optimistically mark a notice as read with double-tap protection and rollback handling
  Future<void> markAsRead(String noticeId) async {
    if (_inProgressOperations.contains(noticeId)) return; // Double-tap protection

    final currentData = state.value;
    if (currentData == null) return;

    final targetIndex = currentData.indexWhere((n) => n.id == noticeId);
    if (targetIndex == -1) return;

    final originalNotice = currentData[targetIndex];
    if (originalNotice.isRead) return; // Already read

    _inProgressOperations.add(noticeId);

    // 1. Optimistic UI update
    final optimisticList = List<Notice>.from(currentData);
    optimisticList[targetIndex] = originalNotice.copyWith(isRead: true);
    state = AsyncValue.data(optimisticList);

    // Check if debug fail switch is on
    final shouldFail = _ref.read(debugFailSwitchProvider);
    if (shouldFail) {
      _repository.triggerSingleShotFailure();
      _ref.read(debugFailSwitchProvider.notifier).state = false; // single-shot
    }

    try {
      // 2. Perform mock API call
      await _repository.markAsRead(noticeId);
    } catch (e) {
      // 3. Rollback on failure
      final rollbackList = List<Notice>.from(state.value ?? optimisticList);
      final rollIndex = rollbackList.indexWhere((n) => n.id == noticeId);
      if (rollIndex != -1) {
        rollbackList[rollIndex] = originalNotice;
        state = AsyncValue.data(rollbackList);
      }

      // Notify UI screen via rollback stream for Snackbar + Retry
      _ref.read(rollbackEventStreamProvider.notifier).state = RollbackEvent(
        message: 'Failed to update notice status. Restored unread state.',
        noticeId: noticeId,
        intendedReadState: true,
      );
    } finally {
      _inProgressOperations.remove(noticeId);
    }
  }

  /// Optimistically mark a notice as unread with double-tap protection and rollback
  Future<void> markAsUnread(String noticeId) async {
    if (_inProgressOperations.contains(noticeId)) return; // Double-tap protection

    final currentData = state.value;
    if (currentData == null) return;

    final targetIndex = currentData.indexWhere((n) => n.id == noticeId);
    if (targetIndex == -1) return;

    final originalNotice = currentData[targetIndex];
    if (!originalNotice.isRead) return;

    _inProgressOperations.add(noticeId);

    // 1. Optimistic UI update
    final optimisticList = List<Notice>.from(currentData);
    optimisticList[targetIndex] = originalNotice.copyWith(isRead: false);
    state = AsyncValue.data(optimisticList);

    // Check debug fail switch
    final shouldFail = _ref.read(debugFailSwitchProvider);
    if (shouldFail) {
      _repository.triggerSingleShotFailure();
      _ref.read(debugFailSwitchProvider.notifier).state = false;
    }

    try {
      // 2. Perform mock API call
      await _repository.markAsUnread(noticeId);
    } catch (e) {
      // 3. Rollback on failure
      final rollbackList = List<Notice>.from(state.value ?? optimisticList);
      final rollIndex = rollbackList.indexWhere((n) => n.id == noticeId);
      if (rollIndex != -1) {
        rollbackList[rollIndex] = originalNotice;
        state = AsyncValue.data(rollbackList);
      }

      _ref.read(rollbackEventStreamProvider.notifier).state = RollbackEvent(
        message: 'Failed to mark as unread. Restored previous state.',
        noticeId: noticeId,
        intendedReadState: false,
      );
    } finally {
      _inProgressOperations.remove(noticeId);
    }
  }

  /// Optimistically mark all notices as read with rollback on failure
  Future<void> markAllAsRead() async {
    final currentData = state.value;
    if (currentData == null || currentData.isEmpty) return;

    final originalList = List<Notice>.from(currentData);
    final unreadIds = currentData.where((n) => !n.isRead).map((n) => n.id).toList();
    if (unreadIds.isEmpty) return;

    // 1. Optimistic UI update
    final optimisticList = currentData.map((n) => n.copyWith(isRead: true)).toList();
    state = AsyncValue.data(optimisticList);

    // Check debug fail switch
    final shouldFail = _ref.read(debugFailSwitchProvider);
    if (shouldFail) {
      _repository.triggerSingleShotFailure();
      _ref.read(debugFailSwitchProvider.notifier).state = false;
    }

    try {
      final allIds = currentData.map((n) => n.id).toList();
      await _repository.markAllAsRead(allIds);
    } catch (e) {
      // Rollback on failure
      state = AsyncValue.data(originalList);

      _ref.read(rollbackEventStreamProvider.notifier).state = RollbackEvent(
        message: 'Failed to mark all notices as read. Changes reverted.',
        noticeId: 'ALL',
        intendedReadState: true,
      );
    }
  }

  /// Toggle pin status
  Future<void> togglePin(String noticeId) async {
    final currentData = state.value;
    if (currentData == null) return;

    final updated = currentData.map((n) {
      if (n.id == noticeId) {
        return n.copyWith(isPinned: !n.isPinned);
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
    await _repository.togglePin(noticeId);
  }
}

final noticeListProvider = StateNotifierProvider<NoticeListNotifier, AsyncValue<List<Notice>>>((ref) {
  final repo = ref.watch(noticeRepositoryProvider);
  return NoticeListNotifier(repo, ref);
});

// Filtered Notices Provider
final filteredNoticesProvider = Provider<AsyncValue<List<Notice>>>((ref) {
  final noticesAsync = ref.watch(noticeListProvider);
  final filter = ref.watch(filterStateProvider);

  return noticesAsync.whenData((notices) {
    return notices.where((notice) {
      // Filter Type: Unread only
      if (filter.isUnreadOnly && notice.isRead) {
        return false;
      }
      // Category filter
      if (filter.selectedCategory != NoticeCategory.all && notice.category != filter.selectedCategory) {
        return false;
      }
      // Search query filter (matches English or Bangla title/body)
      if (filter.searchQuery.trim().isNotEmpty) {
        final query = filter.searchQuery.toLowerCase().trim();
        final matchesTitleEn = notice.titleEn.toLowerCase().contains(query);
        final matchesTitleBn = notice.titleBn.toLowerCase().contains(query);
        final matchesBodyEn = notice.bodyEn.toLowerCase().contains(query);
        final matchesBodyBn = notice.bodyBn.toLowerCase().contains(query);
        final matchesAuthorEn = notice.authorEn.toLowerCase().contains(query);
        final matchesAuthorBn = notice.authorBn.toLowerCase().contains(query);

        if (!matchesTitleEn &&
            !matchesTitleBn &&
            !matchesBodyEn &&
            !matchesBodyBn &&
            !matchesAuthorEn &&
            !matchesAuthorBn) {
          return false;
        }
      }
      return true;
    }).toList();
  });
});

// Stats Providers
final unreadCountProvider = Provider<int>((ref) {
  final noticesAsync = ref.watch(noticeListProvider);
  return noticesAsync.maybeWhen(
    data: (notices) => notices.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
});

final totalCountProvider = Provider<int>((ref) {
  final noticesAsync = ref.watch(noticeListProvider);
  return noticesAsync.maybeWhen(
    data: (notices) => notices.length,
    orElse: () => 0,
  );
});
