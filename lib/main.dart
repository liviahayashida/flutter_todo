import 'package:flutter/material.dart';
import 'package:flutter_todo/controller/todo_controller.dart';
import 'package:flutter_todo/material_app.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TodoController(),
      child: MainApp(),
    ),
  );
}
