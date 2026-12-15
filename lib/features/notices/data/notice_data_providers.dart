import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/notice_repository.dart';
import 'dio_mock_adapter.dart';
import 'notice_local_service.dart';
import 'notice_repository.dart';

part 'notice_data_providers.g.dart';

@Riverpod(keepAlive: true)
DioMockAdapter dioMockAdapter(Ref ref) {
  return DioMockAdapter();
}

@Riverpod(keepAlive: true)
NoticeLocalService noticeLocalService(Ref ref) {
  return NoticeLocalService();
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  final adapter = ref.watch(dioMockAdapterProvider);
  final local = ref.watch(noticeLocalServiceProvider);
  return NoticeRepositoryImpl(
    dioMockAdapter: adapter,
    localService: local,
  );
}
