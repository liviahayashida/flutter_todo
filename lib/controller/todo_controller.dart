import 'package:flutter/material.dart';
import 'package:flutter_todo/model/todo_model.dart';
import 'package:flutter_todo/repository/todo_repository.dart';
import 'package:flutter_todo/repository/todo_repository_factory.dart';
import 'package:flutter_todo/service/notification_service.dart';

class TodoController extends ChangeNotifier {
  List<TodoModel> _todos = [];
  List<TodoModel> get todos => _todos;
  final TodoRepository _repository = TodoRepositoryFactory.create();
  final NotificationService _notificationService = NotificationService();

  Future<void> loadTodos() async {
    _todos = await _repository.getTodos();
    notifyListeners();
  }

  Future<void> addTodo(TodoModel todo) async {
    await _repository.insertTodo(todo);
    await loadTodos();

    // Agendar notificação se houver reminder
    // Buscar o todo recém-criado para obter o ID
    if (todo.reminder != null) {
      final createdTodo = _todos.lastWhere(
        (t) =>
            t.title == todo.title &&
            t.reminder == todo.reminder &&
            t.description == todo.description,
      );
      if (createdTodo.id != null) {
        await _scheduleNotificationForTodo(createdTodo);
      }
    }
  }

  Future<void> updateTodoAt(TodoModel todo) async {
    // Cancelar notificação anterior se existir
    if (todo.id != null) {
      await _notificationService.cancelNotification(todo.id!);
    }

    await _repository.updateTodo(todo);
    await loadTodos();

    // Agendar nova notificação se houver reminder e não estiver concluído
    if (todo.reminder != null && todo.id != null && !todo.isDone) {
      await _scheduleNotificationForTodo(todo);
    }
  }

  Future<void> toggleTodoAt(int index) async {
    _todos[index].isDone = !_todos[index].isDone;
    await updateTodoAt(_todos[index]);
  }

  Future<void> removeTodoAt(int index) async {
    final todoId = _todos[index].id!;

    // Cancelar notificação antes de remover
    await _notificationService.cancelNotification(todoId);

    await _repository.deleteTodo(todoId);
    await loadTodos();
  }

  Future<void> _scheduleNotificationForTodo(TodoModel todo) async {
    if (todo.reminder == null || todo.id == null) return;

    await _notificationService.scheduleNotification(
      id: todo.id!,
      title: 'Lembrete de Tarefa',
      body: todo.title,
      scheduledDate: todo.reminder!,
    );
  }
}
