import 'package:flutter/foundation.dart';
import '../models/achievements.dart';
import '../models/todo.dart';
import '../dao/todo_dao.dart';
import '../providers/achievements_provider.dart';

class TodoProvider extends ChangeNotifier {
  final _dao = TodoDao();

  AchievementsProvider? achievementsProvider;

  List<Todo> _todos = [];
  String _filter = 'all';
  String _searchQuery = '';
  bool _isLoading = false;
  int _shakeCount = 0;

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

    final total = await _dao.contarTotal();
    achievementsProvider?.onTarefaCriada(total);

    if (todo.category == 'Pets') {
      achievementsProvider?.registrarEvento(AchievementType.totalCreated, 1);
    }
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

    if (nowCompleted) {
      final totalDone = await _dao.contarConcluidas();
      achievementsProvider?.onTarefaConcluida(totalDone);

      final todasDiarias = _todos.where((t) => t.isDaily).every((t) => t.isCompleted);
      if (todasDiarias && dailyCount > 0) {
        achievementsProvider?.onDiariasConcluidas(1);
      }
    }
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
    _shakeCount++;
    notifyListeners();

    achievementsProvider?.onShakeUsado(_shakeCount);
  }
}