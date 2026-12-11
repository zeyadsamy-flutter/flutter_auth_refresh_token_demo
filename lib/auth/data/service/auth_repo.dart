import 'package:flutter_application_1/auth/data/error/api_error_handler.dart';
import 'package:flutter_application_1/auth/data/error/api_result.dart';
import 'package:flutter_application_1/auth/data/profile_model.dart';
import 'package:flutter_application_1/auth/data/service/auth_service.dart';
import 'package:flutter_application_1/auth/data/storage/secure_storage_helper.dart';

class AuthRepo {
  final AuthService _authService;
  AuthRepo({required this._authService});
  // log in request
  Future<ApiResult<({String accessToken, String refreshToken})>> logIn({
    required String username,
    required String password,
  }) async {
    try {
      final reponse = await _authService.logIn(
        username: username,
        password: password,
      );
     
      await SecureStorageHelper.setSecureData(
        key: "accessToken",
        value: reponse.accessToken,
      );
      await SecureStorageHelper.setSecureData(
        key: "refreshToken",
        value: reponse.refreshToken,
      );
      
      return ApiResult.success(reponse);
    } catch (e) {
      
      return ApiResult.error(ApiErrorHandler.handle(e));
    }
  }

  Future<ApiResult<ProfileModel>> getProfile() async {
    try {
   
      final profileModel = await _authService.getProfile();
      
      return ApiResult.success(profileModel);
    } catch (e) {
     
      return ApiResult.error(ApiErrorHandler.handle(e));
    }
  }
}
