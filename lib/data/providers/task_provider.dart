import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'tasks';

  Future<List<TaskModel>> getTasks(String userId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return TaskModel.fromJson(doc.id, data);
      }).toList();
    } catch (e) {
      print("Firestore.getTasks error: $e");
      rethrow;
    }
  }

  Future<String> addTask(TaskModel task) async {
    try {
      final DocumentReference docRef =
          await _firestore.collection(_collection).add(task.toJson());
      return docRef.id;
    } catch (e) {
      print("Firestore.addTask error: $e");
      rethrow;
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      if (task.id == null) throw Exception("Task ID is missing");
      await _firestore
          .collection(_collection)
          .doc(task.id)
          .update(task.toJson());
    } catch (e) {
      print("Firestore.updateTask error: $e");
      rethrow;
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      print("Firestore.deleteTask error: $e");
      rethrow;
    }
  }
}
