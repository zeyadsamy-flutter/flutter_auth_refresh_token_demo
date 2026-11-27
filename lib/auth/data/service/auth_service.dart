
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_application_1/auth/data/profile_model.dart';
import 'package:flutter_application_1/auth/data/service/dio_client.dart';

class AuthService {
  final DioClient _dioClient;
  AuthService({required this._dioClient});

  Future<({String accessToken, String refreshToken})> logIn({
    required String username,
    required String password,
  }) async {
    final response = await _dioClient.dio.post(
      '/login',
      data: {'username': username, 'password': password, 'expiresInMins': 1},
      options: Options(extra: {'requiresToken': false}),
    );
    log("called logIn from dioClient with username: $username and password: $password and expiresInMins: 1  extra: {'requiresToken': false}");
    log("Received login response: $response");
    String accessToken = response.data["accessToken"];
    String refreshToken = response.data["refreshToken"];
    return (accessToken: accessToken, refreshToken: refreshToken);
    
  }

  Future<ProfileModel> getProfile() async {
    log("Fetching profile data from dioClient...");
    final response = await _dioClient.dio.get('/me');
    log("Received profile response: $response");
    log("Returning ProfileModel from response data: ${response.data}");
    return ProfileModel.fromJson(response.data);
  }
}
