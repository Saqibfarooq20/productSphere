import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/network_client.dart';
import '../models/product_response.dart';

/// Handles all product-related API calls.
class ProductService {
  ProductService._();
  static final ProductService instance = ProductService._();

  final _client = NetworkClient.instance;

  /// Fetch paginated products.
  Future<ProductResponse> getProducts({int skip = 0}) async {
    final data = await _client.get(
      AppConstants.productsPath,
      queryParams: {
        'limit': AppConstants.pageSize.toString(),
        'skip':  skip.toString(),
      },
    );
    return ProductResponse.fromJson(data);
  }

  /// Search products by query string.
  Future<ProductResponse> searchProducts(String query, {int skip = 0}) async {
    final data = await _client.get(
      AppConstants.searchPath,
      queryParams: {
        'q':     query,
        'limit': AppConstants.pageSize.toString(),
        'skip':  skip.toString(),
      },
    );
    return ProductResponse.fromJson(data);
  }

  /// Fetch products by category slug.
  Future<ProductResponse> getByCategory(String category, {int skip = 0}) async {
    final data = await _client.get(
      '/products/category/$category',
      queryParams: {
        'limit': AppConstants.pageSize.toString(),
        'skip':  skip.toString(),
      },
    );
    return ProductResponse.fromJson(data);
  }

  /// Fetch all categories — returns a raw JSON array.
  Future<List<String>> getCategories() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/products/categories');
      final res = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final decoded = json.decode(res.body);
      if (decoded is List) {
        return decoded.map((e) {
          if (e is Map) return (e['slug'] ?? e['name'] ?? '').toString();
          return e.toString();
        }).where((s) => s.isNotEmpty).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
