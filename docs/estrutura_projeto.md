# Estrutura do Projeto Flutter Todo

## Visao Geral da Arquitetura

Este projeto utiliza uma arquitetura em camadas baseada no padrao MVC (Model-View-Controller) adaptado para Flutter, com adicao de camadas de Repository e Service para maior organizacao e separacao de responsabilidades.

### Camadas da Aplicacao

```
┌─────────────────────────────────────────────┐
│              VIEW (Interface)               │
│         (todo_screen.dart, widgets)         │
└──────────────────┬──────────────────────────┘
                   │ Eventos do usuario
                   ▼
┌─────────────────────────────────────────────┐
│           CONTROLLER (Logica)               │
│         (TodoController - Provider)         │
└──────────────────┬──────────────────────────┘
                   │ Operacoes CRUD
                   ▼
┌─────────────────────────────────────────────┐
│         REPOSITORY (Persistencia)           │
│    (TodoRepositoryFactory + Implementacoes) │
└──────────────────┬──────────────────────────┘
                   │
        ┌──────────┴──────────┐
        ▼                     ▼
┌──────────────┐      ┌──────────────┐
│   SQLite     │      │   SharedPref │
│ (Mobile/Web) │      │    (Web)     │
└──────────────┘      └──────────────┘

         SERVICE (Auxiliar)
    ┌────────────────────────┐
    │  NotificationService   │
    └────────────────────────┘
              │
              ▼
    ┌────────────────────────┐
    │ flutter_local_notify   │
    └────────────────────────┘
```

---

## Estrutura de Pastas

```
lib/
├── main.dart                      # Ponto de entrada da aplicacao
├── material_app.dart              # Configuracao do MaterialApp
│
├── model/                         # Camada de DADOS
│   └── todo_model.dart           # Entidade Todo
│
├── view/                          # Camada de INTERFACE
│   ├── todo_screen.dart          # Tela principal
│   └── splash_screen.dart        # Tela de inicializacao
│
├── controller/                    # Camada de LOGICA
│   └── todo_controller.dart      # Gerenciamento de estado
│
├── repository/                    # Camada de PERSISTENCIA
│   ├── todo_repository.dart      # Interface abstrata
│   ├── todo_repository_factory.dart  # Factory Pattern
│   ├── sqlite_todo_repository.dart   # Implementacao SQLite
│   └── shared_preferences_todo_repository.dart  # Implementacao Web
│
├── service/                       # Camada de SERVICOS
│   └── notification_service.dart # Servico de notificacoes
│
└── widgets/                       # COMPONENTES REUTILIZAVEIS
    └── datetime_widget.dart      # Widget de selecao de data/hora
```

---

## Detalhamento das Camadas

### 1. MODEL (Camada de Dados)

**Arquivo:** `lib/model/todo_model.dart`

**Responsabilidade:** Representar a entidade de dados da aplicacao.

**Caracteristicas:**
- Define a estrutura de um Todo (tarefa)
- Atributos: `id`, `title`, `description`, `isDone`, `reminder`
- Metodos de serializacao: `toMap()` e `fromMap()`
- Metodo `copyWith()` para criar copias com modificacoes

**Exemplo de uso:**
```dart
TodoModel todo = TodoModel(
  title: 'Estudar Flutter',
  description: 'Revisar conceitos de arquitetura',
  isDone: false,
  reminder: DateTime.now().add(Duration(hours: 2)),
);
```

---

### 2. VIEW (Camada de Interface)

**Arquivos:**
- `lib/view/todo_screen.dart` - Tela principal da aplicacao
- `lib/view/splash_screen.dart` - Tela de inicializacao

**Responsabilidade:** Apresentar a interface grafica e capturar eventos do usuario.

**Caracteristicas:**
- Consome dados do Controller via Provider
- Nao contem logica de negocio
- Apenas renderiza a UI e delega acoes ao Controller
- Usa widgets nativos do Flutter (Scaffold, ListView, FloatingActionButton, etc.)

**Comunicacao:**
```dart
// Leitura de dados
final controller = Provider.of<TodoController>(context);
final todos = controller.todos;

// Disparo de acoes
onPressed: () => controller.addTodo(todo)
```

---

### 3. CONTROLLER (Camada de Logica)

