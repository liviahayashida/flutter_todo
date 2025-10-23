# Roteiro para Slides: Persistência de Dados e Notificações em Dispositivos Móveis

## Informações do Material

**Tema:** Desenvolvimento Mobile com Flutter

**Tópicos:**
1. Notificações Locais (com comparativo teórico sobre Push Notifications)
2. Persistência de Dados (Interna e Externa)
3. Banco de Dados Interno (SQLite)

**Projeto Base:** Flutter TODO App com sistema de lembretes

---

## IMPORTANTE: Escopo das Notificações

### O que está IMPLEMENTADO no projeto:
- **Local Notifications** (Notificações Locais)
  - Sistema completo de agendamento
  - Cancelamento de notificações
  - Integração com banco de dados
  - Código funcional e demonstrável

### O que é apresentado como CONCEITO TEÓRICO:
- **Push Notifications** (Notificações Remotas)
  - Explicação teórica de como funcionam
  - Diferenças entre Local e Push
  - Quando usar cada tipo
  - Componentes necessários (Firebase, backend)
  - **SEM código de implementação**

**Objetivo:** Os alunos devem entender:
1. Como implementar notificações locais (prática)
2. Que existem notificações push e quando usá-las (teoria)
3. As diferenças entre os dois tipos

---

## SLIDE 1: Capa

# Persistência de Dados e Notificações Locais em Dispositivos Móveis

### Do armazenamento local aos lembretes inteligentes

*Este material foca em Local Notifications (implementadas) com comparativo teórico sobre Push Notifications*

---

## SLIDE 2: Projeto Flutter TODO App

### Aplicativo de lista de tarefas com sistema completo de lembretes

**Funcionalidades:**
- Criar, editar e remover tarefas
- Definir lembretes com data e hora
- Receber notificações automáticas
- Salvar dados permanentemente no dispositivo

**Objetivo da aula:**
- Armazenamento de dados local
- Notificações em aplicativos móveis
- Arquitetura de software (padrões de projeto)

---

## SLIDE 3: Arquitetura do Projeto

### Visão Geral

```
┌──────────────────────────────────────┐
│         INTERFACE (View)             │
│      TodoScreen - Widgets            │
└────────────┬─────────────────────────┘
             │
             ▼
┌──────────────────────────────────────┐
│       CONTROLLER                     │
│    TodoController (State)            │
└──┬────────────────────────────┬──────┘
   │                            │
   ▼                            ▼
┌──────────────┐        ┌──────────────┐
│  DATABASE    │        │ NOTIFICATION │
│  HELPER      │        │   SERVICE    │
└──────┬───────┘        └──────────────┘
       │
       ▼
┌──────────────────────────────────────┐
│    REPOSITORY (Padrão Strategy)      │
│  ┌────────────┐    ┌──────────────┐  │
│  │  SQLite    │    │   Shared     │  │
│  │ Repository │    │ Preferences  │  │
│  └────────────┘    └──────────────┘  │
└──────────────────────────────────────┘
```

**Pontos-chave:**
- Separação de responsabilidades
- Padrão Repository para abstrair persistência
- Factory para escolher implementação adequada

---

# PARTE 1: NOTIFICAÇÕES

---

## SLIDE 4: O que são Notificações?

### Mensagens que alertam o usuário sobre eventos importantes

**Analogia - Despertador programável:**
- Você configura o horário
- O alarme toca mesmo se você estiver dormindo
- Você pode desligar ou adiar

**Benefícios:**
- Melhorar engajamento do usuário
- Lembrar de tarefas importantes
- Informar sobre eventos relevantes
- Funcionar mesmo com app fechado

---

## SLIDE 5: Tipos de Notificações

### Local Notifications vs Push Notifications

| Aspecto | Local Notifications | Push Notifications |
|---------|-------------------|-------------------|
| **Origem** | Gerada pelo próprio app | Enviada por servidor externo |
| **Internet** | Não necessária | Necessária |
| **Quando usar** | Lembretes, alarmes, timers | Mensagens, atualizações remotas |
| **Exemplos** | Despertador, lembrete de tarefa | WhatsApp, e-mail, promoções |
| **Custo** | Gratuito | Pode ter custo (servidor) |
| **Complexidade** | Simples | Média/Alta (requer backend) |
| **Serviços** | Apenas o app | Firebase, OneSignal, etc |

### Nosso Projeto

**Implementado:** Local Notifications
- Plugin: `flutter_local_notifications`
- Funciona 100% offline
- Ideal para lembretes do próprio usuário

**Não implementado:** Push Notifications (apenas conceito teórico)
- Necessário para: mensagens entre usuários, updates do servidor
- Requer: backend, Firebase/OneSignal, internet

---

