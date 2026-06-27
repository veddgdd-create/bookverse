import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

class ApiClient {
  ApiClient(this._dio) {
    _dio.options = BaseOptions(
      baseUrl: 'https://www.googleapis.com/books/v1',
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 20),
      responseType: ResponseType.json,
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Accept'] = 'application/json';
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw NetworkException(
        _messageForStatus(error.response?.statusCode),
        cause: error,
      );
    } catch (error) {
      throw NetworkException(
        'Unable to reach BookVerse services.',
        cause: error,
      );
    }
  }

  String _messageForStatus(int? statusCode) {
    if (statusCode == 429) return 'Google Books is rate limiting requests.';
    if (statusCode == 404)
      return 'The requested book collection was not found.';
    if (statusCode != null && statusCode >= 500) {
      return 'Google Books is temporarily unavailable.';
    }
    return 'Check your connection and try again.';
  }
}
