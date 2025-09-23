import 'package:flutter/material.dart';
import 'package:flutter_todo/view/todo_screen.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        '/': (context) => TodoScreen(),
      },
    );
  }
}
