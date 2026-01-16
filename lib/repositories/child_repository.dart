import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/child_profile.dart';

class ChildRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get real-time stream of child profile
  Stream<ChildProfile?> getChildProfile(String childId) {
    return _firestore
        .collection('children')
        .doc(childId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return ChildProfile.fromFirestore(doc);
    });
  }

  // Create child profile (parent creates this)
  Future<String> createChild(String name, String loginId, String password) async {
    final docRef = await _firestore.collection('children').add({
      'name': name,
      'loginId': loginId,
      'password': password,
      'rewardPoints': 0,
    });
    return docRef.id;
  }

  // Verify child login credentials
  Future<ChildProfile?> verifyChildLogin(String loginId, String password) async {
    final querySnapshot = await _firestore
        .collection('children')
        .where('loginId', isEqualTo: loginId)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      return null;
    }

    return ChildProfile.fromFirestore(querySnapshot.docs.first);
  }

  // Get all children (for parent to select)
  Stream<List<ChildProfile>> getAllChildren() {
    return _firestore
        .collection('children')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ChildProfile.fromFirestore(doc)).toList());
  }

  // Update child's reward points manually (if needed)
  Future<void> updateRewardPoints(String childId, int points) async {
    await _firestore.collection('children').doc(childId).update({
      'rewardPoints': points,
    });
  }
  
}

