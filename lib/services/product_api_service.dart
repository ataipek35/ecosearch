import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ProductApiService {
  static const String _baseHost = 'world.openfoodfacts.org';
  static const Duration _timeout = Duration(seconds: 12);
  static const Map<String, String> _headers = {
    'User-Agent': 'EcoSearch-CS310/1.0 (Flutter)',
    'Accept': 'application/json',
  };

  final http.Client _client;

  ProductApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Searches Open Food Facts by text query and converts records into [Product] models.
  Future<List<Product>> searchProducts(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.https(_baseHost, '/cgi/search.pl', {
      'search_terms': trimmed,
      'search_simple': '1',
      'action': 'process',
      'json': '1',
      'page_size': '15',
      'fields':
          'code,product_name,product_name_en,brands,quantity,categories,packaging,image_front_small_url,image_url,ecoscore_score,ecoscore_grade',
    });

    try {
      final response = await _client.get(uri, headers: _headers).timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          'Product service returned status ${response.statusCode}. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Unexpected response format from product service.');
      }

      final rawList = decoded['products'];
      if (rawList is! List) return [];

      final products = <Product>[];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          final parsed = Product.fromJson(item);
          if (parsed.name != 'Unnamed product') {
            products.add(parsed);
          }
        }
      }
      return products;
    } on TimeoutException {
      throw const ApiException('Request timed out. Please check your connection and retry.');
    } on SocketException {
      throw const ApiException('No internet connection. Please connect and try again.');
    } on FormatException {
      throw const ApiException('Could not parse product data from the server.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Failed to load products. Please try again.');
    }
  }

  /// Looks up a single product by barcode. Returns null if not found.
  Future<Product?> lookupBarcode(String barcode) async {
    final cleaned = barcode.trim();
    if (cleaned.isEmpty) return null;

    final uri = Uri.https(
      _baseHost,
      '/api/v2/product/$cleaned.json',
      {
        'fields':
            'code,product_name,product_name_en,brands,quantity,categories,packaging,image_front_small_url,image_url,ecoscore_score,ecoscore_grade',
      },
    );

    try {
      final response = await _client.get(uri, headers: _headers).timeout(_timeout);
      if (response.statusCode == 404) return null;
      if (response.statusCode != 200) {
        throw ApiException(
          'Barcode lookup failed with status ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['status'] != 1) return null;

      final productJson = decoded['product'];
      if (productJson is! Map<String, dynamic>) return null;

      return Product.fromJson({...productJson, 'code': cleaned});
    } on TimeoutException {
      throw const ApiException('Barcode lookup timed out. Please try again.');
    } on SocketException {
      throw const ApiException('No internet connection. Please connect and try again.');
    } on FormatException {
      throw const ApiException('Could not read barcode response.');
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Unable to look up barcode right now.');
    }
  }

  /// Fetches greener alternatives for [product] from the API based on its category/name.
  Future<List<Product>> fetchAlternatives(Product product) async {
    final baseScore = product.score ?? 50;
    final queryTerm = _alternativeSearchTerm(product);
    final candidates = await searchProducts(queryTerm);

    final filtered = candidates
        .where((p) => p.id != product.id && (p.score ?? 0) > baseScore)
        .toList()
      ..sort((a, b) => (b.score ?? 0).compareTo(a.score ?? 0));

    final top = filtered.take(3).map((alt) {
      final altScore = alt.score!;
      final delta = (altScore - baseScore).clamp(1, 60);
      final co2Saved = (delta * 0.015).toStringAsFixed(2);
      final plasticSaved = (delta * 0.8).round();
      return alt.copyWith(
        score: altScore,
        potential: '−$co2Saved kg CO₂e · −$plasticSaved g plastic',
        explanation:
            '${alt.name} (${alt.packaging}) has an estimated eco-score of '
            '$altScore/100 compared to ${product.name} ($baseScore/100). '
            'Choosing lower-impact packaging reduces estimated plastic and CO₂e.',
      );
    }).toList();

    return top;
  }

  String _alternativeSearchTerm(Product product) {
    final words = product.name
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3)
        .take(2)
        .toList();
    if (words.isNotEmpty) {
      return 'organic ${words.join(' ')}';
    }
    return product.category;
  }
}
