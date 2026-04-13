import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/models/task.dart';

void main() {
  group('Task.fromMap / toMap', () {
    test('round-trips fields and subtasks', () {
      final created = DateTime.utc(2026, 4, 12, 10, 30);
      final task = Task(
        id: 'doc1',
        title: 'Buy milk',
        isCompleted: true,
        subtasks: const [
          Subtask(id: 's1', title: '2%', isCompleted: false),
        ],
        createdAt: created,
      );

      final map = task.toMap();
      final storedTs = map['createdAt'] as Timestamp;
      expect(map['title'], 'Buy milk');
      expect(map['isCompleted'], true);
      expect(storedTs.toDate(), Timestamp.fromDate(created).toDate());

      final again = Task.fromMap('doc1', {
        'title': map['title'],
        'isCompleted': map['isCompleted'],
        'subtasks': map['subtasks'],
        'createdAt': map['createdAt'],
      });

      expect(again.id, 'doc1');
      expect(again.title, task.title);
      expect(again.isCompleted, task.isCompleted);
      expect(again.subtasks.length, 1);
      expect(again.subtasks.first.title, '2%');
      expect(again.createdAt, storedTs.toDate());
    });
  });

  group('copyWith', () {
    test('overrides selected fields only', () {
      final t = Task(
        id: 'a',
        title: 't',
        isCompleted: false,
        subtasks: const [],
        createdAt: DateTime(2026),
      );
      final u = t.copyWith(isCompleted: true, title: 'x');
      expect(u.isCompleted, true);
      expect(u.title, 'x');
      expect(u.id, 'a');
      expect(u.subtasks, t.subtasks);
    });
  });
}
