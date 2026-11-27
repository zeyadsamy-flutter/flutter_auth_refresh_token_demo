import 'package:equatable/equatable.dart';
import 'package:flutter_application_1/auth/data/error/api_error_model.dart';
import 'package:flutter_application_1/auth/data/profile_model.dart';

enum AuthStatus { initial, loading, success, failure, unauthenticated }

class AuthState extends Equatable {
  final ApiErrorModel? error;
  final AuthStatus status;
  final ProfileModel profileModel;
  const AuthState({
    this.status = AuthStatus.initial,
    this.error,
    this.profileModel = const ProfileModel.empty(),
  });

  AuthState copyWith({
    bool clearError = false,
    AuthStatus? status,
    ApiErrorModel? error,
    ProfileModel? profileModel,
  }) {
    return AuthState(
      error: clearError ? null : (error ?? this.error),
      status: status ?? this.status,
      profileModel: profileModel ?? this.profileModel,
    );
  }

  @override
  List<Object?> get props => [error, status, profileModel];
}
