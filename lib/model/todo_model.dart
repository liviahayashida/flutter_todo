class TodoModel {
  int? id;
  String title;
  bool isDone;
  DateTime? reminder;
  String? description;
  TodoModel({
    required this.title,
    this.description,
    this.isDone = false,
    this.id,
    this.reminder,
  });

  TodoModel copyWith({
    int? id,
    String? title,
    bool? isDone,
    String? description,
    DateTime? reminder,
  }) {
    return TodoModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      description: description ?? this.description,
      reminder: reminder ?? this.reminder,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone ? 1 : 0,
      'reminder': reminder?.toIso8601String(),
    };
  }

  TodoModel.fromMap(Map<String, dynamic> map)
    : id = map['id'],
      title = map['title'],
      isDone = map['isDone'] == 1,
      description = map['description'],
      reminder = map['reminder'] != null
          ? DateTime.parse(map['reminder'])
          : null;
}
