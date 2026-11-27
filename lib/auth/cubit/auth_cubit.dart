import 'dart:developer';

import 'package:flutter_application_1/auth/data/error/api_error_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/auth/cubit/auth_state.dart';
import 'package:flutter_application_1/auth/data/service/auth_repo.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _authRepo;
  AuthCubit({required this._authRepo}) : super(AuthState());

  Future<void> logIn({
    required String username,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    log("change state from initial to loading");
    final result = await _authRepo.logIn(
      username: username,
      password: password,
    );
    log(
      "called logIn from authRepo with username: $username and password: $password",
    );
    result.when(
      onSuccess: (tokens) {
        emit(state.copyWith(status: AuthStatus.success));
        log("change state from loading to success");
      },
      onError: (error) {
        log("Error occurred during logIn: $error");
        log("change state from loading to failure");
        emit(state.copyWith(status: AuthStatus.failure, error: error));
      },
    );
  }

  Future<void> getProfile() async {
    log("Fetching profile data...");
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    log("State changed to loading for profile fetch.");
    final result = await _authRepo.getProfile();
    log("Received profile fetch result: $result");
    result.when(
      onSuccess: (profile) {
        log("Successfully fetched profile data: $profile");
        emit(state.copyWith(status: AuthStatus.success, profileModel: profile));
      },
      onError: (error) {
        log("Error occurred while fetching profile data: $error");
        if (error.errorType == ApiErrorType.unauthorized) {
          log(
            "Unauthorized error detected, changing state to unauthenticated.",
          );
          emit(
            state.copyWith(status: AuthStatus.unauthenticated, error: error),
          );
        } else {
          log("Non-unauthorized error detected, changing state to failure.");
          emit(state.copyWith(status: AuthStatus.failure, error: error));
        }
      },
    );
  }
}
