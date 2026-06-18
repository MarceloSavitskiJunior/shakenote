import 'package:flutter/material.dart';
import '../models/achievements.dart';
import '../providers/achievements_provider.dart';
import '../theme/app_theme.dart';

class AchievementsScreen extends StatelessWidget {
  final AchievementsProvider provider;

  const AchievementsScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final achievements = provider.achievements;
    final unlocked = achievements.where((a) => a.isUnlocked).toList();
    final locked = achievements.where((a) => !a.isUnlocked).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conquistas',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1A1A2E),
                        ),
                      ),
                      Text(
                        '${provider.unlockedCount} de ${provider.totalCount} desbloqueadas',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          primary.withValues(alpha: 0.2),
                          primary.withValues(alpha: 0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: primary.withValues(alpha: 0.3)),
                    ),
                    child: Row(children: [
                      Text('🏆',
                          style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 6),
                      Text(
                        '${provider.unlockedCount}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Progresso geral',
                          style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.white54
                                  : Colors.black45)),
                      Text(
                        '${(provider.unlockedCount / provider.totalCount * 100).round()}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Stack(children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white12
                            : Colors.black.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor:
                      provider.unlockedCount / provider.totalCount,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primary, primary.withValues(alpha: 0.6)],
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ]),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding:
                const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  if (unlocked.isNotEmpty) ...[
                    _sectionLabel('✅ Desbloqueadas (${unlocked.length})',
                        isDark),
                    const SizedBox(height: 8),
                    ...unlocked.map((a) => _achievementCard(
                        context, a, isDark, primary, true)),
                    const SizedBox(height: 20),
                  ],

                  if (locked.isNotEmpty) ...[
                    _sectionLabel('🔒 Em progresso (${locked.length})',
                        isDark),
                    const SizedBox(height: 8),
                    ...locked.map((a) => _achievementCard(
                        context, a, isDark, primary, false)),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, bool isDark) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: isDark ? Colors.white54 : Colors.black45,
      letterSpacing: 0.4,
    ),
  );

  Widget _achievementCard(BuildContext context, Achievement a, bool isDark,
      Color primary, bool isUnlocked) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? a.color.withValues(alpha: 0.35)
              : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          width: isUnlocked ? 1.5 : 1,
        ),
        boxShadow: isUnlocked
            ? [
          BoxShadow(
            color: a.color.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 3),
          )
        ]
            : [],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: isUnlocked
                  ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  a.color.withValues(alpha: 0.25),
                  a.color.withValues(alpha: 0.1),
                ],
              )
                  : null,
              color: isUnlocked
                  ? null
                  : (isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.04)),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isUnlocked
                    ? a.color.withValues(alpha: 0.4)
                    : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              ),
            ),
            child: Center(
              child: Text(
                isUnlocked ? a.emoji : '🔒',
                style: TextStyle(
                    fontSize: 24,
                    color: isUnlocked ? null : Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        a.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? (isDark
                              ? Colors.white
                              : const Color(0xFF1A1A2E))
                              : (isDark
                              ? Colors.white38
                              : Colors.black38),
                        ),
                      ),
                    ),
                    if (isUnlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: a.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '✓ Obtida',
                          style: TextStyle(
                            fontSize: 10,
                            color: a.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  a.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
                if (!isUnlocked && a.requiredCount > 1) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Stack(children: [
                          Container(
                            height: 5,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white12
                                  : Colors.black.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: a.progress,
                            child: Container(
                              height: 5,
                              decoration: BoxDecoration(
                                color: a.color.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${a.currentProgress}/${a.requiredCount}',
                        style: TextStyle(
                          fontSize: 11,
                          color: a.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}