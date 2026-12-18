import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/history_entry.dart';
import '../services/firestore_service.dart';

class HistoryProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  String? _uid;
  StreamSubscription<List<HistoryEntry>>? _sub;

  List<HistoryEntry> _entries = [];
  bool _isLoading = false;
  String? _error;

  HistoryProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  List<HistoryEntry> get entries => List.unmodifiable(_entries);
  bool get isLoading => _isLoading;
  String? get error => _error;

  void updateUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;

    if (uid == null) {
      _entries = [];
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

    _sub = _firestoreService.watchHistory(uid).listen(
      (items) {
        _entries = items;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _error = 'Could not load search history. Please try again.';
        notifyListeners();
      },
    );
  }

  Future<void> addEntry(HistoryEntry entry) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _firestoreService.addHistoryEntry(uid, entry);
    } catch (_) {
    }
  }

  Future<bool> deleteEntry(String entryId) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _firestoreService.deleteHistoryEntry(uid, entryId);
      return true;
    } catch (_) {
      _error = 'Could not delete history entry.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> clearAll() async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _firestoreService.clearHistory(uid);
      return true;
    } catch (_) {
      _error = 'Could not clear search history.';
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
