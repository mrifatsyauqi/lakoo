import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../error/app_error.dart';
import '../error/result.dart';
import '../storage/token_storage.dart';

const _uuid = Uuid();

/// Thin, testable wrapper around `dio` implementing the API contract from
/// API_SPEC_LAQOO_v2.0.md: bearer auth, request correlation IDs (SS66),
/// consistent error mapping (SS9), and timeouts (SS67).
///
/// Feature repositories depend on this, never on `dio` directly
/// (API_SPEC_LAQOO_v2.0.md SS65).
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStorage tokenStorage,
    Dio? dio,
  })  : _tokenStorage = tokenStorage,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 15),
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers['X-Request-ID'] = _uuid.v4();
          final token = await _tokenStorage.readAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<Result<Map<String, dynamic>>> get(String path,
      {Map<String, dynamic>? query}) {
    return _request(
        () => _dio.get<Map<String, dynamic>>(path, queryParameters: query));
  }

  Future<Result<Map<String, dynamic>>> post(String path, {Object? body}) {
    return _request(() => _dio.post<Map<String, dynamic>>(path, data: body));
  }

  Future<Result<Map<String, dynamic>>> patch(String path, {Object? body}) {
    return _request(() => _dio.patch<Map<String, dynamic>>(path, data: body));
  }

  Future<Result<Map<String, dynamic>>> delete(String path) {
    return _request(() => _dio.delete<Map<String, dynamic>>(path));
  }

  Future<Result<Map<String, dynamic>>> _request(
    Future<Response<Map<String, dynamic>>> Function() call,
  ) async {
    try {
      final response = await call();
      return Result.success(response.data ?? const {});
    } on DioException catch (e) {
      return Result.failure(_mapError(e));
    } catch (e) {
      return Result.failure(
          UnknownError('Terjadi kesalahan yang tidak terduga.', cause: e));
    }
  }

  /// Maps transport failures and the standard API_SPEC_LAQOO_v2.0.md SS9
  /// error envelope (`{"error": {"code", "message"}}`) to [AppError].
  AppError _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError) {
      return NetworkError(
          'Tidak dapat terhubung ke server. Periksa koneksi Anda.',
          cause: e);
    }

    final status = e.response?.statusCode;
    final body = e.response?.data;
    final errorBody = body is Map<String, dynamic>
        ? body['error'] as Map<String, dynamic>?
        : null;
    final code = errorBody?['code'] as String?;
    final message =
        errorBody?['message'] as String? ?? 'Terjadi kesalahan. Coba lagi.';

    return switch (code) {
      'AUTHENTICATION_REQUIRED' => AuthenticationError(message, cause: e),
      'AUTHORIZATION_DENIED' => AuthorizationError(message, cause: e),
      'VALIDATION_ERROR' => ValidationError(message, cause: e),
      'NOT_FOUND' => NotFoundError(message, cause: e),
      'CONFLICT' => ConflictError(message, cause: e),
      'IDEMPOTENCY_CONFLICT' => ConflictError(message, cause: e),
      'RATE_LIMITED' => RateLimitError(message, cause: e),
      'PAYMENT_FAILED' => PaymentError(message, cause: e),
      'PROVIDER_ERROR' => ProviderError(message, cause: e),
      _ => switch (status) {
          401 => AuthenticationError(message, cause: e),
          403 => AuthorizationError(message, cause: e),
          404 => NotFoundError(message, cause: e),
          409 => ConflictError(message, cause: e),
          429 => RateLimitError(message, cause: e),
          _ => UnknownError(message, cause: e),
        },
    };
  }
}
