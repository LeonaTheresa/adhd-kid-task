import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'child_event.dart';
import 'child_state.dart';
import '../../repositories/child_repository.dart';

class ChildBloc extends Bloc<ChildEvent, ChildState> {
  final ChildRepository childRepository;
  StreamSubscription? _childSubscription;

  ChildBloc({required this.childRepository}) : super(ChildInitial()) {
    on<LoadChildProfile>(_onLoadChildProfile);
    on<ChildProfileUpdated>(_onChildProfileUpdated);
  }

  Future<void> _onLoadChildProfile(LoadChildProfile event, Emitter<ChildState> emit) async {
    emit(ChildLoading());
    await _childSubscription?.cancel();

    _childSubscription = childRepository.getChildProfile(event.childId).listen(
      (profile) => add(ChildProfileUpdated(profile)),
      onError: (error) => emit(ChildError('Failed to load profile: $error')),
    );
  }

  void _onChildProfileUpdated(ChildProfileUpdated event, Emitter<ChildState> emit) {
    if (event.profile != null) {
      emit(ChildLoaded(event.profile!));
    } else {
      emit(const ChildError('Child profile not found'));
    }
  }

  @override
  Future<void> close() {
    _childSubscription?.cancel();
    return super.close();
  }
}
