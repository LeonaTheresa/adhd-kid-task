import 'package:equatable/equatable.dart';
import '../../models/child_profile.dart';

abstract class ChildEvent extends Equatable {
  const ChildEvent();

  @override
  List<Object?> get props => [];
}

// Load child profile
class LoadChildProfile extends ChildEvent {
  final String childId;

  const LoadChildProfile(this.childId);

  @override
  List<Object?> get props => [childId];
}

// Child profile updated from Firestore
class ChildProfileUpdated extends ChildEvent {
  final ChildProfile? profile;

  const ChildProfileUpdated(this.profile);

  @override
  List<Object?> get props => [profile];
}

