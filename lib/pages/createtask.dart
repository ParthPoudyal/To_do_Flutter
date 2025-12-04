import 'package:flutter/material.dart';
import '../services/hive_service.dart';
import '../models/task_model.dart';
import 'package:google_fonts/google_fonts.dart';

class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({super.key});

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isCompleted = false;
  String _priority = 'Normal'; // Default priority

  void _createTask() async {
    if (_formKey.currentState!.validate()) {
      // Create new TaskModel
      TaskModel newTask = TaskModel(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? "No description provided"
            : _descriptionController.text.trim(),
        isCompleted: _isCompleted,
        priority: _priority,
        createdAt: DateTime.now(),
      );

      // Add task to Hive
      await HiveService.addTask(newTask);

      // Clear form after creation
      _titleController.clear();
      _descriptionController.clear();
      setState(() {
        _isCompleted = false;
        _priority = 'Normal'; // Reset to default
      });

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Task created successfully!'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView( // Add this wrapper
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                // Title Section
                Center(
                  child: Text(
                    'CREATE NEW TASK',
                    style: TextStyle(
                      fontSize: 24,
                      fontFamily: GoogleFonts.titilliumWeb().fontFamily,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Title Input (Required)
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Task Title *',
                    hintText: 'Enter task title',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Description Input (Optional)
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Enter task description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 20),

                // Priority Dropdown
                DropdownButtonFormField<String>(
                  value: _priority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.priority_high),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'Normal',
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: Theme.of(context).colorScheme.primary, size: 12),
                          const SizedBox(width: 8),
                          const Text('Normal'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'High',
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: const Color.fromARGB(255, 116, 37, 32), size: 12),
                          const SizedBox(width: 8),
                          const Text('High Priority'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (String? value) {
                    setState(() {
                      _priority = value ?? 'Normal';
                    });
                  },
                ),
                const SizedBox(height: 30),

                // Completion Status Radio Buttons
                const Text(
                  'Task Status:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Not Completed'),
                        value: false,
                        groupValue: _isCompleted,
                        onChanged: (bool? value) {
                          setState(() {
                            _isCompleted = value ?? false;
                          });
                        },
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Completed'),
                        value: true,
                        groupValue: _isCompleted,
                        onChanged: (bool? value) {
                          setState(() {
                            _isCompleted = value ?? false;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Create Task Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _createTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Create Task',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20), // Add extra bottom padding for better scroll experience
              ],
            ),
          ),
        ),
      ),
    );
  }
}