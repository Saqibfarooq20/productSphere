enum ExceptionType { noInternet, server, parse, unknown }

class ApiException implements Exception {
  final String message;
  final ExceptionType type;
  final int? statusCode;

  const ApiException(this.message, {required this.type, this.statusCode});

  bool get isNoInternet => type == ExceptionType.noInternet;

  @override
  String toString() => message;
}