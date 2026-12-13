import 'package:dio/dio.dart';
import '../refresh token/refresh_token.dart';
import '../../local storage/local_storage_service.dart';

class AuthorizationInterceptor extends Interceptor {
  final LocalStorageService localStorageService = LocalStorageService();

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      if (options.data is! FormData) {
        options.headers['Content-Type'] = 'application/json';
      }

      // Public APIs (Open Food Facts, boycott datasets) do not use Bearer auth
      if (options.extra['requiresAuth'] != true) {
        return handler.next(options);
      }

      final accessToken = (await localStorageService.readValue('access_token'))?.toString() ?? '';
      if (accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }

      handler.next(options);
    } catch (_) {
      handler.next(options);
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.requestOptions.extra['requiresAuth'] == true &&
        err.response?.statusCode == 401) {
      final refreshToken = (await localStorageService.readValue('refresh_token'))?.toString() ?? '';
      if (refreshToken.isEmpty) {
        return handler.next(err);
      }

      try {
        final refreshApi = RefreshTokenAPI();
        final response = await refreshApi.refresh(refreshToken);

        final data = response.data;
        final newAccess = data['access_token'];

        if (newAccess != null) {
          await localStorageService.setValue('access_token', newAccess.toString());
          err.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
          final dio = Dio(BaseOptions(baseUrl: err.requestOptions.baseUrl));
          final response2 = await dio.fetch(err.requestOptions);
          return handler.resolve(response2);
        }
      } catch (_) {}
    }

    return handler.next(err);
  }
}
