// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$filteredNoticesHash() => r'cad55be18bd97cd7bcc31fe648db36b6503b3901';

/// See also [filteredNotices].
@ProviderFor(filteredNotices)
final filteredNoticesProvider =
    AutoDisposeProvider<AsyncValue<List<Notice>>>.internal(
  filteredNotices,
  name: r'filteredNoticesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$filteredNoticesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FilteredNoticesRef = AutoDisposeProviderRef<AsyncValue<List<Notice>>>;
String _$unreadCountHash() => r'5401652cd6212309f0163ebbedacdfd0ee3ee416';

/// See also [unreadCount].
@ProviderFor(unreadCount)
final unreadCountProvider = AutoDisposeProvider<int>.internal(
  unreadCount,
  name: r'unreadCountProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$unreadCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UnreadCountRef = AutoDisposeProviderRef<int>;
String _$totalCountHash() => r'5c00618cec6c31d7e8646c2c862918e6c94b2a8e';

/// See also [totalCount].
@ProviderFor(totalCount)
final totalCountProvider = AutoDisposeProvider<int>.internal(
  totalCount,
  name: r'totalCountProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$totalCountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TotalCountRef = AutoDisposeProviderRef<int>;
String _$debugFailSwitchHash() => r'd18af11fccaf2e4727f2c9bcd44edf0df3a95bce';

/// See also [DebugFailSwitch].
@ProviderFor(DebugFailSwitch)
final debugFailSwitchProvider =
    NotifierProvider<DebugFailSwitch, bool>.internal(
  DebugFailSwitch.new,
  name: r'debugFailSwitchProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$debugFailSwitchHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DebugFailSwitch = Notifier<bool>;
String _$noticeFilterHash() => r'82e8ec7b5b4295923b0300413e749cce777aa540';

/// See also [NoticeFilter].
@ProviderFor(NoticeFilter)
final noticeFilterProvider =
    NotifierProvider<NoticeFilter, NoticeFilterState>.internal(
  NoticeFilter.new,
  name: r'noticeFilterProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$noticeFilterHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$NoticeFilter = Notifier<NoticeFilterState>;
String _$expandedNoticesHash() => r'ca81b4ab19a4d384cfc111c6bb9f6254325f85cd';

/// See also [ExpandedNotices].
@ProviderFor(ExpandedNotices)
final expandedNoticesProvider =
    NotifierProvider<ExpandedNotices, Set<String>>.internal(
  ExpandedNotices.new,
  name: r'expandedNoticesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$expandedNoticesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ExpandedNotices = Notifier<Set<String>>;
String _$rollbackEventNotifierHash() =>
    r'4c3b08ab655cdc673d044f12af54c1d1a28fbe19';

/// See also [RollbackEventNotifier].
@ProviderFor(RollbackEventNotifier)
final rollbackEventNotifierProvider =
    NotifierProvider<RollbackEventNotifier, RollbackEvent?>.internal(
  RollbackEventNotifier.new,
  name: r'rollbackEventNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$rollbackEventNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RollbackEventNotifier = Notifier<RollbackEvent?>;
String _$noticeListHash() => r'4b1651f486293d640e951154a845704bad35c738';

/// See also [NoticeList].
@ProviderFor(NoticeList)
final noticeListProvider =
    AsyncNotifierProvider<NoticeList, List<Notice>>.internal(
  NoticeList.new,
  name: r'noticeListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$noticeListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$NoticeList = AsyncNotifier<List<Notice>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
