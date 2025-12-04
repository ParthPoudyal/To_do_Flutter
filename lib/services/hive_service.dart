import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class HiveService {
  static const String _boxName = 'tasks';
  static Box<TaskModel>? _box;

  // Initialize Hive
  static Future<void> initHive() async {
    await Hive.initFlutter();
    Hive.registerAdapter(TaskModelAdapter());
    _box = await Hive.openBox<TaskModel>(_boxName);
  }

  // Get box
  static Box<TaskModel> get box {
    if (_box == null) {
      throw Exception('Hive not initialized. Call initHive() first.');
    }
    return _box!;
  }

  // Add task
  static Future<void> addTask(TaskModel task) async {
    await box.add(task);
  }

  // Get all tasks
  static List<TaskModel> getAllTasks() {
    return box.values.toList();
  }

  // Update task
  static Future<void> updateTask(int index, TaskModel task) async {
    await box.putAt(index, task);
  }

  // Delete task
  static Future<void> deleteTask(int index) async {
    await box.deleteAt(index);
  }

  // Clear all tasks
  static Future<void> clearAllTasks() async {
    await box.clear();
  }
}