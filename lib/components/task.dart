class Task {
  final String? id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final List<String> tags;

  const Task({
    this.id,
    required this.title,
    required this.description,
    this.dueDate,
    this.tags = const [],
  });
}
