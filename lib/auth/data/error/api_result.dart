import 'api_error_model.dart';

sealed class ApiResult<T> {
  const ApiResult();

  /// A factory constructor to create a successful API result.
  const factory ApiResult.success(T data) = ApiSuccess<T>;
  /// A factory constructor to create an error API result.
  const factory ApiResult.error(ApiErrorModel error) = ApiError<T>;

  /// A method to handle the result of an API call.
  ///
  /// This method takes two functions as parameters:
  /// - [onSuccess]: A function that is called when the API call is successful.
  /// - [onError]: A function that is called when the API call fails.
  ///
  /// The method returns the result of the appropriate function based on the type of the [ApiResult].
  R when<R>({
    required R Function(T data) onSuccess,
    required R Function(ApiErrorModel error) onError,
  }) {
    return switch (this) {
      ApiSuccess<T>(:final data) => onSuccess(data),
      ApiError<T>(:final error) => onError(error),
    };
  }
}

/// A class representing a successful API result.
final class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

/// A class representing an error API result.
final class ApiError<T> extends ApiResult<T> {
  final ApiErrorModel error;
  const ApiError(this.error);
}
