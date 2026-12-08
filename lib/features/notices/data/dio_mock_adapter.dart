import 'package:dio/dio.dart';
import 'mock_notice_data.dart';
import '../domain/notice.dart';

class DioMockAdapter {
  final Dio dio;

  /// In-memory state of notices on the simulated backend server
  late List<Notice> _serverNotices;

  /// Debug switch to simulate a single-shot network/server failure for testing
  bool shouldFailNextRequest = false;

  /// Persistent delay simulation (default 1.2 seconds for skeleton loading visibility)
  Duration simulatedDelay = const Duration(milliseconds: 1200);

  DioMockAdapter() : dio = Dio() {
    _serverNotices = getMockNotices();

    dio.options.baseUrl = 'https://api.campusnoticeboard.edu';
    dio.options.connectTimeout = const Duration(seconds: 5);
    dio.options.receiveTimeout = const Duration(seconds: 5);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (simulatedDelay > Duration.zero) {
            await Future.delayed(simulatedDelay);
          }

          // Normalize path in case options.path contains full URL domain
          final path = Uri.parse(options.path).path;

          // If single-shot debug failure is enabled
          if (shouldFailNextRequest) {
            shouldFailNextRequest = false; // Reset after triggering failure
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'Simulated Network Error: Failed to communicate with notice board server.',
                type: DioExceptionType.connectionError,
                response: Response(
                  requestOptions: options,
                  statusCode: 500,
                  statusMessage: 'Internal Server Error',
                ),
              ),
            );
          }

          // GET /notices or GET /notices?filter=unread
          if (path.startsWith('/notices') && options.method == 'GET') {
            final uri = Uri.parse(options.path);
            final queryFilter = uri.queryParameters['filter'] ?? options.queryParameters['filter'];

            List<Notice> resultNotices = List.from(_serverNotices);
            if (queryFilter == 'unread') {
              resultNotices = resultNotices.where((n) => !n.isRead).toList();
            }

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'server_time': DateTime.now().toIso8601String(),
                  'notices': resultNotices.map((n) => n.toJson()).toList(),
                },
              ),
            );
          }

          // POST /notices/read-all
          if (path == '/notices/read-all' && options.method == 'POST') {
            int count = 0;
            _serverNotices = _serverNotices.map((n) {
              if (!n.isRead) count++;
              return n.copyWith(isRead: true);
            }).toList();

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': 'success',
                  'updated': count,
                },
              ),
            );
          }

          // POST /notices/{id}/read or POST /notices/{id}/unread
          final readMatch = RegExp(r'^/notices/([^/]+)/(read|unread)$').firstMatch(path);
          if (readMatch != null && options.method == 'POST') {
            final noticeId = readMatch.group(1);
            final action = readMatch.group(2);
            final shouldBeRead = action == 'read';

            final index = _serverNotices.indexWhere((n) => n.id == noticeId);
            if (index != -1) {
              _serverNotices[index] = _serverNotices[index].copyWith(isRead: shouldBeRead);
              return handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'id': noticeId,
                    'is_read': shouldBeRead,
                  },
                ),
              );
            }
          }

          return handler.next(options);
        },
      ),
    );
  }

  void updateNoticeStateInMemory(String noticeId, bool isRead) {
    final idx = _serverNotices.indexWhere((n) => n.id == noticeId);
    if (idx != -1) {
      _serverNotices[idx] = _serverNotices[idx].copyWith(isRead: isRead);
    }
  }

  void updateAllStateInMemory(bool isRead) {
    _serverNotices = _serverNotices.map((n) => n.copyWith(isRead: isRead)).toList();
  }
}
