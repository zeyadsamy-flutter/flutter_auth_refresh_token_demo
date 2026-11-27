import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_application_1/auth/data/storage/secure_storage_helper.dart';

class AuthInterceptor extends QueuedInterceptor {
  final Dio dio;
  AuthInterceptor(this.dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    log("called onRequest from AuthInterceptor with options: $options");
    if (options.extra['requiresToken'] == false) {
      log("No token required for this request: $options");
      return handler.next(options);
    }

    log("Token required for this request: $options");
    final accessToken = await SecureStorageHelper.getSecureData(
      key: 'accessToken',
    );
    log("Retrieved accessToken from secure storage: $accessToken");
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
      log("Added accessToken to request headers: $options");
    }
    log("Proceeding with request: $options");
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    log("called onError from AuthInterceptor with error: $err");
    final path = err.requestOptions.path;
    if (err.response?.statusCode != 401 ||
        path.contains('/login') ||
        path.contains('/refresh')) {
      log(
        "Error is not 401 or is related to login/refresh, passing error to next handler: $err",
      );
      return handler.next(err);
    }

    final refreshToken = await SecureStorageHelper.getSecureData(
      key: 'refreshToken',
    );
    log("Retrieved refreshToken from secure storage: $refreshToken");
    if (refreshToken == null || refreshToken.isEmpty) {
      await SecureStorageHelper.deleteAllSecureData();
      log(
        "No refresh token available, clearing secure storage and passing error to next handler: $err",
      );
      return handler.next(err);
    }
    try {
      final refreshDio = Dio(BaseOptions(baseUrl: dio.options.baseUrl));
      log("Attempting to refresh token with refreshDio: $refreshDio");
      final refreshResponse = await refreshDio.post(
        '/refresh',
        data: {'refreshToken': refreshToken}, 
        // data: {'refreshToken': 'invalid_expired_token_123'}, 
      );
      log("Received refresh response: $refreshResponse");
      final newAccessToken = refreshResponse.data['accessToken'];
      final newRefreshToken = refreshResponse.data['refreshToken'];
      log(
        "New access token: $newAccessToken, New refresh token: $newRefreshToken",
      );
      
      await SecureStorageHelper.setSecureData(
        key: 'accessToken',
        value: newAccessToken,
      );
      await SecureStorageHelper.setSecureData(
        key: 'refreshToken',
        value: newRefreshToken,
      );
      log("Stored new access and refresh tokens in secure storage.");
      
      err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await dio.fetch(err.requestOptions);
      log(
        "Retrying original request with new access token, received response: $retryResponse",
      );
      return handler.resolve(retryResponse);
    } catch (_) {
      log(
        "Failed to refresh token, clearing secure storage and passing error to next handler: $err",
      );
      await SecureStorageHelper.deleteAllSecureData();
      return handler.next(err);
    }
  }
}
