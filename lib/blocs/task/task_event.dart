import 'package:equatable/equatable.dart';
import '../../models/task.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => []; 
}

// Load tasks for a child
class LoadTasks extends TaskEvent {
  final String childId;

  const LoadTasks(this.childId);

  @override
  List<Object?> get props => [childId];
}

// Create new task (parent)
class CreateTask extends TaskEvent {
  final Task task;

  const CreateTask(this.task);

  @override
  List<Object?> get props => [task];
}

// Update task (parent)
class UpdateTask extends TaskEvent {
  final Task task;

  const UpdateTask(this.task);

  @override
  List<Object?> get props => [task];
}

// Delete task (parent)
class DeleteTask extends TaskEvent {
  final String taskId;

  const DeleteTask(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

// Mark task completed (child)
class MarkTaskCompleted extends TaskEvent {
  final String taskId;

  const MarkTaskCompleted(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

// Approve task (parent)
class ApproveTask extends TaskEvent {
  final Task task;

  const ApproveTask(this.task);

  @override
  List<Object?> get props => [task];
}

// Tasks updated from Firestore stream
class TasksUpdated extends TaskEvent {
  final List<Task> tasks;

  const TasksUpdated(this.tasks);

  @override
  List<Object?> get props => [tasks];
}

// Reset for next day (parent)
class ResetForNextDay extends TaskEvent {
  const ResetForNextDay();
}

// Check if all tasks are approved
class CheckAllTasksApproved extends TaskEvent {
  const CheckAllTasksApproved();
}
