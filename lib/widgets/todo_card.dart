import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../theme/app_theme.dart';

class TodoCard extends StatefulWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const TodoCard({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    required this.onTap,
  });

  @override
  State<TodoCard> createState() => _TodoCardState();
}

class _TodoCardState extends State<TodoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        duration: const Duration(milliseconds: 120), vsync: this);
    _scale = Tween<double>(begin: 1.0, end: 0.97)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color _priorityColor(TodoPriority p) {
    switch (p) {
      case TodoPriority.high: return AppTheme.priorityHigh;
      case TodoPriority.medium: return AppTheme.priorityMedium;
      case TodoPriority.low: return AppTheme.priorityLow;
    }
  }

  String _priorityLabel(TodoPriority p) {
    switch (p) {
      case TodoPriority.high: return 'Alta';
      case TodoPriority.medium: return 'Média';
      case TodoPriority.low: return 'Baixa';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pColor = _priorityColor(widget.todo.priority);

    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Dismissible(
          key: Key(widget.todo.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.delete_outline_rounded, color: Colors.white),
                SizedBox(height: 2),
                Text('Deletar', style: TextStyle(color: Colors.white, fontSize: 11)),
              ],
            ),
          ),
          onDismissed: (_) => widget.onDelete(),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
              ),
              boxShadow: [
                BoxShadow(
                  color: pColor.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // Priority bar
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: pColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      child: Row(
                        children: [
                          // Checkbox
                          GestureDetector(
                            onTap: widget.onToggle,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: widget.todo.isCompleted
                                    ? AppTheme.catOrange
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: widget.todo.isCompleted
                                      ? AppTheme.catOrange
                                      : isDark
                                      ? const Color(0xFF555570)
                                      : Colors.black26,
                                  width: 1.5,
                                ),
                              ),
                              child: widget.todo.isCompleted
                                  ? const Icon(Icons.check_rounded,
                                  size: 15, color: Colors.white)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        widget.todo.title,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          decoration: widget.todo.isCompleted
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: widget.todo.isCompleted
                                              ? (isDark
                                              ? Colors.white30
                                              : Colors.black38)
                                              : (isDark
                                              ? Colors.white
                                              : const Color(0xFF1A1A2E)),
                                        ),
                                      ),
                                    ),
                                    // Daily badge
                                    if (widget.todo.isDaily) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.catPurple
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                          BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppTheme.catPurple
                                                .withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.loop_rounded,
                                              size: 10,
                                              color: AppTheme.catPurple,
                                            ),
                                            SizedBox(width: 3),
                                            Text(
                                              'Diária',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: AppTheme.catPurple,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (widget.todo.description != null &&
                                    widget.todo.description!.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    widget.todo.description!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? Colors.white38
                                          : Colors.black38,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 5),
                                Row(children: [
                                  if (widget.todo.category != null)
                                    _tag(
                                      widget.todo.category!,
                                      isDark
                                          ? Colors.white.withValues(alpha: 0.06)
                                          : Colors.black.withValues(alpha: 0.05),
                                      isDark ? Colors.white54 : Colors.black45,
                                    ),
                                  if (widget.todo.category != null)
                                    const SizedBox(width: 6),
                                  _tag(
                                    _priorityLabel(widget.todo.priority),
                                    pColor.withValues(alpha: 0.12),
                                    pColor,
                                  ),
                                ]),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: isDark ? Colors.white24 : Colors.black26,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style:
          TextStyle(fontSize: 10, color: fg, fontWeight: FontWeight.w600)),
    );
  }
}