import 'dart:io';

import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:task_manager/storage.dart';
// exceptions and result are available in lib if needed

// Main entry point for Task Manager application
Future<void> main(List<String> arguments) async {
  // Display welcome message
  print('Welcome to Task Manager CLI!');
  print('Dart version: ${getDartVersion()}');
  
  // Initialize application
  await runApp();
}

// Returns Dart runtime version information
String getDartVersion() {
  return 'Dart ${Platform.version.split(' ')[0]}';
}

// Main application logic
Future<void> runApp() async {
  print('Task Manager - Main Menu');
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  // Load saved tasks if any
  final existing = await storage.loadTasks();
  for (var t in existing) {
    manager.addTask(t);
  }

  while (true) {
    final stats = manager.getTaskStats();
    print('\n--- TASK MANAGER - MAIN MENU');
    print('Stats: ${stats['total']} total | ${stats['pending']} pending | ${stats['completed']} completed');
    print('');
    print('1. Create New Task');
    print('2. Read/View All Tasks');
    print('3. Update Task');
    print('4. Delete Task');
    print('5. Complete Task');
    print('6. Search Task by ID');
    print('7. Save Tasks');
    print('0. Exit');
    stdout.write('\nChoose option: ');

    final choice = stdin.readLineSync();
    if (choice == null) break;
    switch (choice.trim()) {
      case '1':
        await _createTask(manager);
        break;
      case '2':
        _viewAllTasks(manager);
        break;
      case '3':
        await _updateTask(manager);
        break;
      case '4':
        _deleteTask(manager);
        break;
      case '5':
        _completeTask(manager);
        break;
      case '6':
        _searchTaskById(manager);
        break;
      case '7':
        final ok = await storage.saveTasks(manager.allTasks);
        print(ok ? 'Saved' : 'Save failed');
        break;
      case '0':
        print('Exiting...');
        return;
      default:
        print('Invalid option');
    }
  }
}

Future<void> _createTask(TaskManager manager) async {
  stdout.write('id: ');
  final id = stdin.readLineSync() ?? '';
  stdout.write('title: ');
  final title = stdin.readLineSync() ?? '';
  stdout.write('description (optional): ');
  final desc = stdin.readLineSync() ?? '';
  stdout.write('dueDate (YYYY-MM-DD) (optional): ');
  final due = stdin.readLineSync();
  DateTime? dueDate;
  if (due != null && due.isNotEmpty) {
    try {
      dueDate = DateTime.parse(due);
    } catch (_) {
      print('Invalid date format, ignoring due date');
    }
  }
  final ok = manager.addTask(Task(id: id, title: title, description: desc, dueDate: dueDate));
  print(ok ? 'Task added' : 'Task id already exists');
}

void _viewAllTasks(TaskManager manager) {
  final all = manager.allTasks;
  if (all.isEmpty) {
    print('No tasks');
    return;
  }
  for (var t in all) {
    print('- ${t.id}: ${t.title} (${t.isCompleted ? 'Completed' : 'Pending'})');
  }
}

Future<void> _updateTask(TaskManager manager) async {
  stdout.write('id: ');
  final id = stdin.readLineSync() ?? '';
  final existing = manager.findTaskById(id);
  if (existing == null) {
    print('Task not found');
    return;
  }
  stdout.write('title [${existing.title}]: ');
  final title = stdin.readLineSync();
  stdout.write('description [${existing.description}]: ');
  final desc = stdin.readLineSync();
  stdout.write('dueDate (YYYY-MM-DD) [${existing.dueDate?.toIso8601String() ?? ''}]: ');
  final due = stdin.readLineSync();
  stdout.write('isCompleted (y/N) [${existing.isCompleted ? 'y' : 'N'}]: ');
  final comp = stdin.readLineSync();
  DateTime? dueDate;
  if (due != null && due.isNotEmpty) {
    try {
      dueDate = DateTime.parse(due);
    } catch (_) {
      print('Invalid date format, ignoring due date');
    }
  }
  final isComp = (comp != null && (comp.toLowerCase() == 'y' || comp.toLowerCase() == 'yes'));
  final updated = manager.updateTask(id,
      title: (title != null && title.isNotEmpty) ? title : null,
      description: (desc != null && desc.isNotEmpty) ? desc : null,
      dueDate: dueDate,
      isCompleted: comp != null && comp.isNotEmpty ? isComp : null);
  print(updated ? 'Task updated' : 'Failed to update task');
}

void _deleteTask(TaskManager manager) {
  stdout.write('id: ');
  final id = stdin.readLineSync() ?? '';
  final ok = manager.removeTask(id);
  print(ok ? 'Deleted' : 'Not found');
}

void _completeTask(TaskManager manager) {
  stdout.write('id: ');
  final id = stdin.readLineSync() ?? '';
  final t = manager.findTaskById(id);
  if (t == null) {
    print('Not found');
    return;
  }
  t.complete();
  print('Task marked completed');
}

void _searchTaskById(TaskManager manager) {
  stdout.write('id: ');
  final id = stdin.readLineSync() ?? '';
  final t = manager.findTaskById(id);
  if (t == null) {
    print('Not found');
  } else {
    print(t);
  }
}