import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recipe.dart';

typedef JsonMap = Map<String, dynamic>;

class AppFirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    final user = cred.user;
    if (user != null) {
      await user.updateDisplayName(name.trim());
      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await user.reload();
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<String> getUserName() async {
    final user = _auth.currentUser;
    if (user == null) return '사용자';
    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }
    final doc = await _db.collection('users').doc(user.uid).get();
    return (doc.data()?['name'] ?? user.email ?? '사용자').toString();
  }

  CollectionReference<JsonMap>? _bookmarksRef() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('bookmarks');
  }

  Stream<QuerySnapshot<JsonMap>> bookmarksStream() {
    final ref = _bookmarksRef();
    if (ref == null) return const Stream.empty();
    return ref.orderBy('updatedAt', descending: true).snapshots();
  }

  Stream<DocumentSnapshot<JsonMap>> bookmarkDocStream(String recipeId) {
    final ref = _bookmarksRef();
    if (ref == null) return const Stream.empty();
    return ref.doc(recipeId).snapshots();
  }

  Future<bool> toggleBookmark(Recipe recipe) async {
    final ref = _bookmarksRef();
    if (ref == null) return false;

    final docRef = ref.doc(recipe.id);
    final snap = await docRef.get();
    if (snap.exists) {
      await docRef.delete();
      return false;
    } else {
      await docRef.set({
        'recipe': recipe.toMap(),
        'memo': '',
        'rating': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    }
  }

  Future<void> saveNote({
    required Recipe recipe,
    required String memo,
    required int rating,
  }) async {
    final ref = _bookmarksRef();
    if (ref == null) return;

    await ref.doc(recipe.id).set({
      'recipe': recipe.toMap(),
      'memo': memo.trim(),
      'rating': rating,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> removeBookmark(String recipeId) async {
    final ref = _bookmarksRef();
    if (ref == null) return;
    await ref.doc(recipeId).delete();
  }
}