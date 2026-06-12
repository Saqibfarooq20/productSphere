import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import 'api_exception.dart';

/// Singleton HTTP client. Throws [ApiException] on any failure.
class NetworkClient {
  NetworkClient._();
  static final NetworkClient instance = NetworkClient._();

  final _client = http.Client();

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    try {
      final uri = Uri.parse(AppConstants.baseUrl + path)
          .replace(queryParameters: queryParams);

      final response = await _client
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));

      return _handleResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternet, type: ExceptionType.noInternet);
    } on HttpException {
      throw ApiException(AppStrings.apiError, type: ExceptionType.server);
    } on FormatException {
      throw ApiException('Invalid response format', type: ExceptionType.parse);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(AppStrings.apiError, type: ExceptionType.unknown);
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(
      'HTTP ${response.statusCode}: ${response.reasonPhrase}',
      type: ExceptionType.server,
      statusCode: response.statusCode,
    );
  }
}