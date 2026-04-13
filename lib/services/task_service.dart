import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';

/// All Firestore access for tasks lives here — widgets only call these APIs.
class TaskService {
  TaskService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const String collection = 'tasks';

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(collection);

  Stream<List<Task>> streamTasks() {
    return _col.orderBy('createdAt').snapshots().map((snapshot) {
      return snapshot.docs
          .map((d) => Task.fromMap(d.id, d.data()))
          .toList();
    });
  }

  Future<void> addTask(String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    await _col.add({
      'title': trimmed,
      'isCompleted': false,
      'subtasks': <Map<String, dynamic>>[],
      'createdAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> updateTask(Task task) async {
    await _col.doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _col.doc(id).delete();
  }
}
