import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../model/todo_model.dart';
import 'todo_repository.dart';

/// Implementação do repositório usando SQLite
/// Ideal para aplicações mobile e desktop
class SQLiteTodoRepository implements TodoRepository {
  Database? _database;

  /// Getter para obter a instância do banco de dados
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('todos.db');
    return _database!;
  }

  /// Inicializa o banco de dados SQLite
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  /// Cria as tabelas do banco de dados
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        isDone INTEGER NOT NULL,
        reminder TEXT
      )
    ''');
  }

  @override
  Future<int> insertTodo(TodoModel todo) async {
    final db = await database;
    return await db.insert('todos', todo.toMap());
  }

  @override
  Future<List<TodoModel>> getTodos() async {
    final db = await database;
    final result = await db.query('todos', orderBy: 'id DESC');
    return result.map((json) => TodoModel.fromMap(json)).toList();
  }

  @override
  Future<int> updateTodo(TodoModel todo) async {
    final db = await database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  @override
  Future<int> deleteTodo(int id) async {
    final db = await database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
