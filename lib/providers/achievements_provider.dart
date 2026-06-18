import 'package:flutter/material.dart';
import '../dao/achievements_dao.dart';
import '../models/achievements.dart';

class AchievementsProvider extends ChangeNotifier {
  final _dao = AchievementDao();

  List<Achievement> _achievements = [];
  bool _isLoading = false;

  bool get isLoading    => _isLoading;
  int get unlockedCount => _achievements.where((a) => a.isUnlocked).length;
  int get totalCount    => _achievements.length;
  List<Achievement> get achievements => List.unmodifiable(_achievements);

  static List<Achievement> get _catalogo => [
    Achievement(
      id: 'first_step',
      title: 'Primeiros Passos',
      description: 'Complete sua primeira tarefa',
      emoji: '🐾',
      color: const Color(0xFFFF8C42),
      requiredCount: 1,
      type: AchievementType.totalCompleted,
    ),
    Achievement(
      id: 'getting_started',
      title: 'Começando Bem',
      description: 'Complete 5 tarefas',
      emoji: '⭐',
      color: const Color(0xFFFFD700),
      requiredCount: 5,
      type: AchievementType.totalCompleted,
    ),
    Achievement(
      id: 'productive',
      title: 'Produtivo',
      description: 'Complete 20 tarefas',
      emoji: '🔥',
      color: const Color(0xFFFF6B35),
      requiredCount: 20,
      type: AchievementType.totalCompleted,
    ),
    Achievement(
      id: 'centurion',
      title: 'Centurião',
      description: 'Complete 100 tarefas',
      emoji: '🏆',
      color: const Color(0xFFFFD700),
      requiredCount: 100,
      type: AchievementType.totalCompleted,
    ),
    Achievement(
      id: 'streak_3',
      title: 'Em Sequência',
      description: 'Complete tarefas diárias por 3 dias seguidos',
      emoji: '📅',
      color: const Color(0xFF9B5DE5),
      requiredCount: 3,
      type: AchievementType.streak,
    ),
    Achievement(
      id: 'streak_7',
      title: 'Uma Semana',
      description: '7 dias seguidos completando tarefas diárias',
      emoji: '🗓️',
      color: const Color(0xFF9B5DE5),
      requiredCount: 7,
      type: AchievementType.streak,
    ),
    Achievement(
      id: 'streak_30',
      title: 'Mês Perfeito',
      description: '30 dias de sequência!',
      emoji: '💎',
      color: const Color(0xFF00B4D8),
      requiredCount: 30,
      type: AchievementType.streak,
    ),
    Achievement(
      id: 'daily_hero',
      title: 'Herói Diário',
      description: 'Complete todas as tarefas diárias num dia',
      emoji: '🌟',
      color: const Color(0xFFFF6B9D),
      requiredCount: 1,
      type: AchievementType.dailyCompleted,
    ),
    Achievement(
      id: 'planner',
      title: 'Planejador',
      description: 'Crie 10 tarefas',
      emoji: '📝',
      color: const Color(0xFF52B788),
      requiredCount: 10,
      type: AchievementType.totalCreated,
    ),
    Achievement(
      id: 'organizer',
      title: 'Organizador',
      description: 'Crie 50 tarefas',
      emoji: '🗂️',
      color: const Color(0xFF52B788),
      requiredCount: 50,
      type: AchievementType.totalCreated,
    ),
    Achievement(
      id: 'cat_friend',
      title: 'Amigo do Whiskers',
      description: 'Crie uma tarefa com categoria "Pets"',
      emoji: '🐱',
      color: const Color(0xFFFF8C42),
      requiredCount: 1,
      type: AchievementType.totalCreated,
    ),
    Achievement(
      id: 'shaker',
      title: 'Abanador',
      description: 'Use o shake 5 vezes',
      emoji: '📳',
      color: const Color(0xFFFF9F1C),
      requiredCount: 5,
      type: AchievementType.shakeUsed,
    ),
  ];

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _achievements = List.from(_catalogo);

    final rows = await _dao.listarTodos();
    final Map<String, Map<String, dynamic>> rowsById = {
      for (final r in rows) r[Achievement.CAMPO_ID] as String: r,
    };

    for (final a in _achievements) {
      final row = rowsById[a.id];
      if (row != null) {
        a.applyFromMap(row);
      }
    }

    final novos = _achievements
        .where((a) => !rowsById.containsKey(a.id))
        .toList();
    if (novos.isNotEmpty) {
      await _dao.salvarTodos(novos);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> registrarEvento(AchievementType tipo, int novoValor) async {
    bool houveMudanca = false;

    for (final a in _achievements) {
      if (a.type != tipo) continue;
      if (a.isUnlocked) continue;

      final progresso = novoValor.clamp(0, a.requiredCount);
      final desbloqueou = progresso >= a.requiredCount;

      if (progresso != a.currentProgress || desbloqueou) {
        a.currentProgress = progresso;
        if (desbloqueou) {
          a.isUnlocked  = true;
          a.unlockedAt  = DateTime.now();
        }

        await _dao.atualizarProgresso(
          a.id,
          progresso,
          desbloquear: desbloqueou,
          unlockedAt: a.unlockedAt,
        );

        houveMudanca = true;
      }
    }

    if (houveMudanca) notifyListeners();
  }

  Future<void> onTarefaConcluida(int totalConcluidas) =>
      registrarEvento(AchievementType.totalCompleted, totalConcluidas);

  Future<void> onTarefaCriada(int totalCriadas) =>
      registrarEvento(AchievementType.totalCreated, totalCriadas);

  Future<void> onStreakAtualizado(int diasSeguidos) =>
      registrarEvento(AchievementType.streak, diasSeguidos);

  Future<void> onDiariasConcluidas(int vezesCompletouTodas) =>
      registrarEvento(AchievementType.dailyCompleted, vezesCompletouTodas);

  Future<void> onShakeUsado(int totalShakes) =>
      registrarEvento(AchievementType.shakeUsed, totalShakes);

  bool isUnlocked(String id) =>
      _achievements.any((a) => a.id == id && a.isUnlocked);
}