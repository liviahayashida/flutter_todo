# Aula Flutter: APIs e Persistência de Dados

## 4. APIs

### 4.1 Push Notifications

Push Notifications são mensagens enviadas de um servidor para um dispositivo móvel, mesmo quando o aplicativo não está em execução. No Flutter, utilizamos principalmente o Firebase Cloud Messaging (FCM) para implementar essa funcionalidade.

#### 4.1.1 Conceitos Fundamentais

**O que são Push Notifications?**
- Mensagens enviadas remotamente para dispositivos
- Funcionam mesmo com o app fechado
- Permitem engajamento e retenção de usuários
- Podem conter texto, imagens, ações e dados customizados

**Tipos de Notificações:**
1. **Notification Messages**: Exibidas automaticamente pelo sistema
2. **Data Messages**: Processadas pelo aplicativo
3. **Mixed Messages**: Combinação dos dois tipos

#### 4.1.2 Firebase Cloud Messaging (FCM)

**Configuração Inicial:**

```yaml
# pubspec.yaml
dependencies:
  firebase_core: ^2.24.2
  firebase_messaging: ^14.7.10
  flutter_local_notifications: ^16.3.2
```

**Estrutura de Implementação:**

```dart
// notification_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = 
      FlutterLocalNotificationsPlugin();

  // Inicialização do serviço
  static Future<void> initialize() async {
    // Solicitar permissões
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Configurar notificações locais
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(initializationSettings);
  }

  // Obter token do dispositivo
  static Future<String?> getToken() async {
    return await _firebaseMessaging.getToken();
  }

  // Configurar listeners
  static void configureListeners() {
    // App em foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
    });

    // App em background/terminado
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationTap(message);
    });
  }

  // Exibir notificação local
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title,
      message.notification?.body,
      platformChannelSpecifics,
    );
  }

  // Tratar toque na notificação
  static void _handleNotificationTap(RemoteMessage message) {
    // Navegar para tela específica baseada nos dados da mensagem
    print('Notification tapped: ${message.data}');
  }
}
```

#### 4.1.3 Implementação no App Todo

**Casos de Uso para o Flutter Todo:**
- Lembrete de tarefas pendentes
- Notificação de deadlines próximos
- Confirmação de tarefas completadas
- Sincronização de dados entre dispositivos

**Exemplo de Integração:**

```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.initialize();
  
  // Configurar listener para quando app está terminado
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  
  runApp(MyApp());
}

// Handler para mensagens em background
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Background message: ${message.messageId}');
}

// todo_controller.dart
class TodoController {
  // Agendar notificação para lembrete
  Future<void> scheduleTaskReminder(Todo todo) async {
    if (todo.dueDate != null) {
      await NotificationService.scheduleNotification(
        id: todo.id,
        title: 'Lembrete de Tarefa',
        body: todo.title,
        scheduledDate: todo.dueDate!.subtract(Duration(hours: 1)),
      );
    }
  }
}
```

#### 4.1.4 Boas Práticas

1. **Permissões**: Sempre solicitar permissões adequadamente
2. **Frequência**: Não enviar notificações excessivas
3. **Relevância**: Personalizar conteúdo baseado no usuário
4. **Timing**: Considerar fuso horário e horários apropriados
5. **Fallback**: Implementar notificações locais como backup

---

## 5. Persistência de Dados em Dispositivos Móveis

A persistência de dados é fundamental para aplicações móveis, permitindo que informações sejam mantidas entre execuções do app e funcionem offline.

### 5.1 Armazenamento

#### 5.1.1 Armazenamento Interno

O armazenamento interno refere-se ao espaço privado do aplicativo, inacessível por outros apps e usuários.

**Características:**
- Privado e seguro
- Removido quando app é desinstalado
- Sempre disponível
- Limitado pelo espaço do dispositivo

**Tipos de Armazenamento Interno:**

##### SharedPreferences
Ideal para configurações simples e dados pequenos.

