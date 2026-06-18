import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/todo_card.dart';
import '../widgets/add_todo_sheet.dart';
import '../widgets/shake_overlay.dart';
import '../widgets/progress_header.dart';
import '../widgets/priority_legend.dart';

class HomeScreen extends StatefulWidget {
  final TodoProvider provider;
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;

  const HomeScreen({
    super.key,
    required this.provider,
    required this.onToggleTheme,
    required this.themeMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TodoProvider _provider;
  final TextEditingController _search = TextEditingController();
  StreamSubscription? _shakeSub;
  bool _showShakeOverlay = false;

  static const double _shakeThreshold = 25.0;
  static const int _shakeCooldownMs = 2000;
  DateTime _lastShake = DateTime(2000);

  @override
  void initState() {
    super.initState();
    _provider = widget.provider;
    _provider.addListener(() => setState(() {}));
    _search.addListener(() => _provider.setSearchQuery(_search.text));
    _initShakeDetector();
    _provider.init();
  }

  void _initShakeDetector() {
    _shakeSub = accelerometerEventStream().listen((event) {
      final magnitude =
          (event.x.abs() + event.y.abs() + event.z.abs()) - 9.8;
      if (magnitude > _shakeThreshold) {
        final now = DateTime.now();
        if (now.difference(_lastShake).inMilliseconds > _shakeCooldownMs) {
          _lastShake = now;
          _triggerShake();
        }
      }
    });
  }

  void _triggerShake() {
    if (_showShakeOverlay) return;
    HapticFeedback.heavyImpact();
    setState(() => _showShakeOverlay = true);
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _showAddSheet({Todo? todo}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTodoSheet(
        todo: todo,
        onSave: (t) async {
          if (todo != null) {
            await _provider.updateTodo(t);
          } else {
            await _provider.addTodo(t);
            HapticFeedback.lightImpact();
          }
        },
      ),
    );
  }

  Future<void> _confirmClear() async {
    await _provider.shakeClear();
    setState(() => _showShakeOverlay = false);
    HapticFeedback.mediumImpact();
    _showSnack('🐾 Whiskers limpou tudo!', AppTheme.catOrange);
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }

  Widget _filterChip(String label, String value) {
    final sel = _provider.filter == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => _provider.setFilter(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: sel
              ? AppTheme.catOrange
              : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: sel
                ? AppTheme.catOrange
                : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
            color: sel
                ? Colors.white
                : (isDark ? Colors.white60 : Colors.black54),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final todos = _provider.todos;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text('Shake',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1A1A2E),
                                )),
                            Text('Note',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.catOrange,
                                )),
                            const Text(' 🐱',
                                style: TextStyle(fontSize: 20)),
                          ]),
                          Text(
                            'Agite para limpar tudo!',
                            style: TextStyle(
                              fontSize: 11,
                              color:
                              isDark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: widget.onToggleTheme,
                        icon: Icon(
                          widget.themeMode == ThemeMode.dark
                              ? Icons.wb_sunny_rounded
                              : Icons.nightlight_round,
                          color: AppTheme.catOrange,
                        ),
                      ),
                      IconButton(
                        onPressed: _triggerShake,
                        icon: Icon(Icons.vibration_rounded,
                            color: isDark
                                ? Colors.white38
                                : Colors.black38),
                        tooltip: 'Simular shake',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    children: [
                      ProgressHeader(
                        completed: _provider.completedCount,
                        total: _provider.totalCount,
                        progress: _provider.progress,
                        dailyTotal: _provider.dailyCount,
                        dailyDone: _provider.dailyDoneCount,
                      ),
                      const SizedBox(height: 12),

                      const PriorityLegend(),
                      const SizedBox(height: 12),

                      TextField(
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: 'Pesquisar tarefas...',
                          prefixIcon:
                          const Icon(Icons.search_rounded, size: 20),
                          suffixIcon: _search.text.isNotEmpty
                              ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                size: 18),
                            onPressed: () {
                              _search.clear();
                              _provider.setSearchQuery('');
                            },
                          )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          _filterChip('Todas', 'all'),
                          const SizedBox(width: 8),
                          _filterChip(
                              'Ativas (${_provider.activeCount})', 'active'),
                          const SizedBox(width: 8),
                          _filterChip(
                              'Feitas (${_provider.completedCount})',
                              'completed'),
                          const SizedBox(width: 8),
                          _filterChip(
                              '🔄 Diárias (${_provider.dailyCount})',
                              'daily'),
                          if (_provider.completedCount > 0) ...[
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () async {
                                await _provider.clearCompleted();
                                HapticFeedback.lightImpact();
                              },
                              child: Text(
                                'Limpar feitas',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.catPink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ]),
                      ),
                      const SizedBox(height: 10),

                      if (_provider.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (todos.isEmpty)
                        _emptyState()
                      else
                        ...todos.map((todo) => TodoCard(
                          key: Key(todo.id),
                          todo: todo,
                          onToggle: () async {
                            await _provider.toggleTodo(todo.id);
                            HapticFeedback.selectionClick();
                          },
                          onDelete: () async =>
                              _provider.deleteTodo(todo.id),
                          onTap: () => _showAddSheet(todo: todo),
                        )),
                    ],
                  ),
                ),
              ],
            ),
          ),

          if (_showShakeOverlay)
            ShakeOverlay(
              onConfirm: _confirmClear,
              onCancel: () =>
                  setState(() => _showShakeOverlay = false),
            ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nova tarefa',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppTheme.catOrange,
        foregroundColor: Colors.white,
        elevation: 6,
      ),
    );
  }

  Widget _emptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Text('🐾', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 14),
          Text(
            _search.text.isNotEmpty
                ? 'Nenhuma tarefa encontrada'
                : _provider.filter == 'completed'
                ? 'Nenhuma tarefa concluída ainda'
                : _provider.filter == 'daily'
                ? 'Nenhuma tarefa diária cadastrada'
                : 'Tudo vazio!\nAdicione uma tarefa 🐱',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.white38 : Colors.black38,
              height: 1.5,
            ),
          ),
          if (_search.text.isEmpty && _provider.filter == 'all') ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _showAddSheet(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Criar primeira tarefa'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.catOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 22, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}