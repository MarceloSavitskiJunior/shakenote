import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../theme/app_theme.dart';

class AddTodoSheet extends StatefulWidget {
  final Todo? todo;
  final Function(Todo) onSave;

  const AddTodoSheet({super.key, this.todo, required this.onSave});

  @override
  State<AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<AddTodoSheet> {
  late TextEditingController _title;
  late TextEditingController _desc;
  TodoPriority _priority = TodoPriority.medium;
  String? _category;
  bool _isDaily = false;

  final List<String> _categories = [
    'Trabalho', 'Pessoal', 'Saúde', 'Compras',
    'Estudo', 'Pets', 'Casa', 'Finanças',
  ];

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.todo?.title ?? '');
    _desc = TextEditingController(text: widget.todo?.description ?? '');
    _priority = widget.todo?.priority ?? TodoPriority.medium;
    _category = widget.todo?.category;
    _isDaily = widget.todo?.isDaily ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Color _pColor(TodoPriority p) {
    switch (p) {
      case TodoPriority.high: return AppTheme.priorityHigh;
      case TodoPriority.medium: return AppTheme.priorityMedium;
      case TodoPriority.low: return AppTheme.priorityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.todo != null;

    return Container(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Row(children: [
              Text(
                isEdit ? 'Editar tarefa' : 'Nova tarefa',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              const Text('🐱', style: TextStyle(fontSize: 22)),
            ]),
            const SizedBox(height: 20),

            // Title
            TextField(
              controller: _title,
              autofocus: !isEdit,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'O que precisa ser feito?',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: 12),

            // Description
            TextField(
              controller: _desc,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Descrição (opcional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 20),

            // Daily toggle
            GestureDetector(
              onTap: () => setState(() => _isDaily = !_isDaily),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _isDaily
                      ? AppTheme.catPurple.withValues(alpha: 0.12)
                      : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isDaily
                        ? AppTheme.catPurple.withValues(alpha: 0.5)
                        : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                    width: _isDaily ? 1.5 : 1,
                  ),
                ),
                child: Row(children: [
                  Icon(
                    Icons.loop_rounded,
                    color: _isDaily
                        ? AppTheme.catPurple
                        : (isDark ? Colors.white38 : Colors.black38),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tarefa diária',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _isDaily
                                ? AppTheme.catPurple
                                : (isDark ? Colors.white : const Color(0xFF1A1A2E)),
                          ),
                        ),
                        Text(
                          'Reseta automaticamente todo dia',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white38 : Colors.black38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Toggle switch visual
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 44,
                    height: 24,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: _isDaily
                          ? AppTheme.catPurple
                          : (isDark
                          ? Colors.white12
                          : Colors.black.withValues(alpha: 0.1)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      alignment: _isDaily
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        width: 20, height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 20),

            // Priority label
            _sectionLabel('Prioridade', isDark),
            const SizedBox(height: 10),
            // Priority legend inline
            Row(children: [
              _legendDot(AppTheme.priorityHigh, 'Alta'),
              const SizedBox(width: 14),
              _legendDot(AppTheme.priorityMedium, 'Média'),
              const SizedBox(width: 14),
              _legendDot(AppTheme.priorityLow, 'Baixa'),
            ]),
            const SizedBox(height: 10),
            Row(
              children: TodoPriority.values.map((p) {
                final labels = ['Baixa', 'Média', 'Alta'];
                final icons = [
                  Icons.arrow_downward_rounded,
                  Icons.remove_rounded,
                  Icons.arrow_upward_rounded,
                ];
                final sel = _priority == p;
                final c = _pColor(p);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _priority = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: EdgeInsets.only(right: p != TodoPriority.high ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: sel
                            ? c.withValues(alpha: 0.14)
                            : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel
                              ? c
                              : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                          width: sel ? 1.5 : 1,
                        ),
                      ),
                      child: Column(children: [
                        Icon(icons[p.index], color: c, size: 18),
                        const SizedBox(height: 4),
                        Text(
                          labels[p.index],
                          style: TextStyle(
                            color: sel ? c : (isDark ? Colors.white54 : Colors.black45),
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                          ),
                        ),
                      ]),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Category
            _sectionLabel('Categoria', isDark),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _categories.map((cat) {
                final sel = _category == cat;
                return GestureDetector(
                  onTap: () => setState(() => _category = sel ? null : cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppTheme.catOrange.withValues(alpha: 0.14)
                          : (isDark ? AppTheme.darkCard : AppTheme.lightCard),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sel
                            ? AppTheme.catOrange
                            : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                        width: sel ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        fontSize: 13,
                        color: sel
                            ? AppTheme.catOrange
                            : (isDark ? Colors.white60 : Colors.black54),
                        fontWeight: sel ? FontWeight.w700 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_title.text.trim().isEmpty) return;
                  widget.onSave(Todo(
                    id: widget.todo?.id,
                    title: _title.text.trim(),
                    description: _desc.text.trim().isEmpty
                        ? null
                        : _desc.text.trim(),
                    priority: _priority,
                    category: _category,
                    isCompleted: widget.todo?.isCompleted ?? false,
                    isDaily: _isDaily,
                    createdAt: widget.todo?.createdAt,
                    completedAt: widget.todo?.completedAt,
                  ));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.catOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  isEdit ? 'Salvar alterações' : 'Adicionar tarefa 🐾',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 16),
                ),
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
      fontWeight: FontWeight.w600,
      fontSize: 13,
      color: isDark ? Colors.white70 : Colors.black54,
    ),
  );

  Widget _legendDot(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8, height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: TextStyle(
          fontSize: 11, color: color, fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}