**Arquivo:** `lib/controller/todo_controller.dart`

**Responsabilidade:** Gerenciar o estado da aplicacao e orquestrar operacoes.

**Caracteristicas:**
- Extende `ChangeNotifier` (padrao Observer via Provider)
- Mantem a lista de todos em memoria
- Coordena operacoes entre Repository e Service
- Notifica a View sobre mudancas de estado

**Metodos principais:**
```dart
loadTodos()        // Carrega todos do banco
addTodo()          // Adiciona novo todo e agenda notificacao
updateTodoAt()     // Atualiza todo e reagenda notificacao
toggleTodoAt()     // Marca/desmarca como concluido
removeTodoAt()     // Remove todo e cancela notificacao
```

**Fluxo de operacao:**
```
Usuario clica "Adicionar" → View chama controller.addTodo() →
Controller salva no Repository → Controller agenda notificacao →
Controller recarrega lista → Controller notifica View (notifyListeners) →
View se reconstroi com novos dados
```

---

### 4. REPOSITORY (Camada de Persistencia)

**Arquivos:**
- `todo_repository.dart` - Interface abstrata (contrato)
- `todo_repository_factory.dart` - Factory para criar implementacao adequada
- `sqlite_todo_repository.dart` - Implementacao para mobile/desktop
- `shared_preferences_todo_repository.dart` - Implementacao para web

**Responsabilidade:** Abstrair a persistencia de dados.

#### 4.1 TodoRepository (Interface)

Define o contrato que todas as implementacoes devem seguir:
```dart
abstract class TodoRepository {
  Future<int> insertTodo(TodoModel todo);
  Future<List<TodoModel>> getTodos();
  Future<int> updateTodo(TodoModel todo);
  Future<int> deleteTodo(int id);
  Future<void> close();
}
```

#### 4.2 TodoRepositoryFactory (Factory Pattern)

Decide qual implementacao usar baseado na plataforma:
```dart
static TodoRepository create() {
  if (kIsWeb) {
    return SharedPreferencesTodRepository();  // Para web
  } else {
    return SQLiteTodoRepository();  // Para mobile/desktop
  }
}
```

**Vantagem:** O Controller nao precisa saber qual banco esta usando!

#### 4.3 SQLiteTodoRepository

**Quando usar:** Mobile (Android/iOS) e Desktop (Windows/macOS/Linux)

**Caracteristicas:**
- Usa o pacote `sqflite`
- Banco de dados relacional local
- Melhor performance para operacoes complexas
- Suporta queries SQL

**Estrutura da tabela:**
```sql
CREATE TABLE todos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  isDone INTEGER NOT NULL,
  reminder TEXT
)
```

#### 4.4 SharedPreferencesTodRepository

**Quando usar:** Aplicacao Web

**Caracteristicas:**
- Usa o pacote `shared_preferences`
- Armazena dados como JSON
- Limitacao: SQLite nao funciona no navegador
- Adequado para dados simples

---

### 5. SERVICE (Camada de Servicos)

**Arquivo:** `lib/service/notification_service.dart`

**Responsabilidade:** Gerenciar notificacoes locais da aplicacao.

**Caracteristicas:**
- Padrao Singleton (unica instancia)
- Usa o pacote `flutter_local_notifications`
- Compativel com Android, iOS e Web
- Gerencia permissoes de notificacao

**Metodos principais:**
```dart
initialize()                      // Inicializa o servico de notificacoes
scheduleNotification()            // Agenda notificacao futura
cancelNotification()              // Cancela notificacao especifica
cancelAllNotifications()          // Cancela todas as notificacoes
showImmediateNotification()       // Mostra notificacao imediata
```

**Integracao com Controller:**
```dart
// Ao adicionar todo com lembrete
if (todo.reminder != null) {
  await _notificationService.scheduleNotification(
    id: todo.id!,
    title: 'Lembrete de Tarefa',
    body: todo.title,
    scheduledDate: todo.reminder!,
  );
}

// Ao remover todo
await _notificationService.cancelNotification(todoId);
```

---

### 6. WIDGETS (Componentes Reutilizaveis)

**Arquivo:** `lib/widgets/datetime_widget.dart`

