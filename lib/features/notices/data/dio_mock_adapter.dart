import 'package:dio/dio.dart';
import 'mock_notice_data.dart';

class DioMockAdapter {
  final Dio dio;
  bool shouldSimulateError = false;

  DioMockAdapter() : dio = Dio() {
    dio.options.baseUrl = 'https://api.campusnoticeboard.edu';
    dio.options.connectTimeout = const Duration(seconds: 5);
    dio.options.receiveTimeout = const Duration(seconds: 5);

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Simulate network latency (500ms)
          await Future.delayed(const Duration(milliseconds: 500));

          if (shouldSimulateError) {
            return handler.reject(
              DioException(
                requestOptions: options,
                error: 'Network Connection Timeout / Server Unreachable',
                type: DioExceptionType.connectionTimeout,
              ),
            );
          }

          if (options.path == '/api/v1/notices') {
            final mockData = getMockNotices().map((n) => n.toJson()).toList();
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'status': 'success',
                  'data': mockData,
                },
              ),
            );
          }

          return handler.next(options);
        },
      ),
    );
  }
}
