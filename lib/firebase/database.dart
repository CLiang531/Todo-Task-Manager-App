import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_manager/components/task.dart';

class Database {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Map<String, dynamic> _taskToMap(Task task) {
    return {
      'title': task.title,
      'description': task.description,
      'dueDate': task.dueDate == null? null : Timestamp.fromDate(task.dueDate!),
      'tags': task.tags,
    };
  }

  Task _mapToTask(dynamic source) {
    late final Map<String, dynamic> data;
    late final String id;

    if (source is DocumentSnapshot<Map<String, dynamic>>) {
      data = source.data()!;
      id = source.id;
    } else if (source is Map<String, dynamic>) {
      data = source;
      id = data['id'] ?? '';
    } else {
      throw ArgumentError('Unsupported type for _mapToTask');
    }

    return Task(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      dueDate: data['dueDate'] != null
          ? (data['dueDate'] as Timestamp).toDate()
          : DateTime.now(),
      tags: data['tags'] != null ? List<String>.from(data['tags']) : [],
    );
  }

  Future<void> addTask(String userId, Task task) async {
    await _db.collection('users').doc(userId).collection('tasks').add(_taskToMap(task));
  }

  Stream<Task> getTaskStream(String userId, String taskId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .doc(taskId)
        .snapshots()
        .map((doc) => _mapToTask(doc.data()!..['id'] = doc.id));
  }

  Stream<List<Task>> getTasks(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .orderBy('dueDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(_mapToTask).toList(),
    );
  }

  Future<void> updateTask(String userId, Task task) async {
    assert(task.id != null, 'Task ID must not be null when updating');
    await _db.collection('users').doc(userId).collection('tasks').doc(task.id).update(_taskToMap(task));
  }

  Future<void> deleteTask(String userId, String? taskId) async {
    if(taskId != null) {
      await _db
          .collection('users')
          .doc(userId)
          .collection('tasks')
          .doc(taskId)
          .delete();
    }
  }

  // keep list of tags to be reused for categorizing the tasks
  String normalizeTag(String input) {
    return input.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  String displayTag(String input) {
    return input.trim().toUpperCase();
  }

  Stream<List<String>> getTagsStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('tags')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => doc.id).toList());
  }

  Future<void> addTag(String userId, String rawTag) async {
    final normalized = normalizeTag(rawTag);
    final display = displayTag(rawTag);
    if (normalized.isEmpty) return;

    await _db
        .collection('users')
        .doc(userId)
        .collection('tags')
        .doc(normalized)
        .set({
      'label': display,
    });
  }

  Future<void> deleteTag(String userId, String tagToDelete) async {
    final normalized = normalizeTag(tagToDelete);
    // get tasks
    final tasksSnapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .get();
    // remove tag from tasks
    for (final doc in tasksSnapshot.docs) {
      final data = doc.data();
      final tags = List<String>.from(data['tags'] ?? []);
      if (tags.contains(tagToDelete)) {
        tags.remove(tagToDelete);
        await doc.reference.update({'tags': tags});
      }
    }
    // delete tag from list
    await _db
        .collection('users')
        .doc(userId)
        .collection('tags')
        .doc(normalized)
        .delete();
  }

  Stream<List<Task>> getTasksByTag(String userId, String tag) {
    final normalized = normalizeTag(tag);

    return _db
        .collection('users')
        .doc(userId)
        .collection('tasks')
        .where('tags', arrayContains: normalized)
        .orderBy('dueDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(_mapToTask).toList(),
    );
  }
}
