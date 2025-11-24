import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:test/test.dart';

void main() {
  group('TaskManager', () {
    test('add, find and remove tasks', () {
      final manager = TaskManager();

      final t1 = Task(id: '1', title: 'Test Task 1');
      final added = manager.addTask(t1);
      expect(added, isTrue);

      final found = manager.findTaskById('1');
      expect(found, isNotNull);
      expect(found!.title, equals('Test Task 1'));

      final removed = manager.removeTask('1');
      expect(removed, isTrue);
      expect(manager.findTaskById('1'), isNull);
    });

    test('task statistics update correctly', () {
      final manager = TaskManager();
      manager.addTask(Task(id: 'a', title: 'A'));
      manager.addTask(Task(id: 'b', title: 'B'));
      manager.addTask(Task(id: 'c', title: 'C', isCompleted: true));

      final stats = manager.getTaskStats();
      expect(stats['total'], equals(3));
      expect(stats['pending'], equals(2));
      expect(stats['completed'], equals(1));
    });
  });
}
