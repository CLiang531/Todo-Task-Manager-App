import 'package:flutter/material.dart';

import 'package:task_manager/components/task.dart';
import 'package:task_manager/components/task_card.dart';
import 'add_task.dart';

import 'package:task_manager/firebase/database.dart';

class TaskScreen extends StatefulWidget {
  final String userId;
  const TaskScreen({super.key, required this.userId});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final db = Database();

  String? _selectedTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: StreamBuilder<List<String>>(
              stream: db.getTagsStream(widget.userId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final tags = snapshot.data!;

                // if the currently selected tag was deleted reset
                if (_selectedTag != null && !tags.contains(_selectedTag)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() => _selectedTag = null);
                    }
                  });
                }

                return DropdownButton<String>(
                  value: _selectedTag,
                  hint: const Text('Filter by tag'),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('All tasks'),
                    ),
                    ...tags.map(
                          (tag) => DropdownMenuItem<String>(
                        value: tag,
                        child: Text(tag),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedTag = value;
                    });
                  },
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Task>>(
              stream: (_selectedTag != null
                  ? db.getTasksByTag(widget.userId, _selectedTag!)
                  : db.getTasks(widget.userId)
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: Text('No data yet'));
                }

                final tasks = snapshot.data!;
                if (tasks.isEmpty) {
                  return const Center(child: Text('No tasks yet'));
                }
                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(userId: widget.userId, task: task);
                  },
                );
              },
            ),
          ),
        ]
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTaskScreen(userId: widget.userId)),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}