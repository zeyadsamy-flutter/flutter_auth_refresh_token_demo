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
  
    if (options.extra['requiresToken'] == false) {
      
      return handler.next(options);
    }

    
    final accessToken = await SecureStorageHelper.getSecureData(
      key: 'accessToken',
    );
    
    if (accessToken != null && accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
      
    }
    
    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    
    final path = err.requestOptions.path;
    if (err.response?.statusCode != 401 ||
        path.contains('/login') ||
        path.contains('/refresh')) {
      
      return handler.next(err);
    }

    final refreshToken = await SecureStorageHelper.getSecureData(
      key: 'refreshToken',
    );
    
    if (refreshToken == null || refreshToken.isEmpty) {
      await SecureStorageHelper.deleteAllSecureData();
      
      return handler.next(err);
    }
    try {
      final refreshDio = Dio(BaseOptions(baseUrl: dio.options.baseUrl));
      
      final refreshResponse = await refreshDio.post(
        '/refresh',
        data: {'refreshToken': refreshToken}, 
        // data: {'refreshToken': 'invalid_expired_token_123'}, 
      );
      
      final newAccessToken = refreshResponse.data['accessToken'];
      final newRefreshToken = refreshResponse.data['refreshToken'];
      
      await SecureStorageHelper.setSecureData(
        key: 'accessToken',
        value: newAccessToken,
      );
      await SecureStorageHelper.setSecureData(
        key: 'refreshToken',
        value: newRefreshToken,
      );
      
      
      err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await dio.fetch(err.requestOptions);
      
      return handler.resolve(retryResponse);
    } catch (_) {
      
      await SecureStorageHelper.deleteAllSecureData();
      return handler.next(err);
    }
  }
}