## SLIDE 6: Push Notifications (Conceito Teórico)

### Como funcionam as notificações remotas

```
┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│   SERVIDOR   │         │   FIREBASE   │         │  DISPOSITIVO │
│   (Backend)  │         │     FCM      │         │   (Celular)  │
└──────┬───────┘         └──────┬───────┘         └──────┬───────┘
       │                        │                        │
       │ 1. Evento ocorre       │                        │
       │ (nova mensagem)        │                        │
       │                        │                        │
       │ 2. Enviar notificação  │                        │
       ├──────────────────────>│                        │
       │                        │                        │
       │                        │ 3. Rotear para         │
       │                        │    dispositivo         │
       │                        ├──────────────────────>│
       │                        │                        │
       │                        │                        │ 4. Exibir
       │                        │                        │    notificação
```

### Três componentes essenciais:

**1. Backend/Servidor**
- Gerencia eventos (nova mensagem, update, etc)
- Decide quem recebe cada notificação
- Envia para serviço de push

**2. Serviço de Push** (Firebase Cloud Messaging, OneSignal)
- Gerencia conexões com milhões de dispositivos
- Roteia notificações para destinatários
- Lida com reenvios e confirmações

**3. App no Dispositivo**
- Registra token único no serviço
- Recebe notificações em background
- Exibe para o usuário

### Quando usar?

- Chat/mensagens entre usuários
- Atualizações de servidor
- Alertas de sistemas externos
- Eventos fora do dispositivo

### Por que não implementamos aqui?

- TODO App é individual
- Lembretes são locais
- Não precisamos de servidor
- Local Notifications são suficientes

---

## SLIDE 7: Notificações Locais - Fluxo Completo

### Como funciona na prática

```
USUÁRIO          APP          NOTIFICATION SERVICE          SISTEMA
   |              |                    |                       |
   |--Criar       |                    |                       |
   |  tarefa----->|                    |                       |
   |              |                    |                       |
   |              |--scheduleNotification()                    |
   |              |------------------->|                       |
   |              |                    |                       |
   |              |                    |--Agendar------------->|
   |              |                    |                       |
   |              |                    |<--Confirmado----------|
   |              |                    |                       |
   |              |                    |      [Tempo passa]    |
   |              |                    |                       |
   |<-----------------------Notificação dispara-----------------|
   |              |                    |                       |
```

### Etapas:
1. Usuário cria tarefa com lembrete
2. App agenda notificação no sistema
3. Sistema guarda e aguarda o horário
4. No momento certo, sistema dispara notificação
5. Usuário recebe alerta

---

## SLIDE 8: NotificationService - Padrão Singleton

### Uma única instância em todo o aplicativo

**Por que Singleton?**
- Evita múltiplas inicializações
- Economiza memória
- Compartilha configurações
- Mantém estado centralizado

**Implementação:**

```dart
class NotificationService {
  // Instância única (Singleton)
  static final NotificationService _instance =
      NotificationService._internal();

  // Factory retorna sempre a mesma instância
  factory NotificationService() => _instance;

  // Construtor privado
  NotificationService._internal();

  // Plugin de notificações
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
}
```

---

## SLIDE 9: Inicializando o Serviço

### Configuração em 5 passos

**1. Inicializar fusos horários** (timezone)
**2. Configurar Android** (ícone, canal)
**3. Configurar iOS** (permissões)
**4. Inicializar plugin**
**5. Solicitar permissões**

**Código:**

```dart
Future<void> initialize() async {
  // 1. Fusos horários para horários corretos
  tz.initializeTimeZones();

  // 2. Configurações Android
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  // 3. Configurações iOS
  const DarwinInitializationSettings iosSettings =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

  // 4. Inicializar
  await _plugin.initialize(
    InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    ),
    onDidReceiveNotificationResponse: _onNotificationTapped,
  );
}
```

---

## SLIDE 10: Agendando Notificação

### Agendar lembrete de tarefa

```dart
Future<void> scheduleNotification({
  required int id,              // ID único da notificação
  required String title,        // Título
  required String body,         // Corpo da mensagem
  required DateTime scheduledDate,  // Quando exibir
}) async {
  // 1. Validação: data deve ser no futuro
  if (scheduledDate.isBefore(DateTime.now())) {
    print('Data no passado, cancelando');
    return;
  }

  // 2. Configurar aparência (Android)
  const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
        'todo_reminders',           // ID do canal
        'Todo Reminders',           // Nome do canal
        importance: Importance.high, // Prioridade alta
        priority: Priority.high,
      );

  // 3. Converter para TZDateTime (com fuso horário)
  final tz.TZDateTime tzDate = tz.TZDateTime.from(
    scheduledDate,
    tz.local,
  );

  // 4. Agendar
  await _plugin.zonedSchedule(
    id,
    title,
    body,
    tzDate,
    NotificationDetails(android: androidDetails),
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );
}
```

