import 'package:flutter/material.dart';
import '../components/card.dart';
import '../services/hive_service.dart';
import '../models/task_model.dart';

class AllTaskPage extends StatefulWidget {
  const AllTaskPage({super.key});

  @override
  State<AllTaskPage> createState() => _AllTaskPageState();
}

class _AllTaskPageState extends State<AllTaskPage> {
  List<TaskModel> tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _loadTasks() {
    setState(() {
      tasks = HiveService.getAllTasks();
    });
  }

  void _updateTaskStatus(int index, bool isCompleted) async {
    tasks[index].isCompleted = isCompleted;
    await HiveService.updateTask(index, tasks[index]);
    _loadTasks(); // Refresh the list
  }

  void _deleteTask(int index) async {
    await HiveService.deleteTask(index);
    _loadTasks(); // Refresh the list
  }

  @override
  Widget build(BuildContext context) {
    // Sort tasks with priority: incomplete first, then by priority (High first), then completed last
    List<TaskModel> sortedTasks = List.from(tasks);
    sortedTasks.sort((a, b) {
      // First sort by completion status: incomplete (false) first, completed (true) last
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      
      // If both have same completion status, sort by priority within that group
      // High priority comes before Normal priority
      if (a.priority != b.priority) {
        return a.priority == "High" ? -1 : 1;
      }
      
      // If both have same completion status and priority, maintain original order
      return 0;
    });

    // Create TaskCard widgets for all tasks (sorted)
    List<Widget> allTaskCards = [];
    
    for (int i = 0; i < sortedTasks.length; i++) {
      // Find the original index in the tasks list for callbacks
      int originalIndex = tasks.indexWhere((task) => 
        task.title == sortedTasks[i].title && 
        task.description == sortedTasks[i].description &&
        task.createdAt == sortedTasks[i].createdAt
      );

      allTaskCards.add(
        TaskCard(
          key: ValueKey("${sortedTasks[i].title}_${sortedTasks[i].description}_${sortedTasks[i].isCompleted}_${sortedTasks[i].priority}"),
          title: sortedTasks[i].title,
          description: sortedTasks[i].description,
          isCompleted: sortedTasks[i].isCompleted,
          priority: sortedTasks[i].priority,
          onStatusChanged: (isCompleted) => _updateTaskStatus(originalIndex, isCompleted),
          onDelete: () => _deleteTask(originalIndex),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Center(
          child: Column(
            children: allTaskCards,
          ),
        ),
      ),
    );
  }
}