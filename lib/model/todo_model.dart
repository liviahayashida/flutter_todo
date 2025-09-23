class TodoModel {
  String uuid;
  String title;
  bool isDone;
  DateTime? reminder;
  TodoModel({
    required this.title,
    this.isDone = false,
    required this.uuid,
    this.reminder,
  });

  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'title': title,
      'completed': isDone ? 1 : 0,
      'reminder': reminder?.toIso8601String(),
    };
  }

  TodoModel.fromMap(Map<String, dynamic> map)
    : uuid = map['uuid'],
      title = map['title'],
      isDone = map['completed'] == 1,
      reminder = map['reminder'] != null
          ? DateTime.parse(map['reminder'])
          : null;
}
