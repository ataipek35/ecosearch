import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  String? _uid;
  StreamSubscription<List<Product>>? _sub;

  List<Product> _favorites = [];
  bool _isLoading = false;
  String? _error;

  FavoritesProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  List<Product> get favorites => List.unmodifiable(_favorites);
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isFavorite(String productId) {
    return _favorites.any((p) => p.id == productId);
  }

  Product? getById(String productId) {
    for (final item in _favorites) {
      if (item.id == productId) return item;
    }
    return null;
  }

  void updateUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;

    if (uid == null) {
      _favorites = [];
      _isLoading = false;
      _error = null;
      notifyListeners();
      return;
    }

    _subscribe(uid);
  }

  void retry() {
    if (_uid != null) {
      _subscribe(_uid!);
    }
  }

  void _subscribe(String uid) {
    _sub?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();

    _sub = _firestoreService.watchFavorites(uid).listen(
      (items) {
        _favorites = items;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _error = 'Could not load your saved favorites. Please try again.';
        notifyListeners();
      },
    );
  }

  Future<bool> addFavorite(Product product) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _firestoreService.addFavorite(uid, product);
      return true;
    } catch (_) {
      _error = 'Could not save favorite. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateFavoriteNote(String productId, String note) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _firestoreService.updateFavoriteNote(uid, productId, note);
      return true;
    } catch (_) {
      _error = 'Could not update note. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeFavorite(String productId) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _firestoreService.removeFavorite(uid, productId);
      return true;
    } catch (_) {
      _error = 'Could not remove favorite. Please try again.';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
