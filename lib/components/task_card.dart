import 'package:flutter/material.dart';

import 'task.dart';
import 'styles.dart';
import 'package:task_manager/screens/display_task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final String userId;

  const TaskCard({super.key, required this.task, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        title: Text(task.title, style: Theme.of(context).textTheme.bodyLarge),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: smallPadding),
              Text(
                task.dueDate == null? 'Undated' : 'Due: ${task.dueDate!.month}/${task.dueDate!.day}/${task.dueDate!.year}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: smallPadding),
              if (task.tags.isNotEmpty)
                Wrap(
                  spacing: smallPadding,
                  runSpacing: smallPadding,
                  children: task.tags.map((tag) {
                    final color = Colors.primaries[tag.hashCode % Colors.primaries.length];
                    return Chip(
                      backgroundColor: color,
                      label: Text(tag, style: Theme.of(context).textTheme.bodySmall),
                    );
                  }).toList(),
                ),
            ],
          ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DisplayTask(userId: userId, taskId: task.id!),
            ),
          );
        }
      ),
    );
  }
}