---

## SLIDE 11: Conceitos Importantes

### Quatro conceitos essenciais

**1. Canal de Notificação**
- Android agrupa notificações em canais
- Usuário controla cada canal separadamente
- Exemplo: "Lembretes", "Mensagens Urgentes"

**2. Importance/Priority**
- `HIGH`: Som + vibração + popup
- `DEFAULT`: Som + vibração
- `LOW`: Apenas ícone na barra

**3. TZDateTime (Timezone)**
- Data com informação de fuso horário
- Resolve horário de verão
- Funciona em qualquer região

**4. Payload**
- Dados extras na notificação
- Abre tela específica ao tocar
- Exemplo: `"todo_123"` → abre tarefa 123

---

## SLIDE 12: Permissões Android

### Configurações necessárias

**AndroidManifest.xml:**

```xml
<!-- Exibir notificações (Android 13+) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

<!-- Agendar alarmes exatos -->
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>

<!-- Usar alarmes exatos (Android 12+) -->
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>

<!-- Manter após reiniciar -->
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

**build.gradle.kts:**

```kotlin
minSdk = 21  // Android 5.0+
```

---

## SLIDE 13: Integração com Controller

### Gerenciando notificações nas tarefas

```dart
Future<void> addTodo(TodoModel todo) async {
  // 1. Salvar no banco
  await DatabaseHelper.instance.insertTodo(todo);
  await loadTodos();

  // 2. Se tem lembrete, agendar notificação
  if (todo.reminder != null) {
    final createdTodo = _todos.lastWhere(
      (t) => t.title == todo.title &&
             t.reminder == todo.reminder,
    );

    if (createdTodo.id != null) {
      await _scheduleNotificationForTodo(createdTodo);
    }
  }
}

Future<void> _scheduleNotificationForTodo(TodoModel todo) async {
  await _notificationService.scheduleNotification(
    id: todo.id!,                    // Usa ID da tarefa
    title: 'Lembrete de Tarefa',
    body: todo.title,
    scheduledDate: todo.reminder!,
  );
}
```

---

## SLIDE 14: Cancelando Notificações

### Três cenários principais

1. **Tarefa removida**
2. **Tarefa concluída**
3. **Data do lembrete alterada**

**Implementação:**

```dart
Future<void> removeTodoAt(int index) async {
  final todoId = _todos[index].id!;

  // 1. CANCELAR NOTIFICAÇÃO PRIMEIRO
  await _notificationService.cancelNotification(todoId);

  // 2. Depois remover do banco
  await DatabaseHelper.instance.deleteTodo(todoId);

  // 3. Atualizar interface
  await loadTodos();
}
```

**Função de Cancelamento:**

```dart
Future<void> cancelNotification(int id) async {
  await _flutterLocalNotificationsPlugin.cancel(id);
  print('Notificação $id cancelada');
}
```

---

## RESUMO DA PARTE 1: NOTIFICAÇÕES

**O que implementamos:**
- Local Notifications completas
- Agendamento de lembretes
- Cancelamento de notificações
- Integração com SQLite

**O que foi apresentado apenas como conceito:**
- Push Notifications (teoria)
- Diferenças entre Local e Push
- Quando usar cada tipo

**Arquivos do projeto:**
- `lib/service/notification_service.dart` - Implementação completa
- `lib/controller/todo_controller.dart` - Integração com tarefas

---

# PARTE 2: PERSISTÊNCIA DE DADOS

---

## SLIDE 15: Persistência de Dados

### Salvar dados permanentemente no dispositivo

Capacidade de manter dados mesmo após fechar o aplicativo.

### Analogia

**Sem persistência:** Lousa - apagou, sumiu
**Com persistência:** Caderno - fica guardado

### Por que é importante?

- Usuário não perde dados
- Sobrevive a reinicializações
- Funciona offline
- Melhor experiência

### Fluxo

```
SEM: Abrir → RAM → Fechar → PERDIDO

