import 'package:dio/dio.dart';
import 'package:trip_planner/core/config/api_config.dart';
import 'package:trip_planner/core/error/exceptions.dart';

Dio createDio([ApiConfig? config]) {
  final apiConfig = config ?? ApiConfig.fromEnvironment();
  return Dio(
    BaseOptions(
      baseUrl: apiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
      headers: const {
        Headers.acceptHeader: 'application/json',
      },
    ),
  );
}

class DioClient {
  DioClient(this._dio, {ApiConfig? config})
      : _config = config ?? ApiConfig.fromEnvironment();

  final Dio _dio;
  final ApiConfig _config;

  Dio get dio => _dio;

  ApiConfig get config => _config;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return _guard(() => _dio.get<dynamic>(path, queryParameters: queryParameters));
  }

  Future<Response<dynamic>> getConnections() => get('/connections');

  Future<Response<dynamic>> getCities() => get('/cities');

  Future<Response<dynamic>> getHealth() => get('/health');

  String resolveUrl(String pathOrUrl) => _config.resolveUrl(pathOrUrl);

  Future<Response<dynamic>> _guard(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      final status = response.statusCode ?? 0;
      if (status < 200 || status >= 300) {
        throw ServerException('API returned HTTP $status.');
      }
      return response;
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return NetworkException(
          'Could not reach the API at ${_config.baseUrl}. Is it running?',
        );
      case DioExceptionType.badResponse:
        final status = error.response?.statusCode;
        return ServerException(
          status == null
              ? 'The API returned an error.'
              : 'The API returned HTTP $status.',
        );
      case DioExceptionType.cancel:
        return const NetworkException('The request was cancelled.');
      case DioExceptionType.badCertificate:
        return const NetworkException('TLS certificate is not trusted.');
      case DioExceptionType.unknown:
      case DioExceptionType.transformTimeout:
        return NetworkException(
          error.message ?? 'An unexpected network error occurred.',
        );
    }
  }
}
