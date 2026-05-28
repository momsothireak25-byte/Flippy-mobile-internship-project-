import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> toggleFavorite(String listingId) async {
    final String uid = _auth.currentUser!.uid;
    final DocumentReference<Map<String, dynamic>> ref = _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(listingId);

    final DocumentSnapshot<Map<String, dynamic>> doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set({
        'listingId': listingId,
        'savedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<bool> isFavorite(String listingId) {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(false);
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(listingId)
        .snapshots()
        .map((doc) => doc.exists);
  }

  Future<List<String>> getFavoriteIds() async {
    final String uid = _auth.currentUser!.uid;
    final QuerySnapshot<Map<String, dynamic>> snap = await _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .orderBy('savedAt', descending: true)
        .get();
    return snap.docs.map((doc) => doc.id).toList();
  }
}