COM: Abrir → Carregar disco → Usar → Salvar → Fechar → PRESERVADO
```

---

## SLIDE 16: Interno vs Externo

### Dois tipos de armazenamento

| Aspecto | Interno | Externo |
|---------|---------|---------|
| **Localização** | Memória do app | Cartão SD, Downloads |
| **Acesso** | Apenas o app | Outros apps |
| **Segurança** | Privado | Público |
| **Permissões** | Não precisa | Precisa |
| **Sobrevive desinstalação** | NÃO | SIM |

### Exemplos de uso

**Interno:**
- Banco de dados
- Configurações
- Cache
- Tokens

**Externo:**
- Fotos
- PDFs
- Backups
- Arquivos compartilháveis

---

## SLIDE 17: Opções no Flutter

### Três soluções principais

**1. DADOS SIMPLES** (chave-valor)
- SharedPreferences / NSUserDefaults
- Configurações
- Preferências do usuário

**2. DADOS ESTRUTURADOS** (banco)
- SQLite / sqflite
- Listas complexas
- Relacionamentos
- Consultas SQL

**3. ARQUIVOS GRANDES**
- File System (path_provider)
- Imagens, vídeos
- Documentos

### Nosso projeto

- **Web:** SharedPreferences
- **Mobile/Desktop:** SQLite

---

## SLIDE 18: SharedPreferences

### Armazenamento chave-valor simples

Sistema que salva pares chave-valor (como um dicionário).

### Tipos de dados

- String (texto)
- int (inteiro)
- double (decimal)
- bool (verdadeiro/falso)
- List<String>

### Exemplo

```dart
// Salvar
prefs.setString('username', 'João');
prefs.setInt('age', 25);
prefs.setBool('isDarkMode', true);

// Recuperar
String? username = prefs.getString('username');  // "João"
int? age = prefs.getInt('age');                  // 25
bool? darkMode = prefs.getBool('isDarkMode');    // true
```

---

## SLIDE 19: Limitações

### Quando NÃO usar SharedPreferences

**Quatro limitações principais:**

1. Não é banco de dados (sem consultas/joins/índices)
2. Tamanho limitado (< 1 MB ideal)
3. Sem estrutura (dados não organizados)
4. Performance (carrega tudo na memória)

### Usar para:
- Configurações
- Preferências
- Flags
- Tokens simples

### NÃO usar para:
- Listas grandes
- Dados relacionados
- Consultas SQL

---

## SLIDE 20: Implementação - SharedPreferences

### SharedPreferencesTodRepository

**Estrutura:**

```dart
class SharedPreferencesTodRepository implements TodoRepository {
  SharedPreferences? _prefs;
  static const String _todosKey = 'todos_list';
  static const String _counterKey = 'todos_counter';

  Future<SharedPreferences> get preferences async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }
}
```

**Salvar Lista de TODOs:**

```dart
Future<void> _saveTodos(List<TodoModel> todos) async {
  final prefs = await preferences;

  // 1. Converter cada TODO para Map
  final todosJson = todos.map((t) => t.toMap()).toList();

  // 2. Converter para JSON string
  final jsonString = jsonEncode(todosJson);

  // 3. Salvar no SharedPreferences
  await prefs.setString(_todosKey, jsonString);
}
```

**Processo:**
```
TodoModel → Map → JSON String → SharedPreferences
```

---

## SLIDE 21: Implementação - Carregar Dados

### Recuperando TODOs do SharedPreferences

**Código:**

```dart
Future<List<TodoModel>> getTodos() async {
  final prefs = await preferences;

  // 1. Pegar string JSON
  final todosString = prefs.getString(_todosKey);

  // 2. Se não tem dados, retorna lista vazia
  if (todosString == null) {
    return [];
  }

  try {
    // 3. Decodificar JSON para List<dynamic>
    final List<dynamic> todosJson = jsonDecode(todosString);

    // 4. Converter cada item para TodoModel
    final todos = todosJson
        .map((json) => TodoModel.fromMap(json))
        .toList();

    // 5. Ordenar por ID (mais recentes primeiro)
    todos.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));

    return todos;
  } catch (e) {
    print('Erro ao decodificar: $e');
    return [];
  }
}
```

**Processo:**
```
SharedPreferences → JSON String → List<dynamic> → List<TodoModel>
```

---

# PARTE 3: BANCO DE DADOS INTERNO (SQLite)

---

## SLIDE 22: O que é SQLite?

### SQLite - Banco de Dados Relacional


SQLite é um sistema de banco de dados relacional leve, embutido e sem necessidade de servidor.


- Não precisa de servidor separado
- Arquivo único no dispositivo
- Suporta SQL completo
- Transações ACID (atomicidade, consistência, isolamento, durabilidade)
- Zero configuração

### Analogia
Imagine uma planilha Excel muito poderosa:
- **Tabelas:** Como abas da planilha
- **Linhas:** Cada registro (tarefa)
- **Colunas:** Campos (título, descrição, etc)
- **SQL:** Linguagem para buscar/manipular dados

**Por que usar?**
- Performance superior com muitos dados
- Consultas complexas (filtros, ordenação, joins)
- Relacionamentos entre tabelas
- Índices para buscas rápidas

---

## SLIDE 23: SQLite vs SharedPreferences

### Comparação Técnica

**Tabela Comparativa:**

| Recurso | SharedPreferences | SQLite |
|---------|------------------|--------|
| **Estrutura** | Chave-valor simples | Tabelas relacionais |
| **Consultas** | Apenas get/set | SQL completo (WHERE, ORDER BY, JOIN) |
| **Performance** | Rápido para poucos dados | Rápido para muitos dados |
| **Capacidade** | < 1 MB recomendado | Gigabytes de dados |
| **Complexidade** | Muito simples | Média complexidade |
| **Transações** | Não | Sim |
| **Índices** | Não | Sim |
| **Relacionamentos** | Não | Sim |

**Quando usar cada um:**

**SharedPreferences:**
```dart
// Configurações simples
prefs.setBool('isDarkMode', true);
prefs.setString('language', 'pt-BR');
```

**SQLite:**
```sql
-- Consultas complexas
SELECT * FROM todos
WHERE isDone = 0
  AND reminder < '2025-10-07'
