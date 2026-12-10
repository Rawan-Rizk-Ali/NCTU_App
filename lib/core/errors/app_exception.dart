
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException({
    required this.message,
    this.code,
  });

  @override
  String toString() => message;
}

// Network errors
class NetworkException extends AppException {
  const NetworkException({
    String message = 'Network connection failed',
    String? code,
  }) : super(message: message, code: code);
}

// Server and Firebase operation errors
class ServerException extends AppException {
  const ServerException({
    String message = 'Server operation failed',
    String? code,
  }) : super(message: message, code: code);
}

// Local storage errors
class CacheException extends AppException {
  const CacheException({
    String message = 'Local storage operation failed',
    String? code,
  }) : super(message: message, code: code);
}

// Permission errors
class PermissionException extends AppException {
  const PermissionException({
    String message = 'Permission denied',
    String? code,
  }) : super(message: message, code: code);
}

// Unexpected errors
class UnexpectedException extends AppException {
  const UnexpectedException({
    String message = 'An unexpected error occurred',
    String? code,
  }) : super(message: message, code: code);
}
