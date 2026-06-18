import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/app_settings.dart';
import 'theme/app_theme.dart';
import 'providers/achievements_provider.dart';
import 'providers/todo_provider.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/achievements_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ShakeNoteApp());
}

class ShakeNoteApp extends StatefulWidget {
  const ShakeNoteApp({super.key});

  @override
  State<ShakeNoteApp> createState() => _ShakeNoteAppState();
}

class _ShakeNoteAppState extends State<ShakeNoteApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  final AppSettings _settings = AppSettings();
  final AchievementsProvider _achievements = AchievementsProvider();

  void _toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  void initState() {
    super.initState();
    _settings.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final palette = _settings.palette;
    return MaterialApp(
      title: 'ShakeNote',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.buildTheme(Brightness.light, palette),
      darkTheme: AppTheme.buildTheme(Brightness.dark, palette),
      home: AppShell(
        settings: _settings,
        achievements: _achievements,
        themeMode: _themeMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  final AppSettings settings;
  final AchievementsProvider achievements;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const AppShell({
    super.key,
    required this.settings,
    required this.achievements,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  final _todoProvider = TodoProvider();

  @override
  void initState() {
    super.initState();
    widget.achievements.init();
    _todoProvider.achievementsProvider = widget.achievements;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    final screens = [
      HomeScreen(
        provider: _todoProvider,
        onToggleTheme: widget.onToggleTheme,
        themeMode: widget.themeMode,
      ),
      AchievementsScreen(provider: widget.achievements),
      SettingsScreen(
        settings: widget.settings,
        themeMode: widget.themeMode,
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurface : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.check_circle_outline_rounded,
                    Icons.check_circle_rounded, 'Tarefas', primary, isDark),
                _navItem(1, Icons.emoji_events_outlined,
                    Icons.emoji_events_rounded, 'Conquistas', primary, isDark),
                _navItem(2, Icons.settings_outlined,
                    Icons.settings_rounded, 'Config.', primary, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon,
      String label, Color primary, bool isDark) {
    final isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _currentIndex = index);
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? primary.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isActive ? activeIcon : icon,
                key: ValueKey(isActive),
                color: isActive
                    ? primary
                    : (isDark ? Colors.white38 : Colors.black38),
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight:
                isActive ? FontWeight.w700 : FontWeight.normal,
                color: isActive
                    ? primary
                    : (isDark ? Colors.white38 : Colors.black38),
              ),
            ),
          ],
        ),
      ),
    );
  }
}