```dart
// Dependência
dependencies:
  shared_preferences: ^2.2.2

// Implementação
class PreferencesService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Salvar dados
  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  static Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  // Recuperar dados
  static String? getString(String key) => _prefs?.getString(key);
  static bool? getBool(String key) => _prefs?.getBool(key);
  static int? getInt(String key) => _prefs?.getInt(key);

  // Remover dados
  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }
}

// Uso no Flutter Todo
class UserPreferences {
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';
  static const String _notificationsKey = 'notifications_enabled';

  static Future<void> setThemeMode(ThemeMode mode) async {
    await PreferencesService.setString(_themeKey, mode.name);
  }

  static ThemeMode getThemeMode() {
    final themeName = PreferencesService.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == themeName,
      orElse: () => ThemeMode.system,
    );
  }
}
```

##### Arquivos Locais
Para dados mais complexos que não se adequam ao SharedPreferences.

```dart
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

class FileStorageService {
  // Obter diretório do aplicativo
  static Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  // Criar referência do arquivo
  static Future<File> _localFile(String filename) async {
    final path = await _localPath;
    return File('$path/$filename');
  }

  // Salvar dados JSON
  static Future<void> saveJson(String filename, Map<String, dynamic> data) async {
    final file = await _localFile(filename);
    await file.writeAsString(json.encode(data));
  }

  // Carregar dados JSON
  static Future<Map<String, dynamic>?> loadJson(String filename) async {
    try {
      final file = await _localFile(filename);
      final contents = await file.readAsString();
      return json.decode(contents);
    } catch (e) {
      return null;
    }
  }

  // Salvar lista de objetos
  static Future<void> saveList<T>(
    String filename, 
    List<T> items, 
    Map<String, dynamic> Function(T) toJson
  ) async {
    final data = {
      'items': items.map((item) => toJson(item)).toList(),
      'timestamp': DateTime.now().toIso8601String(),
    };
    await saveJson(filename, data);
  }

  // Carregar lista de objetos
  static Future<List<T>> loadList<T>(
    String filename,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final data = await loadJson(filename);
    if (data == null) return [];
    
    final items = data['items'] as List<dynamic>?;
    if (items == null) return [];
    
    return items
        .cast<Map<String, dynamic>>()
        .map((item) => fromJson(item))
        .toList();
  }
}

// Uso no Flutter Todo
class TodoFileStorage {
  static const String _todosFile = 'todos.json';

  static Future<void> saveTodos(List<Todo> todos) async {
    await FileStorageService.saveList(
      _todosFile,
      todos,
      (todo) => todo.toJson(),
    );
  }

  static Future<List<Todo>> loadTodos() async {
    return await FileStorageService.loadList(
      _todosFile,
      (json) => Todo.fromJson(json),
    );
  }
}
```

#### 5.1.2 Armazenamento Externo

O armazenamento externo refere-se a áreas compartilhadas do dispositivo, como cartão SD ou pastas públicas.

**Características:**
- Pode ser acessado por outros apps
- Persiste após desinstalação
- Pode não estar sempre disponível
- Requer permissões especiais

**Implementação:**

```dart
dependencies:
  permission_handler: ^11.1.0
  path_provider: ^2.1.1

// Serviço de armazenamento externo
class ExternalStorageService {
  // Verificar e solicitar permissões
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true; // iOS não precisa dessa permissão
  }

  // Obter diretório externo
  static Future<Directory?> getExternalDirectory() async {
    if (Platform.isAndroid) {
      return await getExternalStorageDirectory();
    } else {
      return await getApplicationDocumentsDirectory();
    }
  }

  // Salvar arquivo no armazenamento externo
  static Future<void> saveToExternal(String filename, String content) async {
    final hasPermission = await requestStoragePermission();
    if (!hasPermission) throw Exception('Permissão negada');

    final directory = await getExternalDirectory();
    if (directory == null) throw Exception('Diretório não disponível');

    final file = File('${directory.path}/$filename');
    await file.writeAsString(content);
  }

  // Exportar todos para CSV
  static Future<void> exportTodosToCSV(List<Todo> todos) async {
    final csv = StringBuffer();
    csv.writeln('ID,Título,Descrição,Concluído,Data de Criação');
    
    for (final todo in todos) {
      csv.writeln('${todo.id},"${todo.title}","${todo.description}",${todo.isCompleted},${todo.createdAt}');
    }

    final filename = 'todos_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    await saveToExternal(filename, csv.toString());
  }
}
```

