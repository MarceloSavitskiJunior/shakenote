import 'package:uuid/uuid.dart';

enum TodoPriority { low, medium, high }

class Todo {
  static const String NOME_TABELA       = 'todos';
  static const String CAMPO_ID          = 'id';
  static const String CAMPO_TITLE       = 'title';
  static const String CAMPO_DESCRIPTION = 'description';
  static const String CAMPO_IS_COMPLETED = 'is_completed';
  static const String CAMPO_PRIORITY    = 'priority';
  static const String CAMPO_CREATED_AT  = 'created_at';
  static const String CAMPO_CATEGORY    = 'category';
  static const String CAMPO_IS_DAILY    = 'is_daily';
  static const String CAMPO_COMPLETED_AT = 'completed_at';

  String id;
  String title;
  String? description;
  bool isCompleted;
  TodoPriority priority;
  DateTime createdAt;
  String? category;
  bool isDaily;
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

  Map<String, dynamic> toMap() {
    return {
      CAMPO_ID:           id,
      CAMPO_TITLE:        title,
      CAMPO_DESCRIPTION:  description,
      CAMPO_IS_COMPLETED: isCompleted ? 1 : 0,
      CAMPO_PRIORITY:     priority.index,
      CAMPO_CREATED_AT:   createdAt.toIso8601String(),
      CAMPO_CATEGORY:     category,
      CAMPO_IS_DAILY:     isDaily ? 1 : 0,
      CAMPO_COMPLETED_AT: completedAt?.toIso8601String(),
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id:          map[CAMPO_ID] as String,
      title:       map[CAMPO_TITLE] as String,
      description: map[CAMPO_DESCRIPTION] as String?,
      isCompleted: (map[CAMPO_IS_COMPLETED] as int) == 1,
      priority:    TodoPriority.values[map[CAMPO_PRIORITY] as int],
      createdAt:   DateTime.parse(map[CAMPO_CREATED_AT] as String),
      category:    map[CAMPO_CATEGORY] as String?,
      isDaily:     (map[CAMPO_IS_DAILY] as int) == 1,
      completedAt: map[CAMPO_COMPLETED_AT] != null
          ? DateTime.parse(map[CAMPO_COMPLETED_AT] as String)
          : null,
    );
  }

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
      id:          id,
      title:       title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority:    priority ?? this.priority,
      createdAt:   createdAt,
      category:    category ?? this.category,
      isDaily:     isDaily ?? this.isDaily,
      completedAt: clearCompletedAt
          ? null
          : (completedAt ?? this.completedAt),
    );
  }

  bool get needsDailyReset {
    if (!isDaily || !isCompleted || completedAt == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final completedDay = DateTime(
        completedAt!.year, completedAt!.month, completedAt!.day);
    return completedDay.isBefore(today);
  }
}