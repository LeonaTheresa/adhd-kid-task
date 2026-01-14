import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ChildProfile extends Equatable {
  final String id;
  final String name;
  final int rewardPoints;

  const ChildProfile({
    required this.id,
    required this.name,
    this.rewardPoints = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'rewardPoints': rewardPoints,
    };
  }

  factory ChildProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChildProfile(
      id: doc.id,
      name: data['name'] ?? '',
      rewardPoints: data['rewardPoints'] ?? 0,
    );
  }

  ChildProfile copyWith({
    String? id,
    String? name,
    int? rewardPoints,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }

  @override
  List<Object?> get props => [id, name, rewardPoints];
}
