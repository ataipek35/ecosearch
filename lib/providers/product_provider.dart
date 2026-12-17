import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/product_api_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductApiService _apiService;

  ProductProvider({ProductApiService? apiService})
      : _apiService = apiService ?? ProductApiService();

  // Search state
  List<Product> _searchResults = [];
  bool _isSearching = false;
  String? _searchError;
  String _lastQuery = '';

  // Barcode state
  bool _isLookingUpBarcode = false;
  String? _barcodeError;

  // Analysis & alternatives state
  Product? _currentProduct;
  List<Product> _alternatives = [];
  bool _isAnalyzing = false;
  String? _analysisError;

  List<Product> get searchResults => List.unmodifiable(_searchResults);
  bool get isSearching => _isSearching;
  String? get searchError => _searchError;
  String get lastQuery => _lastQuery;

  bool get isLookingUpBarcode => _isLookingUpBarcode;
  String? get barcodeError => _barcodeError;

  Product? get currentProduct => _currentProduct;
  List<Product> get alternatives => List.unmodifiable(_alternatives);
  bool get isAnalyzing => _isAnalyzing;
  String? get analysisError => _analysisError;

  Future<void> searchProducts(String query) async {
    final trimmed = query.trim();
    _lastQuery = trimmed;
    if (trimmed.isEmpty) {
      _searchResults = [];
      _searchError = null;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchProducts(trimmed);
    } on ApiException catch (e) {
      _searchResults = [];
      _searchError = e.message;
    } catch (_) {
      _searchResults = [];
      _searchError = 'Could not load products. Please try again.';
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  Future<Product?> lookupBarcode(String barcode) async {
    _isLookingUpBarcode = true;
    _barcodeError = null;
    notifyListeners();

    try {
      final product = await _apiService.lookupBarcode(barcode);
      return product;
    } on ApiException catch (e) {
      _barcodeError = e.message;
      return null;
    } catch (_) {
      _barcodeError = 'Barcode lookup failed. Please try again.';
      return null;
    } finally {
      _isLookingUpBarcode = false;
      notifyListeners();
    }
  }

  Future<bool> analyzeProduct(Product product) async {
    _currentProduct = product;
    _alternatives = [];
    _isAnalyzing = true;
    _analysisError = null;
    notifyListeners();

    try {
      _alternatives = await _apiService.fetchAlternatives(product);
      return true;
    } on ApiException catch (e) {
      _analysisError = e.message;
      return false;
    } catch (_) {
      _analysisError = 'Could not complete eco-impact analysis.';
      return false;
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }
}
