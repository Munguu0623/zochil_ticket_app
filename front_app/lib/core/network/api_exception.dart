enum ApiExceptionType {
  unauthorized,
  validation,
  rateLimited,
  network,
  server,
  unknown,
}

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.type = ApiExceptionType.unknown,
  });

  final String message;
  final int? statusCode;
  final ApiExceptionType type;

  bool get isUnauthorized => type == ApiExceptionType.unauthorized;
  bool get isRetryable =>
      type == ApiExceptionType.network || type == ApiExceptionType.server;

  @override
  String toString() {
    final status = statusCode == null ? '' : ' ($statusCode)';
    return 'ApiException$status: $message';
  }
}
