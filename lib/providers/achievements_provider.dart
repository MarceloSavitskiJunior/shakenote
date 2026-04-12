import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final Color color;
  final int requiredCount;
  final AchievementType type;
  bool isUnlocked;
  int currentProgress;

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
  });

  double get progress =>
      requiredCount == 0 ? 1.0 : (currentProgress / requiredCount).clamp(0.0, 1.0);
}

enum AchievementType { totalCompleted, streak, dailyCompleted, totalCreated }

class AchievementsProvider extends ChangeNotifier {
  int totalCompleted = 3;
  int currentStreak = 2;
  int dailyCompleted = 1;
  int totalCreated = 6;

  List<Achievement> get achievements => [
    Achievement(
      id: 'first_step',
      title: 'Primeiros Passos',
      description: 'Complete sua primeira tarefa',
      emoji: '🐾',
      color: const Color(0xFFFF8C42),
      requiredCount: 1,
      type: AchievementType.totalCompleted,
      isUnlocked: totalCompleted >= 1,
      currentProgress: totalCompleted.clamp(0, 1),
    ),
    Achievement(
      id: 'getting_started',
      title: 'Começando Bem',
      description: 'Complete 5 tarefas',
      emoji: '⭐',
      color: const Color(0xFFFFD700),
      requiredCount: 5,
      type: AchievementType.totalCompleted,
      isUnlocked: totalCompleted >= 5,
      currentProgress: totalCompleted.clamp(0, 5),
    ),
    Achievement(
      id: 'productive',
      title: 'Produtivo',
      description: 'Complete 20 tarefas',
      emoji: '🔥',
      color: const Color(0xFFFF6B35),
      requiredCount: 20,
      type: AchievementType.totalCompleted,
      isUnlocked: totalCompleted >= 20,
      currentProgress: totalCompleted.clamp(0, 20),
    ),
    Achievement(
      id: 'centurion',
      title: 'Centurião',
      description: 'Complete 100 tarefas',
      emoji: '🏆',
      color: const Color(0xFFFFD700),
      requiredCount: 100,
      type: AchievementType.totalCompleted,
      isUnlocked: totalCompleted >= 100,
      currentProgress: totalCompleted.clamp(0, 100),
    ),
    Achievement(
      id: 'streak_3',
      title: 'Em Sequência',
      description: 'Complete tarefas diárias por 3 dias seguidos',
      emoji: '📅',
      color: const Color(0xFF9B5DE5),
      requiredCount: 3,
      type: AchievementType.streak,
      isUnlocked: currentStreak >= 3,
      currentProgress: currentStreak.clamp(0, 3),
    ),
    Achievement(
      id: 'streak_7',
      title: 'Uma Semana',
      description: '7 dias seguidos completando tarefas diárias',
      emoji: '🗓️',
      color: const Color(0xFF9B5DE5),
      requiredCount: 7,
      type: AchievementType.streak,
      isUnlocked: currentStreak >= 7,
      currentProgress: currentStreak.clamp(0, 7),
    ),
    Achievement(
      id: 'streak_30',
      title: 'Mês Perfeito',
      description: '30 dias de sequência!',
      emoji: '💎',
      color: const Color(0xFF00B4D8),
      requiredCount: 30,
      type: AchievementType.streak,
      isUnlocked: currentStreak >= 30,
      currentProgress: currentStreak.clamp(0, 30),
    ),
    Achievement(
      id: 'daily_hero',
      title: 'Herói Diário',
      description: 'Complete todas as tarefas diárias num dia',
      emoji: '🌟',
      color: const Color(0xFFFF6B9D),
      requiredCount: 1,
      type: AchievementType.dailyCompleted,
      isUnlocked: dailyCompleted >= 1,
      currentProgress: dailyCompleted.clamp(0, 1),
    ),
    Achievement(
      id: 'planner',
      title: 'Planejador',
      description: 'Crie 10 tarefas',
      emoji: '📝',
      color: const Color(0xFF52B788),
      requiredCount: 10,
      type: AchievementType.totalCreated,
      isUnlocked: totalCreated >= 10,
      currentProgress: totalCreated.clamp(0, 10),
    ),
    Achievement(
      id: 'organizer',
      title: 'Organizador',
      description: 'Crie 50 tarefas',
      emoji: '🗂️',
      color: const Color(0xFF52B788),
      requiredCount: 50,
      type: AchievementType.totalCreated,
      isUnlocked: totalCreated >= 50,
      currentProgress: totalCreated.clamp(0, 50),
    ),
    Achievement(
      id: 'cat_friend',
      title: 'Amigo do Whiskers',
      description: 'Crie uma tarefa com categoria "Pets"',
      emoji: '🐱',
      color: const Color(0xFFFF8C42),
      requiredCount: 1,
      type: AchievementType.totalCreated,
      isUnlocked: true,
      currentProgress: 1,
    ),
    Achievement(
      id: 'shaker',
      title: 'Abanador',
      description: 'Use o shake 5 vezes',
      emoji: '📳',
      color: const Color(0xFFFF9F1C),
      requiredCount: 5,
      type: AchievementType.totalCompleted,
      isUnlocked: false,
      currentProgress: 2,
    ),
  ];

  int get unlockedCount => achievements.where((a) => a.isUnlocked).length;
  int get totalCount => achievements.length;
}