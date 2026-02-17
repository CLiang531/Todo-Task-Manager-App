import 'package:flutter/material.dart';

import 'package:task_manager/components/styles.dart';
import 'package:task_manager/components/task.dart';
import 'package:task_manager/screens/add_task.dart';

import 'package:task_manager/firebase/database.dart';

class DisplayTask extends StatelessWidget {
  final String taskId;
  final String userId;
  final db = Database();

  DisplayTask({super.key, required this.taskId, required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Task>(
      stream: db.getTaskStream(userId, taskId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: Text('Task not found')),
          );
        }

        final task = snapshot.data!;

        return Scaffold(
          appBar: AppBar(title: Text(task.title)),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.dueDate == null
                        ? 'Undated'
                        : 'Due: ${task.dueDate!.month}/${task.dueDate!.day}/${task.dueDate!.year}',
                  ),
                  SizedBox(height: componentPadding),
                  Text('Description:', style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(height: smallPadding),
                  Text(task.description.isEmpty ? 'N/A' : task.description),
                  SizedBox(height: componentPadding),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tags:', style: Theme.of(context).textTheme.bodyMedium),
                      SizedBox(height: smallPadding),
                      task.tags.isEmpty
                          ? const Text('No tags')
                          : Wrap(
                        spacing: smallPadding,
                        runSpacing: smallPadding,
                        children: task.tags.map((tag) {
                          final color = Colors.primaries[tag.hashCode % Colors.primaries.length];
                          return Chip(
                            backgroundColor: color,
                            label: Text(tag, style: TextStyle(color: Colors.black)),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  SizedBox(height: componentPadding),
                  ElevatedButton(
                    onPressed: () {
                      db.deleteTask(userId, task.id);
                      Navigator.pop(context);
                    },
                    child: const Text('Mark Done'),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddTaskScreen(userId: userId, editTask: task)),
              );
            },
            child: const Icon(Icons.edit),
          ),
        );
      },
    );
  }
}
