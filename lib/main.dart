import 'package:flutter/material.dart';
import 'package:flutter_todo/controller/todo_controller.dart';
import 'package:flutter_todo/material_app.dart';
import 'package:flutter_todo/service/notification_service.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar serviço de notificações
  await NotificationService().initialize();

  final controller = TodoController();
  await controller.loadTodos();

  runApp(
    ChangeNotifierProvider(
      create: (_) => controller,
      child: MainApp(),
    ),
  );
}
