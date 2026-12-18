import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import '../domain/notice.dart';

typedef MockJsonLoader = Future<String> Function();

class DioMockAdapter {
  static const String defaultAssetPath = 'assets/mock/notices.json';

  final Dio dio;
  final MockJsonLoader _loadJson;

  /// In-memory notices kept on the mock backend after loading from local JSON.
  List<Notice>? _serverNotices;

  /// Single-shot debug switch: makes the next load or save fail once.
  bool shouldFailNextRequest = false;

  /// 5-second delay as specified in the assessment brief so loading skeletons are visible.
  Duration simulatedDelay = const Duration(seconds: 5);

  DioMockAdapter({MockJsonLoader? loadJson})
      : dio = Dio(),
        _loadJson =
            loadJson ?? (() => rootBundle.loadString(defaultAssetPath)) {
    dio.options.baseUrl = 'https://mock.notice101.local';
    dio.options.connectTimeout = const Duration(seconds: 10);
    dio.options.receiveTimeout = const Duration(seconds: 10);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (simulatedDelay > Duration.zero) {
            await Future.delayed(simulatedDelay);
          }

          final uri = Uri.parse(options.path);
          final path = uri.path;

          // Single-shot deterministic failure switch (no random errors)
          if (shouldFailNextRequest) {
            shouldFailNextRequest = false;
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionError,
                response: Response(
                  requestOptions: options,
                  statusCode: 503,
                  statusMessage: 'Service Unavailable',
                ),
              ),
            );
          }

          final serverNotices = await _ensureLoaded();

          // GET /notices or GET /notices?filter=unread
          if (path == '/notices' && options.method == 'GET') {
            final queryFilter = uri.queryParameters['filter'] ??
                options.queryParameters['filter'];

            var resultNotices = List<Notice>.from(serverNotices);
            if (queryFilter == 'unread') {
              resultNotices = resultNotices.where((n) => !n.isRead).toList();
            }

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'server_time': DateTime.now().toIso8601String(),
                  // Comment out the next line (and return []) to test the Empty State UI.
                  'notices': resultNotices.map((n) => n.toJson()).toList(),
                },
              ),
            );
          }

          // POST /notices/read-all
          if (path == '/notices/read-all' && options.method == 'POST') {
            var updatedCount = 0;
            _serverNotices = serverNotices.map((n) {
              if (!n.isRead) updatedCount++;
              return n.copyWith(isRead: true);
            }).toList();

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'updated': updatedCount,
                },
              ),
            );
          }

          // POST /notices/{id}/read or POST /notices/{id}/unread
          final readMatch =
              RegExp(r'^/notices/([^/]+)/(read|unread)$').firstMatch(path);
          if (readMatch != null && options.method == 'POST') {
            final noticeId = readMatch.group(1)!;
            final shouldBeRead = readMatch.group(2) == 'read';

            final index = serverNotices.indexWhere((n) => n.id == noticeId);
            if (index != -1) {
              final updated = List<Notice>.from(serverNotices);
              updated[index] = updated[index].copyWith(isRead: shouldBeRead);
              _serverNotices = updated;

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

  Future<List<Notice>> _ensureLoaded() async {
    if (_serverNotices != null) return _serverNotices!;

    final rawJson = await _loadJson();
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final rawList = (decoded['notices'] as List<dynamic>? ?? []);
    _serverNotices = rawList
        .map((item) => Notice.fromJson(item as Map<String, dynamic>))
        .toList();
    return _serverNotices!;
  }

  /// Hydrates the in-memory mock server with persisted local read overrides on startup.
  Future<void> hydrateReadOverrides(Map<String, bool> readOverrides) async {
    if (readOverrides.isEmpty) return;
    final notices = await _ensureLoaded();
    _serverNotices = notices.map((notice) {
      final persisted = readOverrides[notice.id];
      return persisted != null ? notice.copyWith(isRead: persisted) : notice;
    }).toList();
  }
}
