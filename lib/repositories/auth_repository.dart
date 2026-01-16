import 'package:cloud_firestore/cloud_firestore.dart';

class AuthRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  String? _currentParentId;
  String? get currentParentId => _currentParentId;

  // Sign up parent
  Future<String?> signUpParent({
    required String loginId,
    required String password,
    required String name,
  }) async {
    try {
      // Check if loginId already exists
      final existing = await _firestore
          .collection('parents')
          .where('loginId', isEqualTo: loginId)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        throw 'Login ID already exists. Please choose another.';
      }

      // Create parent profile
      final docRef = await _firestore.collection('parents').add({
        'name': name,
        'loginId': loginId,
        'password': password,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _currentParentId = docRef.id;
      print('✅ Parent signed up: $loginId');
      return docRef.id;
    } catch (e) {
      print('❌ Sign up error: $e');
      rethrow;
    }
  }

  // Sign in parent
  Future<String?> signInParent({
    required String loginId,
    required String password,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('parents')
          .where('loginId', isEqualTo: loginId)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw 'Invalid Login ID or Password';
      }

      _currentParentId = querySnapshot.docs.first.id;
      print('✅ Parent signed in: $loginId');
      return _currentParentId;
    } catch (e) {
      print('❌ Sign in error: $e');
      rethrow;
    }
  }

  // Sign out
  void signOut() {
    _currentParentId = null;
    print('✅ Parent signed out');
  }

  // Get parent profile
  Future<Map<String, dynamic>?> getParentProfile(String parentId) async {
    final doc = await _firestore.collection('parents').doc(parentId).get();
    return doc.data();
  }

  // Check if logged in
  bool get isLoggedIn => _currentParentId != null;
}