**Responsabilidade:** Fornecer componentes UI reutilizaveis.

**DateTimePickerWidget:**
- Widget Stateful customizado
- Permite selecionar data e hora
- Usa `showDatePicker()` e `showTimePicker()` nativos do Flutter
- Callback `onDateTimeChanged` para notificar mudancas

**Exemplo de uso:**
```dart
DateTimePickerWidget(
  initialDateTime: todo.reminder,
  onDateTimeChanged: (DateTime? newDateTime) {
    // Atualizar estado com nova data/hora
  },
)
```

---

## Padroes de Projeto Utilizados

### 1. Repository Pattern

**Onde:** Camada de Repository

**Objetivo:** Abstrair a logica de acesso a dados.

**Beneficios:**
- O Controller nao precisa saber como os dados sao armazenados
- Facil trocar SQLite por outro banco sem alterar o Controller
- Facilita testes unitarios (mock do repository)

**Implementacao:**
```
Interface (TodoRepository)
    ↓
Factory decide qual implementacao usar
    ↓
SQLiteTodoRepository OU SharedPreferencesTodRepository
```

---

### 2. Factory Pattern

**Onde:** `TodoRepositoryFactory`

**Objetivo:** Criar a instancia correta do Repository baseado na plataforma.

**Beneficios:**
- Logica de decisao centralizada
- Codigo limpo no Controller
- Facil adicionar novas implementacoes

**Codigo:**
```dart
final repository = TodoRepositoryFactory.create();
// Automaticamente retorna SQLite ou SharedPreferences
```

---

### 3. Singleton Pattern

**Onde:** `NotificationService`

**Objetivo:** Garantir uma unica instancia do servico de notificacoes.

**Beneficios:**
- Evita multiplas inicializacoes do plugin de notificacoes
- Estado compartilhado em toda a aplicacao
- Economia de recursos

**Implementacao:**
```dart
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();
  // ...
}
```

---

### 4. Observer Pattern (via Provider)

**Onde:** `TodoController` + `ChangeNotifier`

**Objetivo:** Notificar a View sobre mudancas de estado.

**Beneficios:**
- Atualizacao automatica da UI
- Desacoplamento entre View e Controller
- Gerenciamento de estado reativo

**Fluxo:**
```
Controller.addTodo() → modifica _todos →
notifyListeners() → Provider notifica Widgets →
Widgets se reconstroem automaticamente
```

**Configuracao:**
```dart
// main.dart
ChangeNotifierProvider(
  create: (_) => TodoController(),
  child: MainApp(),
)

// view
Consumer<TodoController>(
  builder: (context, controller, child) {
    return ListView.builder(
      itemCount: controller.todos.length,
      // ...
    );
  },
)
```

---

## Fluxo de Dados Completo

### Exemplo: Adicionar uma Nova Tarefa

```
1. Usuario preenche formulario e clica em "Salvar"
   ↓
2. View captura evento e chama:
   controller.addTodo(todo)
   ↓
3. TodoController executa:
   a) repository.insertTodo(todo)
      ↓
   b) TodoRepositoryFactory decide qual implementacao usar
      ↓
   c) SQLiteTodoRepository (ou SharedPref) salva no banco
      ↓
   d) Retorna o ID gerado para o Controller
   ↓
4. TodoController recarrega a lista:
   loadTodos() → repository.getTodos()
   ↓
5. Se todo tem reminder:
   NotificationService.scheduleNotification(...)
   ↓
6. Controller chama:
   notifyListeners()
   ↓
7. Provider detecta mudanca e notifica todos os Widgets ouvintes
   ↓
8. View se reconstroi automaticamente com a lista atualizada
```

---

### Exemplo: Marcar Tarefa como Concluida

```
1. Usuario clica no checkbox da tarefa
   ↓
2. View chama:
   controller.toggleTodoAt(index)
   ↓
3. TodoController:
   a) Inverte o valor de isDone da tarefa
   b) Chama updateTodoAt(todo)
      ↓
4. updateTodoAt executa:
   a) Cancela notificacao anterior (se existir)
   b) repository.updateTodo(todo)
   c) Recarrega lista
   d) Se nao concluido e tem reminder: agenda nova notificacao
   ↓
5. notifyListeners() → View se atualiza
```

