import 'package:flutter/material.dart';
import 'package:flutter_todo/model/todo_model.dart';
import 'package:flutter_todo/service/database_helper.dart';

class TodoController extends ChangeNotifier {
  List<TodoModel> _todos = [];
  List<TodoModel> get todos => _todos;

  Future<void> loadTodos() async {
    _todos = await DatabaseHelper.instance.getTodos();
    notifyListeners();
  }

  Future<void> addTodo(TodoModel todo) async {
    await DatabaseHelper.instance.insertTodo(todo);
    await loadTodos();
  }

  Future<void> updateTodoAt(TodoModel todo) async {
    await DatabaseHelper.instance.updateTodo(todo);
    await loadTodos();
  }

  Future<void> toggleTodoAt(int index) async {
    _todos[index].isDone = !_todos[index].isDone;
    await updateTodoAt(_todos[index]);
  }

  Future<void> removeTodoAt(int index) async {
    await DatabaseHelper.instance.deleteTodo(_todos[index].id!);
    await loadTodos();
  }
}
