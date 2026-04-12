import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/cat_mascot.dart';

class SettingsScreen extends StatefulWidget {
  final AppSettings settings;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _s;

  @override
  void initState() {
    super.initState();
    _s = widget.settings;
    _s.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _s.removeListener(() => setState(() {}));
    super.dispose();
  }

  bool get isDark => Theme.of(context).brightness == Brightness.dark;
  Color get primary => Theme.of(context).colorScheme.primary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  _section('🎨 Aparência', [
                    _paletteSection(),
                    const SizedBox(height: 14),
                    _themeToggleRow(),
                  ]),
                  const SizedBox(height: 20),

                  _section('🔔 Notificações', [
                    _switchRow(
                      icon: Icons.notifications_outlined,
                      label: 'Notificações',
                      subtitle: 'Ativar lembretes e alertas',
                      value: _s.notificationsEnabled,
                      onChanged: _s.setNotificationsEnabled,
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 250),
                      crossFadeState: _s.notificationsEnabled
                          ? CrossFadeState.showFirst
                          : CrossFadeState.showSecond,
                      firstChild: Column(children: [
                        const SizedBox(height: 10),
                        _switchRow(
                          icon: Icons.alarm_outlined,
                          label: 'Lembrete diário',
                          subtitle: 'Notificação para tarefas diárias',
                          value: _s.dailyReminder,
                          onChanged: _s.setDailyReminder,
                          indent: true,
                        ),
                        if (_s.dailyReminder) ...[
                          const SizedBox(height: 10),
                          _timePickerRow(),
                        ],
                      ]),
                      secondChild: const SizedBox.shrink(),
                    ),
                  ]),
                  const SizedBox(height: 20),

                  _section('📳 Controles', [
                    _shakeSensitivityRow(),
                    const SizedBox(height: 10),
                    _switchRow(
                      icon: Icons.vibration_rounded,
                      label: 'Feedback tátil',
                      subtitle: 'Vibração ao interagir',
                      value: _s.hapticFeedback,
                      onChanged: _s.setHapticFeedback,
                    ),
                    const SizedBox(height: 10),
                    _switchRow(
                      icon: Icons.volume_up_outlined,
                      label: 'Feedback sonoro',
                      subtitle: 'Sons ao completar tarefas',
                      value: _s.soundFeedback,
                      onChanged: _s.setSoundFeedback,
                    ),
                  ]),
                  const SizedBox(height: 20),

                  _section('📋 Tarefas', [
                    _switchRow(
                      icon: Icons.check_circle_outline_rounded,
                      label: 'Mostrar tarefas concluídas',
                      subtitle: 'Exibir tarefas já finalizadas na lista',
                      value: _s.showCompletedTasks,
                      onChanged: _s.setShowCompletedTasks,
                    ),
                  ]),
                  const SizedBox(height: 20),

                  _section('🌐 Idioma', [
                    _languageRow(),
                  ]),
                  const SizedBox(height: 20),

                  _section('ℹ️ Sobre', [
                    _infoRow(Icons.pets_rounded, 'ShakeNote', 'Versão 1.0.0'),
                    const SizedBox(height: 10),
                    _infoRow(Icons.favorite_outline_rounded, 'Feito com Flutter', 'e muito carinho 🐱'),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configurações',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                ),
              ),
              Text(
                'Personalize o ShakeNote',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
              ),
            ],
          ),
          const Spacer(),
          CatMascot(size: 52, color: primary),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white54 : Colors.black45,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _paletteSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.palette_outlined,
              size: 18, color: isDark ? Colors.white60 : Colors.black54),
          const SizedBox(width: 10),
          Text(
            'Paleta de cores',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1A1A2E),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          children: AppPalettes.all.map((p) => _paletteCard(p)).toList(),
        ),
      ],
    );
  }

  Widget _paletteCard(AppPalette p) {
    final selected = _s.paletteId == p.id;
    return GestureDetector(
      onTap: () => _s.setPalette(p.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected
              ? p.primary.withValues(alpha: 0.15)
              : (isDark
              ? AppTheme.darkBg
              : AppTheme.lightCard),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? p.primary : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
            width: selected ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Row(children: [
              _swatch(p.primary),
              const SizedBox(width: 3),
              _swatch(p.secondary),
              const SizedBox(width: 3),
              _swatch(p.accent),
            ]),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(p.emoji, style: const TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    Text(
                      p.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? p.primary
                            : (isDark ? Colors.white : const Color(0xFF1A1A2E)),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: p.primary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _swatch(Color c) => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );

  Widget _themeToggleRow() {
    final isDarkMode = widget.themeMode == ThemeMode.dark;
    return Row(children: [
      Icon(
        isDarkMode ? Icons.nightlight_round : Icons.wb_sunny_rounded,
        size: 18,
        color: isDark ? Colors.white60 : Colors.black54,
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isDarkMode ? 'Modo escuro' : 'Modo claro',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            Text(
              'Toque para alternar',
              style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white38 : Colors.black38),
            ),
          ],
        ),
      ),
      GestureDetector(
        onTap: widget.onToggleTheme,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 52,
          height: 28,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isDarkMode
                ? primary
                : Colors.black.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            alignment:
            isDarkMode ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: Icon(
                isDarkMode
                    ? Icons.nightlight_rounded
                    : Icons.wb_sunny_rounded,
                size: 13,
                color: Colors.black54,
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _switchRow({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool indent = false,
  }) {
    return Row(children: [
      if (indent) const SizedBox(width: 28),
      Icon(icon, size: 18, color: isDark ? Colors.white60 : Colors.black54),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                )),
            Text(subtitle,
                style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white38 : Colors.black38)),
          ],
        ),
      ),
      GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 52,
          height: 28,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value
                ? primary
                : (isDark
                ? Colors.white12
                : Colors.black.withValues(alpha: 0.12)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            alignment:
            value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _shakeSensitivityRow() {
    final labels = ['Fraco', 'Médio', 'Forte'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.vibration_rounded,
              size: 18,
              color: isDark ? Colors.white60 : Colors.black54),
          const SizedBox(width: 10),
          Text(
            'Sensibilidade do shake',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1A1A2E),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Row(
          children: ShakeSensitivity.values.map((s) {
            final sel = _s.shakeSensitivity == s;
            return Expanded(
              child: GestureDetector(
                onTap: () => _s.setShakeSensitivity(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: EdgeInsets.only(
                      right: s != ShakeSensitivity.high ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: sel
                        ? primary.withValues(alpha: 0.14)
                        : (isDark ? AppTheme.darkBg : AppTheme.lightCard),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: sel
                          ? primary
                          : (isDark
                          ? AppTheme.darkBorder
                          : AppTheme.lightBorder),
                      width: sel ? 1.5 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      labels[s.index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                        sel ? FontWeight.w700 : FontWeight.normal,
                        color: sel
                            ? primary
                            : (isDark ? Colors.white54 : Colors.black45),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _timePickerRow() {
    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: _s.reminderTime,
          builder: (ctx, child) => Theme(
            data: Theme.of(ctx),
            child: child!,
          ),
        );
        if (picked != null) _s.setReminderTime(picked);
      },
      child: Container(
        margin: const EdgeInsets.only(left: 28),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: primary.withValues(alpha: 0.3)),
        ),
        child: Row(children: [
          Icon(Icons.access_time_rounded, size: 16, color: primary),
          const SizedBox(width: 8),
          Text(
            'Horário: ${_s.reminderTime.hour.toString().padLeft(2, '0')}:${_s.reminderTime.minute.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 13,
              color: primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Icon(Icons.chevron_right_rounded, size: 16, color: primary),
        ]),
      ),
    );
  }

  Widget _languageRow() {
    final langs = [('pt', '🇧🇷', 'Português'), ('en', '🇺🇸', 'English')];
    return Column(
      children: langs.map((l) {
        final sel = _s.language == l.$1;
        return GestureDetector(
          onTap: () => _s.setLanguage(l.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: sel
                  ? primary.withValues(alpha: 0.1)
                  : (isDark ? AppTheme.darkBg : AppTheme.lightCard),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: sel
                    ? primary
                    : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                width: sel ? 1.5 : 1,
              ),
            ),
            child: Row(children: [
              Text(l.$2, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              Text(
                l.$3,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                  color: sel
                      ? primary
                      : (isDark ? Colors.white : const Color(0xFF1A1A2E)),
                ),
              ),
              const Spacer(),
              if (sel)
                Icon(Icons.check_rounded, color: primary, size: 18),
            ]),
          ),
        );
      }).toList(),
    );
  }

  Widget _infoRow(IconData icon, String title, String subtitle) {
    return Row(children: [
      Icon(icon, size: 18, color: isDark ? Colors.white60 : Colors.black54),
      const SizedBox(width: 10),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              )),
          Text(subtitle,
              style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white38 : Colors.black38)),
        ],
      ),
    ]);
  }
}