import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_application_1/auth/data/service/auth_interceptor.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;
  late final Dio dio;
  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://dummyjson.com/auth',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    log(
      "DioClient initialized with baseUrl: https://dummyjson.com/auth,",
    );
    
    dio.interceptors.add(AuthInterceptor(dio));
    log("Adding AuthInterceptor to Dio instance.");
  }
}
