import 'package:uuid/uuid.dart';

enum TodoPriority { low, medium, high }

class Todo {
  final String id;
  String title;
  String? description;
  bool isCompleted;
  TodoPriority priority;
  DateTime createdAt;
  String? category;

  /// Se true, a tarefa é diária: reseta isCompleted todo dia automaticamente.
  bool isDaily;

  /// Data em que foi marcada como concluída (para lógica de reset diário).
  DateTime? completedAt;

  Todo({
    String? id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.priority = TodoPriority.medium,
    DateTime? createdAt,
    this.category,
    this.isDaily = false,
    this.completedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Todo copyWith({
    String? title,
    String? description,
    bool? isCompleted,
    TodoPriority? priority,
    String? category,
    bool? isDaily,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      category: category ?? this.category,
      isDaily: isDaily ?? this.isDaily,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  /// Verifica se uma tarefa diária precisa ser resetada (completedAt é de ontem ou antes).
  bool get needsDailyReset {
    if (!isDaily || !isCompleted || completedAt == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final completedDay = DateTime(
        completedAt!.year, completedAt!.month, completedAt!.day);
    return completedDay.isBefore(today);
  }
}