ORDER BY reminder ASC
LIMIT 10;
```

---

## SLIDE 24: Estrutura do Banco de Dados

### Tabela "todos"

**Esquema SQL:**

```sql
CREATE TABLE todos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  isDone INTEGER NOT NULL,
  reminder TEXT
)
```

**Campos:**

| Campo | Tipo | Descrição | Obrigatório |
|-------|------|-----------|------------|
| `id` | INTEGER | Identificador único, gerado automaticamente | Sim (auto) |
| `title` | TEXT | Título da tarefa | Sim |
| `description` | TEXT | Descrição detalhada | Não |
| `isDone` | INTEGER | Status: 0 = pendente, 1 = concluída | Sim |
| `reminder` | TEXT | Data/hora do lembrete (ISO 8601) | Não |

**Por que INTEGER para boolean?**
SQLite não tem tipo BOOLEAN nativo. Usa-se:
- `0` = false
- `1` = true

**Por que TEXT para DateTime?**
Armazena no formato ISO 8601: `"2025-10-07T14:30:00"`

---

## SLIDE 25: Inicialização do Banco

### Criando e Abrindo o Banco de Dados

**Código:**

```dart
class SQLiteTodoRepository implements TodoRepository {
  Database? _database;

  // Getter lazy para banco de dados
  Future<Database> get database async {
    // Se já existe, retorna
    if (_database != null) return _database!;

    // Senão, inicializa
    _database = await _initDB('todos.db');
    return _database!;
  }

  // Inicializar banco
  Future<Database> _initDB(String filePath) async {
    // 1. Obter caminho do banco de dados
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // 2. Abrir/criar banco
    return await openDatabase(
      path,
      version: 1,                  // Versão do esquema
      onCreate: _createDB,         // Criar tabelas
    );
  }

  // Criar tabelas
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
}
```

---

## SLIDE 26: Operações CRUD - Inserir

### Inserir Nova Tarefa (Create)

**Código:**

```dart
Future<int> insertTodo(TodoModel todo) async {
  // 1. Obter referência do banco
  final db = await database;

  // 2. Inserir e retornar ID gerado
  return await db.insert('todos', todo.toMap());
}
```

**O método toMap() do TodoModel:**

```dart
Map<String, dynamic> toMap() {
  return {
    'id': id,
    'title': title,
    'description': description,
    'isDone': isDone ? 1 : 0,           // bool → int
    'reminder': reminder?.toIso8601String(),  // DateTime → String
  };
}
```

### Exemplo

```dart
TodoModel todo = TodoModel(
  title: 'Estudar Flutter',
  description: 'Capítulo sobre persistência',
  reminder: DateTime.now().add(Duration(hours: 2)),
);

int id = await repository.insertTodo(todo);
print('TODO criado com ID: $id');
```

### SQL gerado
```sql
INSERT INTO todos (title, description, isDone, reminder)
VALUES ('Estudar Flutter', 'Capítulo sobre persistência', 0, '2025-10-06T16:00:00');
```

---

## SLIDE 27: Operações CRUD - Buscar

### Buscar Todas as Tarefas (Read)

**Código:**

```dart
Future<List<TodoModel>> getTodos() async {
  // 1. Obter referência do banco
  final db = await database;

  // 2. Executar consulta
  final result = await db.query(
    'todos',                    // Nome da tabela
    orderBy: 'id DESC',         // Ordenação
  );

  // 3. Converter List<Map> para List<TodoModel>
  return result
      .map((json) => TodoModel.fromMap(json))
      .toList();
}
```

**O método fromMap() do TodoModel:**

```dart
TodoModel.fromMap(Map<String, dynamic> map)
  : id = map['id'],
    title = map['title'],
    isDone = map['isDone'] == 1,               // int → bool
    description = map['description'],
    reminder = map['reminder'] != null
        ? DateTime.parse(map['reminder'])      // String → DateTime
        : null;
