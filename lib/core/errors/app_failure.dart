
abstract class AppFailure {
  final String message;
  final String? code;

  const AppFailure({
    required this.message,
    this.code,
  });
}

// Network errors
class NetworkFailure extends AppFailure {
  const NetworkFailure({
    String message = 'Please check your internet connection',
    String? code,
  }) : super(message: message, code: code);
}

// Server and Firebase operation errors
class ServerFailure extends AppFailure {
  const ServerFailure({
    String message = 'Something went wrong with the server',
    String? code,
  }) : super(message: message, code: code);
}

// Local storage errors
class CacheFailure extends AppFailure {
  const CacheFailure({
    String message = 'Unable to access local storage',
    String? code,
  }) : super(message: message, code: code);
}

// Permission errors
class PermissionFailure extends AppFailure {
  const PermissionFailure({
    String message = 'You do not have permission to perform this action',
    String? code,
  }) : super(message: message, code: code);
}

// Unexpected errors
class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({
    String message = 'Something went wrong. Please try again',
    String? code,
  }) : super(message: message, code: code);
}


// Validation errors
class ValidationFailure extends AppFailure {
  const ValidationFailure({
    String message = 'Please check the entered data',
    String? code,
  }) : super(message: message, code: code);
}
