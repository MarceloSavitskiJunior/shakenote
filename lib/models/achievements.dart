import 'package:flutter/material.dart';

enum AchievementType { totalCompleted, streak, dailyCompleted, totalCreated, shakeUsed }

class Achievement {
  static const String NOME_TABELA        = 'achievements';
  static const String CAMPO_ID           = 'id';
  static const String CAMPO_IS_UNLOCKED  = 'is_unlocked';
  static const String CAMPO_PROGRESS     = 'current_progress';
  static const String CAMPO_UNLOCKED_AT  = 'unlocked_at';

  final String id;
  final String title;
  final String description;
  final String emoji;
  final Color color;
  final int requiredCount;
  final AchievementType type;
  bool isUnlocked;
  int currentProgress;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.color,
    required this.requiredCount,
    required this.type,
    this.isUnlocked = false,
    this.currentProgress = 0,
    this.unlockedAt,
  });

  double get progress =>
      requiredCount == 0 ? 1.0 : (currentProgress / requiredCount).clamp(0.0, 1.0);

  Map<String, dynamic> toMap() {
    return {
      CAMPO_ID:          id,
      CAMPO_IS_UNLOCKED: isUnlocked ? 1 : 0,
      CAMPO_PROGRESS:    currentProgress,
      CAMPO_UNLOCKED_AT: unlockedAt?.toIso8601String(),
    };
  }

  void applyFromMap(Map<String, dynamic> map) {
    isUnlocked      = (map[CAMPO_IS_UNLOCKED] as int) == 1;
    currentProgress = map[CAMPO_PROGRESS] as int;
    unlockedAt      = map[CAMPO_UNLOCKED_AT] != null
        ? DateTime.parse(map[CAMPO_UNLOCKED_AT] as String)
        : null;
  }
}