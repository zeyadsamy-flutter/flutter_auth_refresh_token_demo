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
    
    final result = await _authRepo.logIn(
      username: username,
      password: password,
    );
    
    result.when(
      onSuccess: (tokens) {
        emit(state.copyWith(status: AuthStatus.success));
        
      },
      onError: (error) {
        
        emit(state.copyWith(status: AuthStatus.failure, error: error));
      },
    );
  }

  Future<void> getProfile() async {
    
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    
    final result = await _authRepo.getProfile();
    
    result.when(
      onSuccess: (profile) {
        
        emit(state.copyWith(status: AuthStatus.success, profileModel: profile));
      },
      onError: (error) {
        
        if (error.errorType == ApiErrorType.unauthorized) {
          
          emit(
            state.copyWith(status: AuthStatus.unauthenticated, error: error),
          );
        } else {
          
          emit(state.copyWith(status: AuthStatus.failure, error: error));
        }
      },
    );
  }
}
