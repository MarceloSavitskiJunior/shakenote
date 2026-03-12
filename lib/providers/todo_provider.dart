import 'package:flutter/foundation.dart';
import '../models/todo.dart';

class TodoProvider extends ChangeNotifier {
  List<Todo> _todos = [
    Todo(
      title: 'Dar comida ao Whiskers 🐱',
      description: 'Não esquecer a ração premium',
      priority: TodoPriority.high,
      category: 'Pets',
      isDaily: true,
    ),
    Todo(
      title: 'Reunião de equipe',
      description: 'Apresentar resultados do Q3',
      priority: TodoPriority.high,
      category: 'Trabalho',
    ),
    Todo(
      title: 'Beber 2L de água 💧',
      priority: TodoPriority.medium,
      category: 'Saúde',
      isDaily: true,
    ),
    Todo(
      title: 'Comprar petiscos de gato',
      priority: TodoPriority.medium,
      category: 'Compras',
    ),
    Todo(
      title: 'Ler 30 min de Flutter 📖',
      priority: TodoPriority.low,
      category: 'Estudo',
      isDaily: true,
    ),
    Todo(
      title: 'Academia',
      isCompleted: true,
      priority: TodoPriority.medium,
      category: 'Saúde',
    ),
  ];

  String _filter = 'all'; // all, active, completed, daily
  String _searchQuery = '';

  TodoProvider() {
    _resetDailyTasks();
  }

  /// Reseta automaticamente as tarefas diárias que foram concluídas em dias anteriores.
  void _resetDailyTasks() {
    bool changed = false;
    for (int i = 0; i < _todos.length; i++) {
      if (_todos[i].needsDailyReset) {
        _todos[i] = _todos[i].copyWith(
          isCompleted: false,
          clearCompletedAt: true,
        );
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  List<Todo> get todos {
    _resetDailyTasks();

    List<Todo> filtered = _todos;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((t) =>
      t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (t.description
              ?.toLowerCase()
              .contains(_searchQuery.toLowerCase()) ??
              false))
          .toList();
    }

    switch (_filter) {
      case 'active':
        return filtered.where((t) => !t.isCompleted).toList();
      case 'completed':
        return filtered.where((t) => t.isCompleted).toList();
      case 'daily':
        return filtered.where((t) => t.isDaily).toList();
      default:
        return filtered;
    }
  }

  int get totalCount => _todos.length;
  int get completedCount => _todos.where((t) => t.isCompleted).length;
  int get activeCount => _todos.where((t) => !t.isCompleted).length;
  int get dailyCount => _todos.where((t) => t.isDaily).length;
  int get dailyDoneCount =>
      _todos.where((t) => t.isDaily && t.isCompleted).length;
  String get filter => _filter;
  double get progress =>
      _todos.isEmpty ? 0 : completedCount / _todos.length;

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addTodo(Todo todo) {
    _todos.insert(0, todo);
    notifyListeners();
  }

  void toggleTodo(String id) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      final todo = _todos[index];
      final nowCompleted = !todo.isCompleted;
      _todos[index] = todo.copyWith(
        isCompleted: nowCompleted,
        completedAt: nowCompleted ? DateTime.now() : null,
        clearCompletedAt: !nowCompleted,
      );
      notifyListeners();
    }
  }

  void deleteTodo(String id) {
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void updateTodo(Todo todo) {
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _todos[index] = todo;
      notifyListeners();
    }
  }

  void clearCompleted() {
    _todos.removeWhere((t) => t.isCompleted && !t.isDaily);
    notifyListeners();
  }

  void shakeClear() {
    _todos.clear();
    notifyListeners();
  }
}