import 'package:material_ui/material_ui.dart';
import '../models/project_models.dart';
import '../models/theme_preferences.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    this.showProjectBadge = false,
    this.isDragging = false,
  });

  final TaskItem task;
  final VoidCallback onTap;
  final bool showProjectBadge;
  final bool isDragging;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final prefs = state.themePrefs;
    final display = prefs.cardDisplay;
    final pad = prefs.density.cardPadding;

    final project = state.projectById(task.projectId);
    final isDone = state.isTaskDone(task);
    final overdue = task.isOverdue(isDone);
    final blocked = task.blockedByTaskId != null;

    final metadataChips = <Widget>[];

    if (display.showPriority) {
      metadataChips.add(PriorityBadge(priority: task.priority));
    }

    if (display.showDueDate && task.dueDate != null) {
      final dueColor = overdue
          ? const Color(0xFFD65D62)
          : task.isDueToday()
              ? const Color(0xFFD99B38)
              : c.textSecondary;
      metadataChips.add(
        _MetaChip(
          icon: Icons.calendar_today_outlined,
          label: formatShortDate(task.dueDate!),
          color: dueColor,
          highlighted: overdue || task.isDueToday(),
        ),
      );
    }

    if (display.showSubtaskProgress && task.hasSubtasks) {
      metadataChips.add(
        _MetaChip(
          icon: Icons.checklist_rounded,
          label: '${task.completedSubtasks}/${task.subtasks.length}',
          color: task.completedSubtasks == task.subtasks.length
              ? c.accentBright
              : c.textSecondary,
        ),
      );
    }

    if (display.showEffort && task.effortHours != null) {
      final hrs = task.effortHours!;
      final formatted =
          hrs == hrs.roundToDouble() ? '${hrs.toInt()}h' : '${hrs}h';
      metadataChips.add(
        _MetaChip(
          icon: Icons.schedule_rounded,
          label: formatted,
          color: c.textSecondary,
        ),
      );
    }

    if (display.showAssignee && task.assignee.isNotEmpty) {
      metadataChips.add(
        _MetaChip(
          icon: Icons.person_outline_rounded,
          label: task.assignee,
          color: c.textSecondary,
        ),
      );
    }

    if (blocked) {
      metadataChips.add(
        const _MetaChip(
          icon: Icons.link_off_rounded,
          label: 'Blocked',
          color: Color(0xFFD65D62),
          highlighted: true,
        ),
      );
    }

    return Material(
      color: isDragging ? c.surfaceElevated : c.surface,
      borderRadius: BorderRadius.circular(14),
      elevation: isDragging ? 8 : 0,
      shadowColor: Colors.black54,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDragging ? c.accentBright : c.border,
              width: isDragging ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showProjectBadge && project != null) ...[
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: project.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        project.name,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: c.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => state.toggleTaskCompletion(task.id),
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1, right: 10),
                      child: Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 19,
                        color: isDone ? c.accentBright : c.textMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                            color: isDone ? c.textMuted : c.textPrimary,
                            height: 1.35,
                          ),
                    ),
                  ),
                ],
              ),
              if (display.showTags && task.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: task.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceElevated,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 11,
                          color: c.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              if (metadataChips.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: metadataChips,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: highlighted
          ? const EdgeInsets.symmetric(horizontal: 7, vertical: 3)
          : EdgeInsets.zero,
      decoration: highlighted
          ? BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(6),
            )
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: color,
              fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
