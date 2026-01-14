import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/task/task_bloc.dart';
import '../blocs/task/task_event.dart';
import '../blocs/task/task_state.dart';
import '../blocs/child/child_bloc.dart';
import '../blocs/child/child_event.dart';
import '../blocs/child/child_state.dart';
import '../repositories/task_repository.dart';
import '../repositories/child_repository.dart';
import '../models/task.dart';
import 'create_task_screen.dart';

class ParentTaskManagementScreen extends StatelessWidget {
  final String childId;
  final String childName;

  const ParentTaskManagementScreen({
    super.key,
    required this.childId,
    required this.childName,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TaskBloc(
            taskRepository: TaskRepository(childId: childId),
          )..add(LoadTasks(childId)),
        ),
        BlocProvider(
          create: (context) => ChildBloc(
            childRepository: ChildRepository(),
          )..add(LoadChildProfile(childId)),
        ),
      ],
      child: _ParentTaskManagementView(
        childName: childName,
        childId: childId,
      ),
    );
  }
}

class _ParentTaskManagementView extends StatelessWidget {
  final String childName;
  final String childId;

  const _ParentTaskManagementView({
    required this.childName,
    required this.childId,
  });

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset for Next Day?'),
        content: const Text(
          'This will:\n'
          '• Reset reward points to 0\n'
          '• Delete all approved tasks\n'
          '• Start fresh for tomorrow\n\n'
          'Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<TaskBloc>().add(const ResetForNextDay());
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reset complete! Ready for tomorrow 🌟'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$childName\'s Tasks'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        actions: [
          // Reset button
          BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              if (state is TaskLoaded) {
                final allApproved = state.tasks.isNotEmpty &&
                    state.tasks.every((task) => task.isApproved);
                
                if (allApproved) {
                  return IconButton(
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Reset for Next Day',
                    onPressed: () {
                      _showResetDialog(context);
                    },
                  );
                }
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.purple.shade50,
            ],
          ),
        ),
        child: Column(
          children: [
            // Reward Points Display
            BlocBuilder<ChildBloc, ChildState>(
              builder: (context, state) {
                if (state is ChildLoaded) {
                  return BlocBuilder<TaskBloc, TaskState>(
                    builder: (context, taskState) {
                      final allApproved = taskState is TaskLoaded &&
                          taskState.tasks.isNotEmpty &&
                          taskState.tasks.every((task) => task.isApproved);

                      return Container(
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: allApproved ? Colors.green.shade100 : Colors.amber.shade100,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: allApproved ? Colors.green.shade600 : Colors.amber.shade600,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  allApproved ? Icons.celebration : Icons.star,
                                  color: allApproved ? Colors.green : Colors.amber,
                                  size: 30,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${state.profile.rewardPoints} Reward Points',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (allApproved) ...[
                              const SizedBox(height: 10),
                              const Text(
                                '🎉 All tasks completed!',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            // Task List
            Expanded(
              child: BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  if (state is TaskLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is TaskError) {
                    return Center(child: Text('Error: ${state.message}'));
                  }

                  if (state is TaskLoaded) {
                    if (state.tasks.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.task_alt, size: 80, color: Colors.grey.shade400),
                            const SizedBox(height: 20),
                            const Text(
                              'No tasks yet',
                              style: TextStyle(fontSize: 20, color: Colors.black54),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: state.tasks.length,
                      itemBuilder: (context, index) {
                        final task = state.tasks[index];
                        return _TaskCard(task: task);
                      },
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreateTaskScreen(
                childId: childId,
              ),
            ),
          );
        },
        backgroundColor: Colors.green.shade600,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;

  const _TaskCard({required this.task});

  Color _getPriorityColor() {
    switch (task.priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.high:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      decoration: task.isApproved ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${task.priority.points}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (task.isCompleted && !task.isApproved)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.read<TaskBloc>().add(ApproveTask(task));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Approve'),
                    ),
                  ),
                if (task.isApproved)
                  Chip(
                    avatar: const Icon(Icons.verified, color: Colors.white, size: 18),
                    label: const Text('Approved'),
                    backgroundColor: Colors.green,
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                if (!task.isCompleted)
                  Chip(
                    avatar: const Icon(Icons.pending, color: Colors.white, size: 18),
                    label: const Text('Pending'),
                    backgroundColor: Colors.grey,
                    labelStyle: const TextStyle(color: Colors.white),
                  ),
                if (task.isCompleted && !task.isApproved)
                  const SizedBox(width: 10),
                if (!task.isApproved)
                  IconButton(
                    onPressed: () {
                      context.read<TaskBloc>().add(DeleteTask(task.id));
                    },
                    icon: const Icon(Icons.delete),
                    color: Colors.red,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