```

### SQL gerado
```sql
SELECT * FROM todos ORDER BY id DESC;
```

**Resultado:**
```dart
[
  TodoModel(id: 3, title: 'Tarefa 3', isDone: false),
  TodoModel(id: 2, title: 'Tarefa 2', isDone: true),
  TodoModel(id: 1, title: 'Tarefa 1', isDone: false),
]
```

---

## SLIDE 28: Operações CRUD - Atualizar

### Atualizar Tarefa Existente (Update)

**Código:**

```dart
Future<int> updateTodo(TodoModel todo) async {
  // 1. Obter referência do banco
  final db = await database;

  // 2. Atualizar registro específico
  return await db.update(
    'todos',              // Tabela
    todo.toMap(),         // Novos valores
    where: 'id = ?',      // Condição WHERE
    whereArgs: [todo.id], // Parâmetros seguros (evita SQL injection)
  );
}
```

### Exemplo

```dart
// Buscar tarefa
TodoModel todo = await repository.getTodos().then(
  (todos) => todos.first
);

// Modificar
todo.isDone = true;
todo.title = 'Tarefa Concluída!';

// Salvar alterações
int updated = await repository.updateTodo(todo);
print('Registros atualizados: $updated');
```

### SQL gerado
```sql
UPDATE todos
SET title = 'Tarefa Concluída!',
    isDone = 1
WHERE id = 1;
```

**Por que usar '?' e whereArgs?**
- Previne SQL Injection (ataque de segurança)
- Escapamento automático de caracteres especiais
- Código mais seguro

---

## SLIDE 29: Operações CRUD - Remover

### Remover Tarefa (Delete)

**Código:**

```dart
Future<int> deleteTodo(int id) async {
  // 1. Obter referência do banco
  final db = await database;

  // 2. Remover registro específico
  return await db.delete(
    'todos',            // Tabela
    where: 'id = ?',    // Condição
    whereArgs: [id],    // Parâmetro seguro
  );
}
```

### Exemplo

```dart
// Remover tarefa com ID 5
int deleted = await repository.deleteTodo(5);

if (deleted > 0) {
  print('Tarefa removida com sucesso!');
} else {
  print('Tarefa não encontrada');
}
```

### SQL gerado
```sql
DELETE FROM todos WHERE id = 5;
```

**Importante:**
- Retorna número de linhas afetadas
- 0 = nenhum registro encontrado
- 1 = registro removido

---

## SLIDE 30: Padrão Repository

### Padrão de Projeto Repository

**O que é?**
Padrão que abstrai a lógica de acesso a dados, permitindo trocar a implementação sem afetar o resto do código.

**Vantagens:**
- Código desacoplado
- Fácil trocar fonte de dados
- Facilita testes (mock)
- Código mais limpo

**Estrutura:**

```dart
// 1. Interface (contrato)
abstract class TodoRepository {
  Future<int> insertTodo(TodoModel todo);
  Future<List<TodoModel>> getTodos();
  Future<int> updateTodo(TodoModel todo);
  Future<int> deleteTodo(int id);
  Future<void> close();
}

// 2. Implementação SQLite
class SQLiteTodoRepository implements TodoRepository {
  // Implementação usando sqflite...
}

// 3. Implementação SharedPreferences
class SharedPreferencesTodRepository implements TodoRepository {
  // Implementação usando shared_preferences...
}
```

**Benefício:**
Controller não sabe qual implementação está usando!

---

## SLIDE 31: Padrão Factory

### TodoRepositoryFactory

**O que é Factory?**
Padrão que decide qual implementação criar baseado em condições.

**Código:**

```dart
class TodoRepositoryFactory {
  static TodoRepository create() {
    if (kIsWeb) {
      // Web não suporta SQLite
      return SharedPreferencesTodRepository();
    } else {
      // Mobile/Desktop usam SQLite
      return SQLiteTodoRepository();
    }
  }
}
```

**Diagrama de Decisão:**

```
                 create()
                    |
              [Qual plataforma?]
                    |
        ┌───────────┴───────────┐
        |                       |
      Web                  Mobile/Desktop
        |                       |
SharedPreferences            SQLite
```

**Uso no DatabaseHelper:**

```dart
class DatabaseHelper {
  late final TodoRepository _repository;

  DatabaseHelper._init() {
    // Factory decide automaticamente
    _repository = TodoRepositoryFactory.create();
  }
}
```

---

## SLIDE 32: Fluxo Completo de Dados

### Ciclo de Vida dos Dados

**Diagrama Completo:**

```
┌─────────────────────────────────────────────────────┐
│  1. USUÁRIO CRIA TAREFA                             │
│     TodoScreen (Interface)                          │
└────────────────┬────────────────────────────────────┘
                 ▼
