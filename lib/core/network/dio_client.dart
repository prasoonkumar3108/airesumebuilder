import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

class DioClient {
  final Dio _dio;

  DioClient()
      : _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
            contentType: Headers.jsonContentType,
          ),
        ) {
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  Dio get dio => _dio;

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    String message = "An unexpected error occurred.";
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        message = "Connection timeout. Please check your internet connection.";
        break;
      case DioExceptionType.sendTimeout:
        message = "Request send timeout. Please try again.";
        break;
      case DioExceptionType.receiveTimeout:
        message = "Response receive timeout. Please try again.";
        break;
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final responseData = e.response?.data;
        if (responseData is Map && responseData.containsKey('error')) {
          final err = responseData['error'];
          if (err is Map && err.containsKey('message')) {
            message = err['message'] ?? message;
          }
        } else {
          message = "Server error ($statusCode). Please try again later.";
        }
        break;
      case DioExceptionType.cancel:
        message = "Request was cancelled.";
        break;
      case DioExceptionType.connectionError:
        message = "No internet connection. Please verify your network.";
        break;
      default:
        message = "Network error: ${e.message}";
        break;
    }
    return Exception(message);
  }
}
