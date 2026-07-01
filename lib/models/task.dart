class Task {
  int? id;
  String description;
  DateTime dateTime;
  int priority;
  bool isCompleted;

  Task({
    this.id,
    required this.description,
    required this.dateTime,
    required this.priority,
    this.isCompleted = false,
  });

  // Transforma o Objeto Dart em um Map para salvar no SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'priority': priority,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      description: map['description'] as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
      priority: map['priority'] as int,
      isCompleted: map['isCompleted'] == 1,
    );
  }
}
