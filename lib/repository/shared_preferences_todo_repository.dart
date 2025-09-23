import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/todo_model.dart';
import 'todo_repository.dart';

/// Implementação do repositório usando SharedPreferences
/// Ideal para aplicações web onde SQLite não está disponível
class SharedPreferencesTodRepository implements TodoRepository {
  SharedPreferences? _prefs;
  static const String _todosKey = 'todos_list';
  static const String _counterKey = 'todos_counter';

  /// Getter para obter a instância do SharedPreferences
  Future<SharedPreferences> get preferences async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  @override
  Future<int> insertTodo(TodoModel todo) async {
    final prefs = await preferences;
    final todos = await getTodos();

    // Gera um novo ID único
    int counter = prefs.getInt(_counterKey) ?? 0;
    counter++;
    await prefs.setInt(_counterKey, counter);

    // Cria um novo todo com o ID gerado
    final newTodo = todo.copyWith(id: counter);
    todos.add(newTodo);

    // Salva a lista atualizada no SharedPreferences
    await _saveTodos(todos);

    return counter;
  }

  @override
  Future<List<TodoModel>> getTodos() async {
    final prefs = await preferences;
    final todosString = prefs.getString(_todosKey);

    // Se não há dados salvos, retorna lista vazia
    if (todosString == null) {
      return [];
    }

    try {
      // Decodifica o JSON e converte para lista de TodoModel
      final List<dynamic> todosJson = jsonDecode(todosString);
      final todos = todosJson.map((json) => TodoModel.fromMap(json)).toList();

      // Ordena por ID decrescente (mais recentes primeiro)
      todos.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));

      return todos;
    } catch (e) {
      // Em caso de erro na decodificação, retorna lista vazia
      print('Erro ao decodificar todos do SharedPreferences: $e');
      return [];
    }
  }

  @override
  Future<int> updateTodo(TodoModel todo) async {
    final todos = await getTodos();

    // Procura o índice do todo a ser atualizado
    final index = todos.indexWhere((t) => t.id == todo.id);
    if (index == -1) {
      return 0; // Todo não encontrado
    }

    // Atualiza o todo na lista
    todos[index] = todo;

    // Salva a lista atualizada
    await _saveTodos(todos);

    return 1; // Sucesso
  }

  @override
  Future<int> deleteTodo(int id) async {
    final todos = await getTodos();

    // Conta quantos todos existiam antes da remoção
    final initialLength = todos.length;

    // Remove o todo com o ID especificado
    todos.removeWhere((todo) => todo.id == id);

    // Verifica se algum todo foi removido
    if (todos.length == initialLength) {
      return 0; // Todo não encontrado
    }

    // Salva a lista atualizada
    await _saveTodos(todos);

    return 1; // Sucesso
  }

  @override
  Future<void> close() async {
    // SharedPreferences não precisa ser fechado explicitamente
    // Apenas limpa a referência
    _prefs = null;
  }

  /// Método auxiliar para salvar a lista de todos no SharedPreferences
  Future<void> _saveTodos(List<TodoModel> todos) async {
    final prefs = await preferences;
    final todosJson = todos.map((t) => t.toMap()).toList();
    await prefs.setString(_todosKey, jsonEncode(todosJson));
  }
}
