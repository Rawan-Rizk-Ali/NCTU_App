import 'app_exception.dart';
import 'app_failure.dart';

/// بتحوّل أي خطأ من طبقة الـ data لـ Failure مفهومة للـ domain والشاشات
Object mapToFailure(Object error) {
  if (error is AppFailure) return error;
  if (error is NetworkException) {
    return NetworkFailure(message: error.message, code: error.code);
  }
  if (error is PermissionException) {
    return PermissionFailure(message: error.message, code: error.code);
  }
  if (error is ServerException) {
    return ServerFailure(message: error.message, code: error.code);
  }
  if (error is CacheException) {
    return CacheFailure(message: error.message, code: error.code);
  }
  if (error is AppException) {
    return UnexpectedFailure(message: error.message, code: error.code);
  }

      var message;
      if (message.contains('app check')) {
      return const ServerException(
        message: 'AI request was blocked by App Check.',
        code: 'ai-app-check',
      );
    }
  
  return const UnexpectedFailure();
}