import 'package:equatable/equatable.dart';
import '../../models/child_profile.dart';

abstract class ChildState extends Equatable {
  const ChildState();

  @override
  List<Object?> get props => [];
}

class ChildInitial extends ChildState {}

class ChildLoading extends ChildState {}

class ChildLoaded extends ChildState {
  final ChildProfile profile;

  const ChildLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

class ChildError extends ChildState {
  final String message;

  const ChildError(this.message);

  @override
  List<Object?> get props => [message];
}
