import 'dart:async';
import 'package:adhd/models/task.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'task_event.dart';
import 'task_state.dart';
import '../../repositories/task_repository.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepository;
  StreamSubscription? _taskSubscription;
  //////////////
  List<Task> _previousTasks = []; // <-- Track previous state
  //////////////
  
  TaskBloc({required this.taskRepository}) : super(TaskInitial()) {
    // Handle LoadTasks event
    on<LoadTasks>(_onLoadTasks);

    // Handle TasksUpdated event (from Firestore stream)
    on<TasksUpdated>(_onTasksUpdated);

    // Handle CreateTask event
    on<CreateTask>(_onCreateTask);

    // Handle UpdateTask event
    on<UpdateTask>(_onUpdateTask);

    // Handle DeleteTask event
    on<DeleteTask>(_onDeleteTask);

    // Handle MarkTaskCompleted event
    on<MarkTaskCompleted>(_onMarkTaskCompleted);

    // Handle ApproveTask event
    on<ApproveTask>(_onApproveTask);

    // Handle ResetForNextDay event
    on<ResetForNextDay>(_onResetForNextDay);
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    await _taskSubscription?.cancel();

    // Subscribe to real-time task updates
    _taskSubscription = taskRepository.getTasks().listen(
      (tasks) => add(TasksUpdated(tasks)),
      onError: (error) => add(TasksUpdated([])),
    );
  }

  void _onTasksUpdated(TasksUpdated event, Emitter<TaskState> emit) {
    emit(TaskLoaded(event.tasks));
  }

  Future<void> _onCreateTask(CreateTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.createTask(event.task);
    } catch (e) {
      emit(TaskError('Failed to create task: $e'));
    }
  }

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.updateTask(event.task);
    } catch (e) {
      emit(TaskError('Failed to update task: $e'));
    }
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.deleteTask(event.taskId);
    } catch (e) {
      emit(TaskError('Failed to delete task: $e'));
    }
  }

  Future<void> _onMarkTaskCompleted(MarkTaskCompleted event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.markTaskCompleted(event.taskId);
    } catch (e) {
      emit(TaskError('Failed to mark task completed: $e'));
    }
  }

  Future<void> _onApproveTask(ApproveTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.approveTask(event.task);
    } catch (e) {
      emit(TaskError('Failed to approve task: $e'));
    }
  }

  Future<void> _onResetForNextDay(ResetForNextDay event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.resetForNextDay();
      // Tasks will be updated via stream
    } catch (e) {
      emit(TaskError('Failed to reset for next day: $e'));
    }
  }

  @override
  Future<void> close() {
    _taskSubscription?.cancel();
    return super.close();
  }
}