### 5.2 Banco de Dados Interno

Para aplicações que precisam de consultas complexas, relacionamentos e performance, bancos de dados são essenciais.

#### 5.2.1 SQLite com sqflite

SQLite é o banco de dados mais comum em aplicações móveis.

```dart
dependencies:
  sqflite: ^2.3.0
  path: ^1.8.3

// Modelo de dados
class Todo {
  final int? id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? dueDate;
  final int priority; // 1: baixa, 2: média, 3: alta

  Todo({
    this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.priority = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isCompleted: map['isCompleted'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      priority: map['priority'],
    );
  }
}

// Serviço de banco de dados
class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'flutter_todo.db';
  static const int _databaseVersion = 1;

  // Singleton pattern
  static Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // Inicializar banco de dados
  static Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  // Criar tabelas
  static Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        dueDate TEXT,
        priority INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE todo_categories (
        todoId INTEGER,
        categoryId INTEGER,
        PRIMARY KEY (todoId, categoryId),
        FOREIGN KEY (todoId) REFERENCES todos (id) ON DELETE CASCADE,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');
  }

  // Atualizar banco de dados
  static Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    // Implementar migrações conforme necessário
    if (oldVersion < 2) {
      // Exemplo: adicionar nova coluna
      // await db.execute('ALTER TABLE todos ADD COLUMN newColumn TEXT');
    }
  }
}

// Repository para TODOs
class TodoRepository {
  // Inserir TODO
  static Future<int> insertTodo(Todo todo) async {
    final db = await DatabaseService.database;
    return await db.insert('todos', todo.toMap());
  }

  // Buscar todos os TODOs
  static Future<List<Todo>> getAllTodos() async {
    final db = await DatabaseService.database;
    final maps = await db.query('todos', orderBy: 'createdAt DESC');
    return maps.map((map) => Todo.fromMap(map)).toList();
  }

  // Buscar TODO por ID
  static Future<Todo?> getTodoById(int id) async {
    final db = await DatabaseService.database;
    final maps = await db.query('todos', where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty ? Todo.fromMap(maps.first) : null;
  }

  // Atualizar TODO
  static Future<int> updateTodo(Todo todo) async {
    final db = await DatabaseService.database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  // Deletar TODO
  static Future<int> deleteTodo(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  // Buscar TODOs por status
  static Future<List<Todo>> getTodosByStatus(bool isCompleted) async {
    final db = await DatabaseService.database;
    final maps = await db.query(
      'todos',
      where: 'isCompleted = ?',
      whereArgs: [isCompleted ? 1 : 0],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => Todo.fromMap(map)).toList();
  }

  // Buscar TODOs por prioridade
  static Future<List<Todo>> getTodosByPriority(int priority) async {
    final db = await DatabaseService.database;
    final maps = await db.query(
      'todos',
      where: 'priority = ?',
      whereArgs: [priority],
      orderBy: 'dueDate ASC',
    );
    return maps.map((map) => Todo.fromMap(map)).toList();
  }

  // Buscar TODOs com deadline próximo
  static Future<List<Todo>> getUpcomingTodos() async {
    final db = await DatabaseService.database;
    final tomorrow = DateTime.now().add(Duration(days: 1)).toIso8601String();
    final maps = await db.query(
      'todos',
      where: 'dueDate IS NOT NULL AND dueDate <= ? AND isCompleted = 0',
      whereArgs: [tomorrow],
      orderBy: 'dueDate ASC',
    );
    return maps.map((map) => Todo.fromMap(map)).toList();
  }

  // Estatísticas
  static Future<Map<String, int>> getStatistics() async {
    final db = await DatabaseService.database;
    
    final totalResult = await db.rawQuery('SELECT COUNT(*) as count FROM todos');
    final completedResult = await db.rawQuery('SELECT COUNT(*) as count FROM todos WHERE isCompleted = 1');
    final pendingResult = await db.rawQuery('SELECT COUNT(*) as count FROM todos WHERE isCompleted = 0');
    
    return {
      'total': totalResult.first['count'] as int,
      'completed': completedResult.first['count'] as int,
      'pending': pendingResult.first['count'] as int,
    };
  }
}
```

