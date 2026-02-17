import 'package:flutter/material.dart';

import 'package:task_manager/components/styles.dart';
import 'package:task_manager/components/task.dart';
import 'package:task_manager/firebase/database.dart';

class AddTaskScreen extends StatefulWidget {
  final String userId;
  final Task? editTask;
  const AddTaskScreen({super.key, required this.userId, this.editTask});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TextEditingController _tagController = TextEditingController();

  final db = Database();
  final _formKey = GlobalKey<FormState>();
  String? _title;
  String? _description;
  DateTime? _dueDate;

  List<String> _selectedTags = [];

  @override
  void initState() {
    super.initState();

    if(widget.editTask != null) {
      _title = widget.editTask?.title;
      _description = widget.editTask?.description;
      _dueDate = widget.editTask?.dueDate;
      _selectedTags = List<String>.from(widget.editTask!.tags);
    }
  }

  void _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
      lastDate: DateTime(DateTime.now().year + 100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      if(widget.editTask == null) {
        final task = Task(
          title: _title!,
          description: _description ?? '',
          dueDate: _dueDate,
          tags: _selectedTags,
        );
        db.addTask(widget.userId, task);
      }
      else {
        final task = Task(
          id: widget.editTask?.id,
          title: _title!,
          description: _description ?? '',
          dueDate: _dueDate,
          tags: _selectedTags,
        );
        db.updateTask(widget.userId, task);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editTask == null ? 'Add Task' : 'Edit Task'),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Title:', style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(width: horizontalPadding),
                  Expanded(
                    child: TextFormField(
                      initialValue: _title,
                      validator: (value) =>
                      value == null || value.isEmpty ? 'Enter a title' : null,
                      onSaved: (value) => _title = value,
                    ),
                  ),
                ],
              ),
              SizedBox(height: componentPadding),
              Text('Description:', style: Theme.of(context).textTheme.bodyLarge),
              SizedBox(height: smallPadding),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(
                  hintText: 'Enter description here',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
                onSaved: (value) => _description = value,
              ),
              SizedBox(height: componentPadding),
              Row(
                children: [
                  Text(
                    _dueDate == null
                        ? 'Due Date:'
                        : 'Due Date: ${_dueDate!.month}/${_dueDate!.day}/${_dueDate!.year}',
                  ),
                  SizedBox(width: horizontalPadding),
                  ElevatedButton(
                    onPressed: () => _pickDate(context),
                    child: const Text('Pick Date'),
                  ),
                ],
              ),
              SizedBox(height: componentPadding),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tags:', style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(height: smallPadding),
                  StreamBuilder<List<String>>(
                    stream: db.getTagsStream(widget.userId),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }

                      final tags = snapshot.data!;

                      final availableTags = [
                        ...tags,
                        ..._selectedTags.where((t) => !tags.contains(t)),
                      ];

                      return Wrap(
                        spacing: smallPadding,
                        children: availableTags.map((tag) {
                          final displayTag = db.displayTag(tag);
                          final isSelected = _selectedTags.contains(displayTag);
                          return ChoiceChip(
                            label: Text(displayTag),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedTags.add(displayTag);
                                } else {
                                  _selectedTags.remove(displayTag);
                                }
                              });
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                  SizedBox(height: smallPadding),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tagController,
                          decoration: InputDecoration(
                            hintText: 'New tag',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(width: horizontalPadding),
                      ElevatedButton(
                        onPressed: () async {
                          final newTag = db.displayTag(_tagController.text);
                          if (newTag.isEmpty) return;

                          await db.addTag(widget.userId, newTag);

                          setState(() {
                            _selectedTags.add(newTag);
                            _tagController.clear();
                          });
                        },
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: componentPadding),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: _saveTask,
                    child: Text(widget.editTask == null ? 'Save Task' : 'Update Task'),
                  ),
                  SizedBox(width: horizontalPadding),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, null);
                    },
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
