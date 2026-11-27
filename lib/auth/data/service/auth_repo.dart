import 'dart:developer';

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
      log(
        "called logIn from authService with username: $username and password: $password",
      );
      await SecureStorageHelper.setSecureData(
        key: "accessToken",
        value: reponse.accessToken,
      );
      await SecureStorageHelper.setSecureData(
        key: "refreshToken",
        value: reponse.refreshToken,
      );
      log("Stored refresh token in secure storage.");
      log("Returning success result with tokens.");
      return ApiResult.success(reponse);
    } catch (e) {
      log("Error occurred during logIn: $e");
      log("Returning api error model.");
      return ApiResult.error(ApiErrorHandler.handle(e));
    }
  }

  Future<ApiResult<ProfileModel>> getProfile() async {
    try {
      log("Fetching profile data from authService...");
      final profileModel = await _authService.getProfile();
      log("Successfully fetched profile data: $profileModel");
      return ApiResult.success(profileModel);
    } catch (e) {
      log("Error occurred while fetching profile data: $e");
      log("Returning api error model.");
      return ApiResult.error(ApiErrorHandler.handle(e));
    }
  }
}
