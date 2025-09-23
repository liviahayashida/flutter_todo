import '../model/todo_model.dart';

/// Interface abstrata para o repositório de todos
/// Define os métodos que devem ser implementados por qualquer repositório
abstract class TodoRepository {
  /// Insere um novo todo e retorna o ID gerado
  Future<int> insertTodo(TodoModel todo);

  /// Busca todos os todos salvos
  Future<List<TodoModel>> getTodos();

  /// Atualiza um todo existente
  Future<int> updateTodo(TodoModel todo);

  /// Remove um todo pelo ID
  Future<int> deleteTodo(int id);

  /// Fecha a conexão/recursos do repositório
  Future<void> close();
}
