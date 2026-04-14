import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_ui_class/models/task_model.dart';

class TaskRepository {
  final CollectionReference _tasksCollection = FirebaseFirestore.instance.collection('tasks');

  Future<void> addTask(TaskModel task) async {
    try {
      final taskRef = _tasksCollection.doc();
      // Ensure the generated ID is used
      final newTask = TaskModel(
        id: taskRef.id,
        title: task.title,
        description: task.description,
        assignedTo: task.assignedTo,
        phoneNumber: task.phoneNumber,
        password: task.password,
        // We leave createdAt as null so toJson() uses FieldValue.serverTimestamp()
      );
      await taskRef.set(newTask.toJson());
    } catch (e) {
      print("Error adding task: $e");
      rethrow;
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      if (id.isEmpty) return;
      await _tasksCollection.doc(id).delete();
    } catch (e) {
      print("Error deleting task: $e");
      rethrow;
    }
  }

  Stream<List<TaskModel>> getTasksStream() {
    return _tasksCollection.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // ensure ID matches the document ID
        return TaskModel.fromJson(data);
      }).toList();
    });
  }
}
