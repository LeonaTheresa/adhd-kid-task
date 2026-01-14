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
  Future<String> createChild(String name) async {
    final docRef = await _firestore.collection('children').add({
      'name': name,
      'rewardPoints': 0,
    });
    return docRef.id;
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

