import 'package:flutter/material.dart';

class AppPalette {
  final String id;
  final String name;
  final String emoji;
  final Color primary;
  final Color secondary;
  final Color accent;

  const AppPalette({
    required this.id,
    required this.name,
    required this.emoji,
    required this.primary,
    required this.secondary,
    required this.accent,
  });
}

class AppPalettes {
  static const whisker = AppPalette(
    id: 'whisker',
    name: 'Whisker',
    emoji: '🐱',
    primary: Color(0xFFFF8C42),
    secondary: Color(0xFF9B5DE5),
    accent: Color(0xFFFF6B9D),
  );

  static const ocean = AppPalette(
    id: 'ocean',
    name: 'Ocean',
    emoji: '🌊',
    primary: Color(0xFF00B4D8),
    secondary: Color(0xFF0077B6),
    accent: Color(0xFF48CAE4),
  );

  static const forest = AppPalette(
    id: 'forest',
    name: 'Forest',
    emoji: '🌿',
    primary: Color(0xFF52B788),
    secondary: Color(0xFF2D6A4F),
    accent: Color(0xFF95D5B2),
  );

  static const candy = AppPalette(
    id: 'candy',
    name: 'Candy',
    emoji: '🍬',
    primary: Color(0xFFFF4D6D),
    secondary: Color(0xFFFF9F1C),
    accent: Color(0xFFFFBF69),
  );

  static const List<AppPalette> all = [whisker, ocean, forest, candy];

  static AppPalette byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => whisker);
}

enum ShakeSensitivity { low, medium, high }

class AppSettings extends ChangeNotifier {
  String _paletteId = 'whisker';
  bool _notificationsEnabled = true;
  bool _dailyReminder = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  ShakeSensitivity _shakeSensitivity = ShakeSensitivity.medium;
  String _language = 'pt';
  bool _soundFeedback = true;
  bool _hapticFeedback = true;
  bool _showCompletedTasks = true;

  AppPalette get palette => AppPalettes.byId(_paletteId);
  String get paletteId => _paletteId;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get dailyReminder => _dailyReminder;
  TimeOfDay get reminderTime => _reminderTime;
  ShakeSensitivity get shakeSensitivity => _shakeSensitivity;
  String get language => _language;
  bool get soundFeedback => _soundFeedback;
  bool get hapticFeedback => _hapticFeedback;
  bool get showCompletedTasks => _showCompletedTasks;

  double get shakeThreshold {
    switch (_shakeSensitivity) {
      case ShakeSensitivity.low:
        return 35.0;
      case ShakeSensitivity.medium:
        return 25.0;
      case ShakeSensitivity.high:
        return 15.0;
    }
  }

  void setPalette(String id) {
    _paletteId = id;
    notifyListeners();
  }

  void setNotificationsEnabled(bool v) {
    _notificationsEnabled = v;
    if (!v) _dailyReminder = false;
    notifyListeners();
  }

  void setDailyReminder(bool v) {
    _dailyReminder = v;
    notifyListeners();
  }

  void setReminderTime(TimeOfDay t) {
    _reminderTime = t;
    notifyListeners();
  }

  void setShakeSensitivity(ShakeSensitivity v) {
    _shakeSensitivity = v;
    notifyListeners();
  }

  void setLanguage(String v) {
    _language = v;
    notifyListeners();
  }

  void setSoundFeedback(bool v) {
    _soundFeedback = v;
    notifyListeners();
  }

  void setHapticFeedback(bool v) {
    _hapticFeedback = v;
    notifyListeners();
  }

  void setShowCompletedTasks(bool v) {
    _showCompletedTasks = v;
    notifyListeners();
  }
}