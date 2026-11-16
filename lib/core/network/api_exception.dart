class ApiException implements Exception {
  final String message;
  final String code;
  final int? statusCode;
  final dynamic details;

  const ApiException({
    required this.message,
    this.code = 'UNKNOWN_ERROR',
    this.statusCode,
    this.details,
  });

  @override
  String toString() => 'ApiException(code: $code, message: $message, statusCode: $statusCode)';

  bool get isUnauthorized => statusCode == 401 || code == 'UNAUTHORIZED';
  bool get isForbidden => statusCode == 403 || code == 'FORBIDDEN';
  bool get isNotFound => statusCode == 404 || code == 'NOT_FOUND';
  bool get isConflict => statusCode == 409 || code == 'CONFLICT';
  bool get isValidationError => statusCode == 422 || code == 'VALIDATION_ERROR';
}
