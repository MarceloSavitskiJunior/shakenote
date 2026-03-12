import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'cat_mascot.dart';

class ProgressHeader extends StatelessWidget {
  final int completed;
  final int total;
  final double progress;
  final int dailyTotal;
  final int dailyDone;

  const ProgressHeader({
    super.key,
    required this.completed,
    required this.total,
    required this.progress,
    required this.dailyTotal,
    required this.dailyDone,
  });

  String get _motivationalText {
    if (total == 0) return 'Nenhuma tarefa ainda! 😴';
    if (progress == 0) return 'Vamos começar! Você consegue! 💪';
    if (progress < 0.3) return 'Bom começo! Continue assim! 🐾';
    if (progress < 0.6) return 'Quase na metade! Ótimo ritmo! 🔥';
    if (progress < 1.0) return 'Quase lá! Whiskers está orgulhoso! 😻';
    return 'Perfeito! Todas concluídas! 🎉';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allDone = progress == 1.0 && total > 0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.catOrange.withValues(alpha: isDark ? 0.14 : 0.09),
            AppTheme.catPurple.withValues(alpha: isDark ? 0.09 : 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.catOrange.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$completed de $total tarefas',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _motivationalText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 10),
                // Main progress bar
                Stack(children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    widthFactor: progress,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.catOrange, AppTheme.catPink],
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ]),
                // Daily task mini-indicator
                if (dailyTotal > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('🔄 ', style: TextStyle(fontSize: 11)),
                      Text(
                        'Diárias: $dailyDone/$dailyTotal hoje',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 14),
          CatMascot(
            size: 68,
            isAnimated: allDone,
            color: allDone ? AppTheme.catPink : AppTheme.catOrange,
          ),
        ],
      ),
    );
  }
}