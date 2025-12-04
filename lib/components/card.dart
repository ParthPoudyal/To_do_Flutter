import 'package:flutter/material.dart';
import 'dart:async';

class TaskCard extends StatefulWidget {
  final String title;
  final String description;
  final bool isCompleted;
  final String? priority;
  final Function(bool)? onStatusChanged;
  final VoidCallback? onDelete;

  const TaskCard({
    super.key,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.priority,
    this.onStatusChanged,
    this.onDelete,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  late bool isCompleted;
  int _tapCount = 0;
  Timer? _doubleTapTimer;

  @override
  void initState() {
    super.initState();
    isCompleted = widget.isCompleted;
  }

  @override
  void didUpdateWidget(TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isCompleted != widget.isCompleted) {
      setState(() {
        isCompleted = widget.isCompleted;
      });
    }
  }

  void _handleTap() {
    _tapCount++;
    
    if (_tapCount == 1) {
      _doubleTapTimer = Timer(const Duration(milliseconds: 300), () {
        _tapCount = 0;
      });
    } else if (_tapCount == 2) {
      _doubleTapTimer?.cancel();
      _toggleStatus();
      _tapCount = 0;
    }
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
        Timer(const Duration(seconds: 2), () {
          if (mounted && Navigator.of(context).canPop()) {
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
                    color: Theme.of(context).colorScheme.primary,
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
    return Dismissible(
      key: Key(widget.title + widget.description),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        constraints: const BoxConstraints(minHeight: 150),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 224, 231, 231),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.delete,
          color: Theme.of(context).colorScheme.primary,
          size: 32,
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Delete Task'),
              content: const Text('Are you sure you want to delete this task?' , style: TextStyle(fontSize: 18),),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel', style: TextStyle(fontSize: 18),),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Delete', style: TextStyle(color: Colors.red, fontSize: 18)),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        _deleteTask();
      },
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 150),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Card(
            margin: EdgeInsets.zero,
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
                    top: 18,
                    right: 20,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 57, 57, 57),
                        borderRadius: BorderRadius.circular(8),                        
                      ),
                      padding: const EdgeInsets.all(4),
                      child:Icon(
                            Icons.star,
                            color: Theme.of(context).colorScheme.secondary,
                            size: 24,
                          )
                                               
                      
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
    _doubleTapTimer?.cancel();
    super.dispose();
  }
}