import '../model/todo_model.dart';
import '../repository/todo_repository.dart';
import '../repository/todo_repository_factory.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  late final TodoRepository _repository;

  DatabaseHelper._init() {
    _repository = TodoRepositoryFactory.create();
  }

  Future<int> insertTodo(TodoModel todo) async {
    return await _repository.insertTodo(todo);
  }

  Future<List<TodoModel>> getTodos() async {
    return await _repository.getTodos();
  }

  Future<int> updateTodo(TodoModel todo) async {
    return await _repository.updateTodo(todo);
  }

  Future<int> deleteTodo(int id) async {
    return await _repository.deleteTodo(id);
  }

  Future<void> close() async {
    await _repository.close();
  }
}
