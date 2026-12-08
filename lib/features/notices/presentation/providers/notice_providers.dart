import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/dio_mock_adapter.dart';
import '../../data/notice_local_service.dart';
import '../../data/notice_repository.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import '../../domain/notice_filter.dart';

// Dependencies
final dioMockAdapterProvider = Provider<DioMockAdapter>((ref) => DioMockAdapter());
final noticeLocalServiceProvider = Provider<NoticeLocalService>((ref) => NoticeLocalService());

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  final adapter = ref.watch(dioMockAdapterProvider);
  final local = ref.watch(noticeLocalServiceProvider);
  return NoticeRepository(dioMockAdapter: adapter, localService: local);
});

// Network Simulation Error Toggle Provider
final simulateErrorProvider = StateProvider<bool>((ref) => false);

// Filter State Provider
class NoticeFilterNotifier extends StateNotifier<NoticeFilterState> {
  NoticeFilterNotifier() : super(const NoticeFilterState());

  void setCategory(NoticeCategory category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleUnreadOnly() {
    state = state.copyWith(showUnreadOnly: !state.showUnreadOnly);
  }

  void resetFilters() {
    state = const NoticeFilterState();
  }
}

final filterStateProvider = StateNotifierProvider<NoticeFilterNotifier, NoticeFilterState>((ref) {
  return NoticeFilterNotifier();
});

// Notices State Notifier
class NoticeListNotifier extends StateNotifier<AsyncValue<List<Notice>>> {
  final NoticeRepository _repository;

  NoticeListNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadNotices();
  }

  Future<void> loadNotices({bool isRefresh = false}) async {
    if (!isRefresh && state is AsyncData) {
      // Keep showing existing data while reloading if not explicit refresh
    } else {
      state = const AsyncValue.loading();
    }

    try {
      final notices = await _repository.fetchNotices();
      state = AsyncValue.data(notices);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> markAsRead(String noticeId) async {
    state.whenData((notices) async {
      final updated = notices.map((n) {
        if (n.id == noticeId && !n.isRead) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();
      state = AsyncValue.data(updated);

      await _repository.markAsRead(noticeId);
    });
  }

  Future<void> markAsUnread(String noticeId) async {
    state.whenData((notices) async {
      final updated = notices.map((n) {
        if (n.id == noticeId && n.isRead) {
          return n.copyWith(isRead: false);
        }
        return n;
      }).toList();
      state = AsyncValue.data(updated);

      await _repository.markAsUnread(noticeId);
    });
  }

  Future<void> togglePin(String noticeId) async {
    state.whenData((notices) async {
      final updated = notices.map((n) {
        if (n.id == noticeId) {
          return n.copyWith(isPinned: !n.isPinned);
        }
        return n;
      }).toList();

      // Sort again so pinned remain on top
      updated.sort((a, b) {
        if (a.isPinned != b.isPinned) {
          return a.isPinned ? -1 : 1;
        }
        return b.postedAt.compareTo(a.postedAt);
      });

      state = AsyncValue.data(updated);

      await _repository.togglePin(noticeId);
    });
  }
}

final noticeListProvider = StateNotifierProvider<NoticeListNotifier, AsyncValue<List<Notice>>>((ref) {
  final repo = ref.watch(noticeRepositoryProvider);
  return NoticeListNotifier(repo);
});

// Computed / Filtered Notices Provider
final filteredNoticesProvider = Provider<AsyncValue<List<Notice>>>((ref) {
  final noticesAsync = ref.watch(noticeListProvider);
  final filter = ref.watch(filterStateProvider);

  return noticesAsync.whenData((notices) {
    return notices.where((notice) {
      // Category filter
      if (filter.selectedCategory != NoticeCategory.all && notice.category != filter.selectedCategory) {
        return false;
      }
      // Unread only filter
      if (filter.showUnreadOnly && notice.isRead) {
        return false;
      }
      // Search query filter (matches English or Bangla title/content)
      if (filter.searchQuery.trim().isNotEmpty) {
        final query = filter.searchQuery.toLowerCase().trim();
        final matchesTitleEn = notice.titleEn.toLowerCase().contains(query);
        final matchesTitleBn = notice.titleBn.toLowerCase().contains(query);
        final matchesContentEn = notice.contentEn.toLowerCase().contains(query);
        final matchesContentBn = notice.contentBn.toLowerCase().contains(query);
        final matchesAuthorEn = notice.authorEn.toLowerCase().contains(query);
        final matchesAuthorBn = notice.authorBn.toLowerCase().contains(query);

        if (!matchesTitleEn &&
            !matchesTitleBn &&
            !matchesContentEn &&
            !matchesContentBn &&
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