┌─────────────────────────────────────────────────────┐
│  2. CONTROLLER RECEBE                               │
│     TodoController.addTodo()                        │
└────────────────┬────────────────────────────────────┘
                 ▼
┌─────────────────────────────────────────────────────┐
│  3. SALVAR NO BANCO                                 │
│     DatabaseHelper.insertTodo()                     │
└────────────────┬────────────────────────────────────┘
                 ▼
┌─────────────────────────────────────────────────────┐
│  4. FACTORY ESCOLHE IMPLEMENTAÇÃO                   │
│     TodoRepositoryFactory.create()                  │
└────────────────┬────────────────────────────────────┘
                 ▼
        ┌────────┴────────┐
        |                 |
┌───────▼─────┐   ┌───────▼─────┐
│  SQLite     │   │  Shared     │
│  Repository │   │ Preferences │
└─────────────┘   └─────────────┘
        |                 |
        └────────┬────────┘
                 ▼
┌─────────────────────────────────────────────────────┐
│  5. DADOS SALVOS NO DISCO                           │
│     todos.db / SharedPreferences                    │
└─────────────────────────────────────────────────────┘
                 ▼
┌─────────────────────────────────────────────────────┐
│  6. SE TEM LEMBRETE                                 │
│     NotificationService.scheduleNotification()      │
└─────────────────────────────────────────────────────┘
                 ▼
┌─────────────────────────────────────────────────────┐
│  7. NOTIFICAÇÃO AGENDADA NO SISTEMA                 │
│     Android/iOS Notification System                 │
└─────────────────────────────────────────────────────┘
```

---

## SLIDE 33: Comparação Final

### Recapitulando as Soluções

**Tabela Resumo:**

| Aspecto | SharedPreferences | SQLite | File System |
|---------|------------------|--------|-------------|
| **Uso no projeto** | Web | Mobile/Desktop | Não usado |
| **Tipo de dados** | Simples (chave-valor) | Estruturado (tabelas) | Arquivos binários |
| **Tamanho ideal** | < 1 MB | MB a GB | Qualquer tamanho |
| **Complexidade** | Baixa | Média | Média |
| **Performance** | Rápida (poucos dados) | Rápida (muitos dados) | Depende do tamanho |
| **Consultas** | get/set apenas | SQL completo | Leitura/escrita sequencial |
| **Exemplo de uso** | Configurações | Listas, cadastros | Imagens, PDFs |

---

## SLIDE 34: Exercícios Práticos

### Atividades Sugeridas

**Nível Básico:**

1. **Adicionar campo "priority" (prioridade)**
   - Alterar TodoModel
   - Adicionar coluna no banco
   - Implementar CRUD completo

2. **Filtrar tarefas por status**
   - Criar método `getTodosByStatus(bool isDone)`
   - Usar cláusula WHERE no SQL

3. **Contar tarefas pendentes**
   - Criar método que retorna quantidade
   - Usar COUNT no SQL

**Nível Intermediário:**

4. **Implementar categorias**
   - Criar tabela `categories`
   - Relacionamento com `todos`
   - JOIN para buscar tarefas com categoria

5. **Busca por texto**
   - Implementar busca no título e descrição
   - Usar LIKE no SQL

6. **Notificações recorrentes**
   - Adicionar campo `repeat` (daily, weekly)
   - Reagendar automaticamente após disparar

**Nível Avançado:**

7. **Sincronização com servidor**
   - Backend para backup remoto
   - Push notifications reais
   - Resolver conflitos de dados

8. **Migração de banco de dados**
   - Adicionar novas colunas
   - Implementar onUpgrade
   - Manter compatibilidade

---

## SLIDE 35: Boas Práticas

### Recomendações Importantes

**Persistência:**

1. Sempre use try-catch
2. Valide dados antes de salvar
3. Implemente backup/restore
4. Teste migração de versões
5. Não guarde dados sensíveis sem criptografia

**Notificações:**

1. Não abuse - evite spam
2. Use canais organizados
3. Respeite permissões do usuário
4. Cancele notificações desnecessárias
5. Teste em diferentes versões do Android/iOS

**Arquitetura:**

1. Separe responsabilidades (MVC/MVVM)
2. Use padrões de projeto (Repository, Factory)
3. Abstraia dependências
4. Facilite testes unitários
5. Documente decisões arquiteturais

---

## SLIDE 36: Recursos Adicionais

### Materiais de Apoio

**Documentação Oficial:**

- [Flutter Persistence](https://docs.flutter.dev/cookbook/persistence)
- [sqflite Package](https://pub.dev/packages/sqflite)
- [shared_preferences Package](https://pub.dev/packages/shared_preferences)
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)

**Tutoriais Recomendados:**

- SQL Tutorial (W3Schools)
- SQLite Documentation
- Android Notifications Guide
- iOS Notifications Guide

**Código-fonte:**

- Repositório do projeto: [inserir link]
- Documentação técnica: `/docs`

---

## SLIDE 37: Conclusão

### Recapitulação

**O que aprendemos:**

1. **Notificações Locais**
   - Diferença entre local e push
   - Agendar lembretes
   - Configurar permissões

2. **Persistência de Dados**
   - Interno vs externo
   - SharedPreferences para dados simples
   - SQLite para dados estruturados

3. **Banco de Dados SQLite**
   - CRUD completo
   - SQL básico
   - Padrões de projeto (Repository, Factory)

**Habilidades desenvolvidas:**
- Salvar dados permanentemente
- Criar notificações inteligentes
- Organizar código com arquitetura limpa
- Trabalhar com SQL

**Próximos passos:**
- Implementar os exercícios
- Explorar recursos avançados
- Construir seu próprio projeto

---

## SLIDE 38: Perguntas e Discussão

### Dúvidas?

**Tópicos para discussão:**

1. Quando usar SQLite vs SharedPreferences?
2. Como implementar sincronização com servidor?
3. Diferenças entre notificações locais e push?
4. Como lidar com grandes volumes de dados?
5. Estratégias de backup e restore?

**Contato:**
[Inserir informações de contato/email]

---

## APÊNDICE: Glossário

### Termos Técnicos

**CRUD:** Create, Read, Update, Delete - operações básicas de banco de dados

**SQL:** Structured Query Language - linguagem para consultar bancos de dados

**ORM:** Object-Relational Mapping - conversão entre objetos e tabelas

**Singleton:** Padrão que garante apenas uma instância de uma classe

**Repository:** Padrão que abstrai acesso a dados

**Factory:** Padrão que cria objetos baseado em condições

**Payload:** Dados extras enviados com notificação

**TZDateTime:** Data com fuso horário

**ACID:** Atomicidade, Consistência, Isolamento, Durabilidade

**SQL Injection:** Ataque que explora vulnerabilidades em consultas SQL

---

## APÊNDICE: Códigos Auxiliares

### TodoModel Completo

```dart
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
```

---

## APÊNDICE: Comandos SQL Úteis

### Consultas Avançadas

**Filtrar tarefas pendentes:**
```sql
SELECT * FROM todos WHERE isDone = 0;
```

**Tarefas com lembrete hoje:**
```sql
SELECT * FROM todos
WHERE date(reminder) = date('now');
```

**Contar tarefas por status:**
```sql
SELECT isDone, COUNT(*) as total
FROM todos
GROUP BY isDone;
```

**Buscar por texto:**
```sql
SELECT * FROM todos
WHERE title LIKE '%Flutter%'
   OR description LIKE '%Flutter%';