#### 5.2.2 Alternativas ao SQLite

##### Hive (NoSQL)
Banco de dados NoSQL rápido e leve.

```dart
dependencies:
  hive: ^2.2.3
  hive_flutter: ^1.1.0

// Modelo com Hive
@HiveType(typeId: 0)
class HiveTodo extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  bool isCompleted;

  @HiveField(3)
  DateTime createdAt;

  HiveTodo({
    required this.title,
    required this.description,
    this.isCompleted = false,
    required this.createdAt,
  });
}

// Serviço Hive
class HiveService {
  static late Box<HiveTodo> _todoBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(HiveTodoAdapter());
    _todoBox = await Hive.openBox<HiveTodo>('todos');
  }

  static Future<void> addTodo(HiveTodo todo) async {
    await _todoBox.add(todo);
  }

  static List<HiveTodo> getAllTodos() {
    return _todoBox.values.toList();
  }

  static Future<void> updateTodo(int index, HiveTodo todo) async {
    await _todoBox.putAt(index, todo);
  }

  static Future<void> deleteTodo(int index) async {
    await _todoBox.deleteAt(index);
  }
}
```

##### Isar (Alternativa Moderna)
Banco de dados NoSQL com excelente performance.

```dart
dependencies:
  isar: ^3.1.0+1
  isar_flutter_libs: ^3.1.0+1

// Modelo Isar
@collection
class IsarTodo {
  Id id = Isar.autoIncrement;
  
  @Index()
  late String title;
  
  late String description;
  late bool isCompleted;
  late DateTime createdAt;
  DateTime? dueDate;
  
  @enumerated
  late Priority priority;
}

enum Priority { low, medium, high }
```

#### 5.2.3 Boas Práticas para Persistência

1. **Escolha da Tecnologia:**
   - SharedPreferences: Configurações simples
   - Arquivos: Dados estruturados pequenos
   - SQLite: Consultas complexas e relacionamentos
   - Hive/Isar: Performance e simplicidade NoSQL

2. **Performance:**
   - Use índices em colunas frequentemente consultadas
   - Implemente paginação para listas grandes
   - Cache dados em memória quando apropriado

3. **Segurança:**
   - Criptografe dados sensíveis
   - Valide dados antes de persistir
   - Implemente backup e recuperação

4. **Manutenibilidade:**
   - Use padrão Repository
   - Implemente migrações de banco
   - Teste operações de banco de dados

---

## Exercícios Práticos

### Exercício 1: Push Notifications
Implemente um sistema de notificações para lembrar o usuário de tarefas pendentes no Flutter Todo.

### Exercício 2: Armazenamento de Preferências
Crie um sistema de configurações do usuário usando SharedPreferences (tema, idioma, notificações).

### Exercício 3: Banco de Dados
Implemente o banco de dados SQLite completo para o Flutter Todo com categorias e relacionamentos.

### Exercício 4: Exportação de Dados
Crie uma funcionalidade para exportar todos os TODOs para um arquivo CSV no armazenamento externo.

---

## Recursos Adicionais

- [Firebase Cloud Messaging Documentation](https://firebase.google.com/docs/cloud-messaging)
- [SQLite Tutorial](https://www.sqlitetutorial.net/)
- [Flutter Storage Options](https://docs.flutter.dev/cookbook/persistence)
- [Hive Documentation](https://docs.hivedb.dev/)
- [Isar Database](https://isar.dev/)

---

*Material preparado para a disciplina de Desenvolvimento Mobile com Flutter*
