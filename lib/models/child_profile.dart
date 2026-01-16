import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ChildProfile extends Equatable {
  final String id;
  final String name;
  final String loginId;
  final String password;
  final int rewardPoints;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.loginId,
    required this.password,
    this.rewardPoints = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'loginId': loginId,
      'password': password,
      'rewardPoints': rewardPoints,
    };
  }

  factory ChildProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChildProfile(
      id: doc.id,
      name: data['name'] ?? '',
      loginId: data['loginId'] ?? '',
      password: data['password'] ?? '',
      rewardPoints: data['rewardPoints'] ?? 0,
    );
  }

  ChildProfile copyWith({
    String? id,
    String? name,
    String? loginId,
    String? password,
    int? rewardPoints,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      loginId: loginId ?? this.loginId,
      password: password ?? this.password,
      rewardPoints: rewardPoints ?? this.rewardPoints,
    );
  }

  @override
  List<Object?> get props => [id, name, loginId, password, rewardPoints];
}