```

**Últimas 10 tarefas:**
```sql
SELECT * FROM todos
ORDER BY id DESC
LIMIT 10;
```

---

## NOTAS PARA O PROFESSOR

### Observação Importante sobre Notificações

**Push Notifications:**
- Apresentadas apenas como CONCEITO TEÓRICO
- NÃO estão implementadas no projeto
- Use o Slide 6 para explicar a diferença e quando usar
- Deixe claro que o foco da aula é Local Notifications

**Local Notifications:**
- IMPLEMENTADAS e funcionais no projeto
- Código completo disponível para análise
- Demonstração ao vivo é possível e recomendada

### Sugestões de Apresentação

1. **Demonstração ao vivo:**
   - Execute o app durante a aula
   - Mostre criação de tarefas com lembrete
   - Aguarde notificação disparar (use 1 minuto de intervalo para demonstração)
   - Mostre dados persistindo após fechar app
   - Demonstre cancelamento ao concluir tarefa

2. **Atividades práticas:**
   - Divida a turma em grupos
   - Cada grupo implementa um exercício
   - Apresentação dos resultados

3. **Discussão de casos:**
   - "Que tipo de persistência usar para um app de fotos?"
   - "Como implementar chat com notificações?"
   - "Quando migrar de SharedPreferences para SQLite?"

4. **Debugging ao vivo:**
   - Use Android Studio Database Inspector
   - Mostre notificações agendadas
   - Explore arquivo SQLite

### Tempo Estimado

- **Notificações:** 30-40 minutos
- **Persistência geral:** 20 minutos
- **SQLite detalhado:** 40-50 minutos
- **Exercícios práticos:** 30-40 minutos
- **Total:** 2h a 2h30

### Material Complementar

- Instalar Android Studio com emulador
- Plugin Flutter/Dart
- Clone do repositório do projeto
- SQLite browser (DB Browser for SQLite)
