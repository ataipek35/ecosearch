import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/history_entry.dart';
import '../models/product.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _favoritesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  CollectionReference<Map<String, dynamic>> _historyRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('history');
  }

  // -------------------- Favorites CRUD --------------------

  Stream<List<Product>> watchFavorites(String uid) {
    return _favoritesRef(uid)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromMap(doc.data(), id: doc.id))
          .toList();
    });
  }

  Future<void> addFavorite(String uid, Product product) async {
    final docId = product.id.isNotEmpty
        ? product.id
        : DateTime.now().millisecondsSinceEpoch.toString();
    final data = product.copyWith(id: docId).toMap();
    data['userId'] = uid;
    data['savedAt'] = FieldValue.serverTimestamp();
    await _favoritesRef(uid).doc(docId).set(data, SetOptions(merge: true));
  }

  Future<void> updateFavoriteNote(
    String uid,
    String productId,
    String note,
  ) async {
    await _favoritesRef(uid).doc(productId).update({
      'note': note.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(String uid, String productId) async {
    await _favoritesRef(uid).doc(productId).delete();
  }

  // -------------------- History CRUD --------------------

  Stream<List<HistoryEntry>> watchHistory(String uid) {
    return _historyRef(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => HistoryEntry.fromMap(doc.data(), id: doc.id))
          .toList();
    });
  }

  Future<void> addHistoryEntry(String uid, HistoryEntry entry) async {
    final data = entry.toMap();
    data['userId'] = uid;
    await _historyRef(uid).add(data);
  }

  Future<void> deleteHistoryEntry(String uid, String entryId) async {
    await _historyRef(uid).doc(entryId).delete();
  }

  Future<void> clearHistory(String uid) async {
    final snapshot = await _historyRef(uid).get();
    if (snapshot.docs.isEmpty) return;
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
