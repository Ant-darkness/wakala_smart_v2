import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/app_exceptions.dart';
import 'api_contract.dart';
import 'secure_session_store.dart';

class ApiClient {
  ApiClient({required AppConfig config, required this._sessionStore, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUri.toString(),
              connectTimeout: ApiContract.connectTimeout,
              receiveTimeout: ApiContract.receiveTimeout,
              sendTimeout: ApiContract.sendTimeout,
              contentType: ApiContract.contentTypeJson,
              headers: {'Accept': ApiContract.acceptJson},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
    );
  }

  final Dio _dio;
  final SecureSessionStore _sessionStore;

  Dio get dio => _dio;

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _sessionStore.getAccessToken();

      if (token != null && token.trim().isNotEmpty) {
        options.headers[ApiContract.authorizationHeader] =
            '${ApiContract.bearerPrefix}$token';
      }

      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          message: 'Failed to prepare authenticated request.',
        ),
      );
    }
  }

  void _onError(DioException error, ErrorInterceptorHandler handler) {
    handler.next(error);
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.put<T>(
        path,
        data: data,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.patch<T>(
        path,
        data: data,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _execute(
      () => _dio.delete<T>(
        path,
        data: data,
        options: options,
        cancelToken: cancelToken,
      ),
    );
  }

  Future<Response<T>> _execute<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return TimeoutException(
          message: 'Ombi limechukua muda mrefu kujibu.',
          originalError: error,
        );

      case DioExceptionType.connectionError:
        return NoInternetException(
          message: 'Hakuna muunganisho wa internet.',
          originalError: error,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;

        if (statusCode == 401) {
          return UnauthorizedException(
            message: 'Session imeisha au haijaidhinishwa.',
            originalError: error,
          );
        }

        if (statusCode == 403) {
          return ForbiddenException(
            message: 'Huna ruhusa ya kufanya kitendo hiki.',
            originalError: error,
          );
        }

        if (statusCode == 404) {
          return NotFoundException(
            message: 'Taarifa iliyoombwa haijapatikana.',
            originalError: error,
          );
        }

        if (statusCode == 409) {
          return DataConflictException(
            message: 'Kuna mgongano wa taarifa.',
            originalError: error,
          );
        }

        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            message: 'Hitilafu imetokea kwenye server.',
            originalError: error,
          );
        }

        return ServerException(
          message: 'Ombi halijakamilika.',
          originalError: error,
        );

      case DioExceptionType.cancel:
        return NetworkException(
          message: 'Ombi limekatishwa.',
          originalError: error,
        );

      case DioExceptionType.badCertificate:
        return NetworkException(
          message: 'Imeshindikana kuthibitisha usalama wa server.',
          originalError: error,
        );

      case DioExceptionType.unknown:
        return NetworkException(
          message: 'Hitilafu ya mawasiliano imetokea.',
          originalError: error,
        );
    }
  }

  void close({bool force = false}) {
    _dio.close(force: force);
  }
}
