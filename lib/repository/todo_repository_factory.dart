import 'package:flutter/foundation.dart';
import 'todo_repository.dart';
import 'sqlite_todo_repository.dart';
import 'shared_preferences_todo_repository.dart';

/// Factory para criar a implementação adequada do repositório
/// baseado na plataforma onde a aplicação está rodando
class TodoRepositoryFactory {
  /// Cria uma instância do repositório adequado para a plataforma atual
  /// 
  /// - Web: Usa SharedPreferences (SQLite não está disponível)
  /// - Mobile/Desktop: Usa SQLite (melhor performance e recursos)
  static TodoRepository create() {
    if (kIsWeb) {
      // Para web, usa SharedPreferences
      return SharedPreferencesTodRepository();
    } else {
      // Para mobile e desktop, usa SQLite
      return SQLiteTodoRepository();
    }
  }

  /// Método alternativo que permite especificar manualmente qual implementação usar
  /// Útil para testes ou casos específicos
  static TodoRepository createSpecific({required bool useWeb}) {
    if (useWeb) {
      return SharedPreferencesTodRepository();
    } else {
      return SQLiteTodoRepository();
    }
  }
}
