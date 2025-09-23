import 'package:flutter/material.dart';
import 'package:flutter_todo/model/todo_model.dart';
import 'package:uuid/uuid.dart';

class TodoController extends ChangeNotifier {
  final List<TodoModel> _todos = [];
  List<TodoModel> get todos => _todos;

  final Uuid _uuid = const Uuid();

  void addTodo(String title, DateTime? reminder) {
    _todos.add(
      TodoModel(title: title, uuid: _uuid.v4(), reminder: reminder),
    );
    notifyListeners();
  }

  void editTodoAt(int index, String newTodo) {
    _todos[index] = TodoModel(
      title: newTodo,
      uuid: _todos[index].uuid,
      isDone: _todos[index].isDone,
      reminder: _todos[index].reminder,
    );
    notifyListeners();
  }

  void toggleTodoAt(int index) {
    _todos[index].isDone = !_todos[index].isDone;
    notifyListeners();
  }

  void removeTodoAt(int index) {
    _todos.removeAt(index);
    notifyListeners();
  }
}
