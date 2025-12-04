import 'package:flutter/material.dart';
import '../components/card.dart';
import '../services/hive_service.dart';
import '../models/task_model.dart';

class CompletedTaskPage extends StatefulWidget {
  const CompletedTaskPage({super.key});

  @override
  State<CompletedTaskPage> createState() => _CompletedTaskPageState();
}

class _CompletedTaskPageState extends State<CompletedTaskPage> {
  List<TaskModel> allTasks = [];
  List<TaskModel> completedTasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadTasks(); // This will refresh data when switching tabs
  }

  void _loadTasks() {
    setState(() {
      allTasks = HiveService.getAllTasks();
      completedTasks = allTasks.where((task) => task.isCompleted).toList();
      
      // Sort completed tasks by priority (High first, then Normal)
      completedTasks.sort((a, b) {
        if (a.priority != b.priority) {
          return a.priority == "High" ? -1 : 1;
        }
        return 0;
      });
    });
  }

  void _updateTaskStatus(int originalIndex, bool isCompleted) async {
    allTasks[originalIndex].isCompleted = isCompleted;
    await HiveService.updateTask(originalIndex, allTasks[originalIndex]);
    _loadTasks(); // Refresh the list
  }

  void _deleteTask(int originalIndex) async {
    await HiveService.deleteTask(originalIndex);
    _loadTasks(); // Refresh the list
  }

  @override
  Widget build(BuildContext context) {
    // ADD THIS EMPTY STATE CHECK:
    if (completedTasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 20),
            Text(
              'NO COMPLETED TASKS YET',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check the All Tasks page to complete some tasks',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Create TaskCard widgets for completed tasks (sorted by priority)
    List<Widget> completedTaskCards = [];
    
    for (TaskModel task in completedTasks) {
      // Find the original index in the all tasks list for callbacks
      int originalIndex = allTasks.indexWhere((t) => 
        t.title == task.title && 
        t.description == task.description &&
        t.createdAt == task.createdAt
      );
      
      completedTaskCards.add(
        TaskCard(
          key: ValueKey("${task.title}_${task.description}_${task.isCompleted}_${task.priority}"),
          title: task.title,
          description: task.description,
          isCompleted: task.isCompleted,
          priority: task.priority,
          onStatusChanged: (isCompleted) => _updateTaskStatus(originalIndex, isCompleted),
          onDelete: () => _deleteTask(originalIndex),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Column(
              children: [Text('COMPLETED TASKS', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),SizedBox(height: 10),
               ...completedTaskCards],
            ),
          ),
        ),
      ),
    );
  }
}