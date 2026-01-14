import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String childId;

  TaskRepository({required this.childId});

  // Get real-time stream of tasks for a child
  Stream<List<Task>> getTasks() {
    return _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Task.fromFirestore(doc)).toList());
  }

  // Create a new task
  Future<void> createTask(Task task) async {
    await _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .add(task.toMap());
  }

  // Update existing task
  Future<void> updateTask(Task task) async {
    await _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .doc(task.id)
        .update(task.toMap());
  }

  // Delete task
  Future<void> deleteTask(String taskId) async {
    await _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  // Mark task as completed (child action)
  Future<void> markTaskCompleted(String taskId) async {
    await _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .doc(taskId)
        .update({'isCompleted': true});
  }

  // Approve task and award points (parent action)
  Future<void> approveTask(Task task) async {
    try {
      print('🔍 DEBUG: Starting approveTask for task: ${task.id}');
      print('🔍 DEBUG: Task priority: ${task.priority.name}, Points: ${task.priority.points}');
      
      final batch = _firestore.batch();

      // Update task as approved
      final taskRef = _firestore
          .collection('children')
          .doc(childId)
          .collection('tasks')
          .doc(task.id);
      batch.update(taskRef, {'isApproved': true});
      print('🔍 DEBUG: Task marked as approved in batch');

      // Add reward points to child profile
      final childRef = _firestore.collection('children').doc(childId);
      batch.update(childRef, {
        'rewardPoints': FieldValue.increment(task.priority.points),
      });
      print('🔍 DEBUG: Points increment added to batch: ${task.priority.points}');

      await batch.commit();
      print('✅ DEBUG: Batch committed successfully');
      
      // Verify the update
      final childDoc = await childRef.get();
      final currentPoints = childDoc.data()?['rewardPoints'] ?? 0;
      print('✅ DEBUG: Current reward points after approval: $currentPoints');
    } catch (e) {
      print('❌ DEBUG: Error in approveTask: $e');
      rethrow;
    }
  }

  // Get total possible points from all tasks
  Future<int> getTotalPossiblePoints() async {
    final tasks = await _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .get();

    int total = 0;
    for (var doc in tasks.docs) {
      final data = doc.data();
      final priorityName = data['priority'] as String?;
      final priority = TaskPriority.values.firstWhere(
        (e) => e.name == priorityName,
        orElse: () => TaskPriority.low,
      );
      total += priority.points;
    }
    return total;
  }

  // Reset points and clear all approved tasks (for next day)
  Future<void> resetForNextDay() async {
    final batch = _firestore.batch();

    // Reset reward points to 0
    final childRef = _firestore.collection('children').doc(childId);
    batch.update(childRef, {'rewardPoints': 0});

    // Get all approved tasks
    final approvedTasks = await _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .where('isApproved', isEqualTo: true)
        .get();

    // Delete all approved tasks
    for (var doc in approvedTasks.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  // Check if all tasks are completed and approved
  Future<bool> areAllTasksApproved() async {
    final tasks = await _firestore
        .collection('children')
        .doc(childId)
        .collection('tasks')
        .get();

    if (tasks.docs.isEmpty) return false;

    return tasks.docs.every((doc) {
      final data = doc.data();
      return data['isApproved'] == true;
    });
  }
}
