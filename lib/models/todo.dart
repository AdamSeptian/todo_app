class Todo {
  final int id;
  final String title;
  final bool isDone;
  final String? description;
  final String? deadline;

  Todo({
    required this.id,
    required this.title,
    this.isDone = false,
    this.description,
    this.deadline,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'],
      title: json['title'],
      isDone: json['is_done'] ?? false,
      description: json['description'],
      deadline: json['deadline'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'is_done': isDone,
      'description': description,
      'deadline': deadline,
    };
  }
}