import 'package:flutter/material.dart';
import 'dart:async';

class TaskCard extends StatefulWidget {
  final String title;
  final String description;
  final bool isCompleted;
  final String? priority; // Add priority property
  final Function(bool)? onStatusChanged;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.priority, // Add priority parameter
    this.onStatusChanged,
    this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  late bool isCompleted;
  Timer? _longPressTimer;

  @override
  void initState() {
    super.initState();
    isCompleted = widget.isCompleted;
  }

  @override
  void didUpdateWidget(TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update state when widget properties change
    if (oldWidget.isCompleted != widget.isCompleted) {
      isCompleted = widget.isCompleted;
    }
  }

  void _startLongPressTimer() {
    _longPressTimer = Timer(const Duration(milliseconds: 800), () {
      _deleteTask();
    });
  }

  void _cancelLongPressTimer() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  void _toggleStatus() {
    setState(() {
      isCompleted = !isCompleted;
    });
    
    if (isCompleted) {
      _showCompletionAlert();
    }
    
    if (widget.onStatusChanged != null) {
      widget.onStatusChanged!(isCompleted);
    }
  }

  void _deleteTask() {
    if (widget.onDelete != null) {
      widget.onDelete!();
    }
  }

  void _showCompletionAlert() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        // Auto-close after 1 second
        Timer(const Duration(seconds: 1), () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        });
        
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          content: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                  size: 60,
                ),
                const SizedBox(height: 16),
                Text(
                  'Task Completed!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.primary
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
      return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 150
        ),
        child: GestureDetector(
          onDoubleTap: _toggleStatus,
          onTapDown: (_) => _startLongPressTimer(),
          onTapUp: (_) => _cancelLongPressTimer(),
          onTapCancel: () => _cancelLongPressTimer(),
          child: Card(
            color: isCompleted ? Colors.green[100] : const Color.fromARGB(255, 255, 239, 195),
            child: Stack( 
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 18,
                          decoration: isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.priority == 'High')
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 2,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.star,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _longPressTimer?.cancel();
    super.dispose();
  }
}