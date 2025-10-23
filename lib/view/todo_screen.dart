import 'package:flutter/material.dart';
import 'package:flutter_todo/controller/todo_controller.dart';
import 'package:flutter_todo/model/todo_model.dart';
import 'package:flutter_todo/service/notification_service.dart';
import 'package:flutter_todo/widgets/datetime_widget.dart';
import 'package:provider/provider.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TodoController>(context, listen: false).loadTodos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<TodoController>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Todo List"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: () => _testNotification(),
            tooltip: 'Testar Notificação',
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: controller.todos.length,
        itemBuilder: (context, index) {
          final todo = controller.todos[index];
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              elevation: 3,
              child: ListTile(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: TextStyle(
                        decoration: todo.isDone
                            ? TextDecoration.lineThrough
                            : null,
                        fontSize: 16,
                      ),
                    ),
                    todo.description != null && todo.description!.isNotEmpty
                        ? Text(
                            todo.description!,
                            style: TextStyle(
                              decoration: todo.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                              fontSize: 16,
                            ),
                          )
                        : const SizedBox.shrink(),

                    const SizedBox(height: 4),
                    Text(
                      todo.reminder != null
                          ? '🗓️ ${todo.reminder!.day}.${todo.reminder!.month}.${todo.reminder!.year} - ⏰ ${todo.reminder!.hour}:${todo.reminder!.minute.toString().padLeft(2, '0')}'
                          : 'Sem lembrete',
                      style: TextStyle(
                        color: todo.reminder != null
                            ? Colors.black
                            : Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                leading: Checkbox(
                  value: todo.isDone,
                  onChanged: (_) => controller.toggleTodoAt(index),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      onPressed: () =>
                          _showEditDialog(context, controller, index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => controller.removeTodoAt(index),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, controller),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showEditDialog(
    BuildContext context,
    TodoController controller,
    int index,
  ) {
    final textTitleController = TextEditingController(
      text: controller.todos[index].title,
    );

    final textDescriptionController = TextEditingController(
      text: controller.todos[index].description,
    );
    DateTime? selectedReminder = controller.todos[index].reminder;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Editar Tarefa"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: textTitleController, autofocus: true),
            TextField(
              controller: textDescriptionController,
              autofocus: true,
              decoration: const InputDecoration(labelText: "Descrição"),
            ),
            const SizedBox(height: 10),
            DateTimePickerWidget(
              initialDateTime: selectedReminder,
              onDateTimeChanged: (dateTime) => selectedReminder = dateTime,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final updated = controller.todos[index].copyWith(
                title: textTitleController.text,
                reminder: selectedReminder,
                description: textDescriptionController.text,
              );
              controller.updateTodoAt(updated);

              Navigator.pop(context);
            },
            child: const Text("Salvar"),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context, TodoController controller) {
    final textTitleController = TextEditingController();
    final textDescriptionController = TextEditingController();
    DateTime? selectedReminder;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nova Tarefa"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textTitleController,
              autofocus: true,
              decoration: const InputDecoration(labelText: "Título"),
            ),
            TextField(
              controller: textDescriptionController,
              autofocus: true,
              decoration: const InputDecoration(labelText: "Descrição"),
            ),
            const SizedBox(height: 10),
            DateTimePickerWidget(
              onDateTimeChanged: (dateTime) => selectedReminder = dateTime,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (textTitleController.text.isNotEmpty) {
                final novoTodo = TodoModel(
                  title: textTitleController.text,
                  description: textDescriptionController.text,
                  reminder: selectedReminder,
                  isDone: false,
                );
                controller.addTodo(novoTodo);
              }
              Navigator.pop(context);
            },
            child: const Text("Adicionar"),
          ),
        ],
      ),
    );
  }

  void _testNotification() async {
    await NotificationService().showImmediateNotification(
      id: 999,
      title: 'Teste de Notificação',
      body: 'Esta é uma notificação de teste do seu app Todo!',
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notificação de teste enviada!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
}
