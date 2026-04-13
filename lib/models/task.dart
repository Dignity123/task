import 'package:cloud_firestore/cloud_firestore.dart';

/// One row in a task's nested sub-list (stored as maps inside the parent task doc).
class Subtask {
  const Subtask({
    required this.id,
    required this.title,
    required this.isCompleted,
  });

  final String id;
  final String title;
  final bool isCompleted;

  Subtask copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  static Subtask fromMap(Map<String, dynamic> map) {
    return Subtask(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.subtasks,
    required this.createdAt,
  });

  final String id;
  final String title;
  final bool isCompleted;
  final List<Subtask> subtasks;
  final DateTime createdAt;

  Task copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    List<Subtask>? subtasks,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      subtasks: subtasks ?? this.subtasks,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'isCompleted': isCompleted,
      'subtasks': subtasks.map((s) => s.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Build a [Task] from a Firestore document id and raw field map.
  static Task fromMap(String id, Map<String, dynamic> data) {
    final rawSubs = data['subtasks'];
    final List<Subtask> subs = [];
    if (rawSubs is List) {
      for (final item in rawSubs) {
        if (item is Map<String, dynamic>) {
          subs.add(Subtask.fromMap(item));
        }
      }
    }

    final created = data['createdAt'];
    DateTime createdAt = DateTime.now();
    if (created is Timestamp) {
      createdAt = created.toDate();
    }

    return Task(
      id: id,
      title: data['title'] as String? ?? '',
      isCompleted: data['isCompleted'] as bool? ?? false,
      subtasks: subs,
      createdAt: createdAt,
    );
  }
}