---

## Dependencias Principais

### 1. provider (^6.1.5)

**Proposito:** Gerenciamento de estado

**Uso:**
- Injecao de dependencia do TodoController
- Notificacao automatica de mudancas para a View

---

### 2. sqflite (^2.4.2)

**Proposito:** Banco de dados SQLite local

**Uso:**
- Persistencia de tarefas em mobile/desktop
- Operacoes CRUD relacionais

---

### 3. shared_preferences (^2.3.2)

**Proposito:** Armazenamento chave-valor

**Uso:**
- Persistencia de tarefas na plataforma web
- Alternativa ao SQLite para navegadores

---

### 4. flutter_local_notifications (^17.2.2)

**Proposito:** Notificacoes locais

**Uso:**
- Agendar lembretes para tarefas
- Notificacoes push locais (nao requer servidor)

---

### 5. timezone (^0.9.4)

**Proposito:** Manipulacao de fusos horarios

**Uso:**
- Agendar notificacoes no horario correto
- Necessario para flutter_local_notifications

---

### 6. path (^1.9.1)

**Proposito:** Manipulacao de caminhos de arquivos

**Uso:**
- Localizar o caminho do banco SQLite
- Compatibilidade multi-plataforma

---

## Vantagens desta Arquitetura

### 1. Separacao de Responsabilidades
Cada camada tem uma funcao clara e bem definida.

### 2. Testabilidade
Facil criar mocks das camadas para testes unitarios.

### 3. Manutenibilidade
Alteracoes em uma camada nao afetam as outras.

### 4. Escalabilidade
Facil adicionar novos recursos sem quebrar codigo existente.

### 5. Reusabilidade
Componentes (widgets, services) podem ser reutilizados.

### 6. Multi-plataforma
Factory Pattern permite suportar Web e Mobile com o mesmo codigo.

---

## Fluxo de Inicializacao da Aplicacao

```dart
// main.dart
void main() async {
  // 1. Garantir que bindings do Flutter estao inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializar servico de notificacoes
  await NotificationService().initialize();

  // 3. Criar instancia do Controller
  final controller = TodoController();

  // 4. Carregar todos salvos do banco
  await controller.loadTodos();

  // 5. Iniciar aplicacao com Provider
  runApp(
    ChangeNotifierProvider(
      create: (_) => controller,
      child: MainApp(),
    ),
  );
}
```

**Ordem importante:**
1. Inicializar bindings (necessario para async antes de runApp)
2. Inicializar servicos (notificacoes)
3. Carregar dados (evitar tela vazia no inicio)
4. Prover Controller para toda a arvore de widgets
5. Executar aplicacao

---

## Resumo: Comunicacao entre Camadas

```
VIEW
  ├─ Le dados de: Controller (via Provider)
  └─ Envia acoes para: Controller (via metodos publicos)

CONTROLLER
  ├─ Le dados de: Repository
  ├─ Usa servicos de: NotificationService
  └─ Notifica: View (via notifyListeners)

REPOSITORY
  ├─ Implementa: Interface TodoRepository
  ├─ Criado por: TodoRepositoryFactory
  └─ Persiste em: SQLite ou SharedPreferences

SERVICE
  ├─ Padrao: Singleton
  ├─ Usa: Plugins nativos (flutter_local_notifications)
  └─ Chamado por: Controller
```

---

## Proximos Passos para Evolucao do Projeto

1. Adicionar testes unitarios para cada camada
2. Implementar filtros e busca de tarefas
3. Adicionar categorias/tags para tarefas
4. Implementar sincronizacao com backend (Firebase/REST API)
5. Adicionar autenticacao de usuario
6. Melhorar UX com animacoes e transicoes
7. Implementar tema claro/escuro
8. Adicionar suporte a anexos (imagens, arquivos)

---

## Conclusao

Esta arquitetura em camadas proporciona:

- Codigo organizado e facil de entender
- Separacao clara de responsabilidades
- Facilidade para testar e manter
- Suporte multi-plataforma (Web, Mobile, Desktop)
- Uso de padroes de projeto consolidados
- Base solida para evolucao futura

O projeto serve como excelente exemplo de boas praticas em Flutter e pode ser usado como template para aplicacoes mais complexas.
