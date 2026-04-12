import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../dao/todo_dao.dart';

class TodoProvider extends ChangeNotifier {
  final _dao = TodoDao();

  List<Todo> _todos = [];
  String _filter = 'all';
  String _searchQuery = '';
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  String get filter => _filter;

  List<Todo> get todos {
    List<Todo> filtered = List.of(_todos);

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

  int get totalCount     => _todos.length;
  int get completedCount => _todos.where((t) => t.isCompleted).length;
  int get activeCount    => _todos.where((t) => !t.isCompleted).length;
  int get dailyCount     => _todos.where((t) => t.isDaily).length;
  int get dailyDoneCount => _todos.where((t) => t.isDaily && t.isCompleted).length;
  double get progress    => _todos.isEmpty ? 0 : completedCount / _todos.length;

  Future<void> init() async {
    await _dao.resetarDiariasVencidas();
    await _carregarTodos();
    await _inserirDadosIniciais();
  }

  Future<void> _inserirDadosIniciais() async {
    if (_todos.isNotEmpty) return;
    final exemplos = [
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
    ];
    for (final t in exemplos) {
      await _dao.salvar(t);
    }
    await _carregarTodos();
  }

  Future<void> _carregarTodos() async {
    _isLoading = true;
    notifyListeners();

    _todos = await _dao.listar();

    _isLoading = false;
    notifyListeners();
  }

  void setFilter(String f) {
    _filter = f;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  Future<void> addTodo(Todo todo) async {
    await _dao.salvar(todo);
    await _carregarTodos();
  }

  Future<void> toggleTodo(String id) async {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final todo = _todos[index];
    final nowCompleted = !todo.isCompleted;
    final updated = todo.copyWith(
      isCompleted: nowCompleted,
      completedAt: nowCompleted ? DateTime.now() : null,
      clearCompletedAt: !nowCompleted,
    );

    await _dao.salvar(updated);
    _todos[index] = updated;
    notifyListeners();
  }

  Future<void> deleteTodo(String id) async {
    await _dao.excluir(id);
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> updateTodo(Todo todo) async {
    await _dao.salvar(todo);
    final index = _todos.indexWhere((t) => t.id == todo.id);
    if (index != -1) {
      _todos[index] = todo;
      notifyListeners();
    }
  }

  Future<void> clearCompleted() async {
    await _dao.excluirConcluidas();
    _todos.removeWhere((t) => t.isCompleted && !t.isDaily);
    notifyListeners();
  }

  Future<void> shakeClear() async {
    await _dao.excluirTodos();
    _todos.clear();
    notifyListeners();
  }
}