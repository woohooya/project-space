import 'package:material_ui/material_ui.dart';
import '../../models/project_models.dart';
import '../../models/theme_preferences.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/task_editor_sheet.dart';

class TaskListView extends StatelessWidget {
  const TaskListView({
    super.key,
    required this.project,
    required this.tasks,
  });

  final Project project;
  final List<TaskItem> tasks;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final gap = state.themePrefs.density.sectionGap;

    if (tasks.isEmpty) {
      return EmptyStateView(
        icon: Icons.format_list_bulleted_rounded,
        title: 'No matching tasks yet',
        subtitle:
            'Add a task to start organizing work across your custom stages.',
        actionLabel: 'Add First Task',
        onAction: () => showTaskEditorSheet(
          context,
          initialProjectId: project.id,
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1020),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 90),
          itemCount: project.stages.length,
          separatorBuilder: (_, _) => SizedBox(height: gap),
          itemBuilder: (context, index) {
            final stage = project.stages[index];
            final stageTasks =
                tasks.where((t) => t.stageId == stage.id).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: stage.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(stage.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(width: 8),
                    Text(
                      '${stageTasks.length}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => showTaskEditorSheet(
                        context,
                        initialProjectId: project.id,
                        initialStageId: stage.id,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (stageTasks.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: c.surfaceSubtle,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: c.border),
                    ),
                    child: Text(
                      'No tasks in ${stage.name}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: c.border),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: stageTasks.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, i) => _TaskListRow(
                        project: project,
                        task: stageTasks[i],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TaskListRow extends StatelessWidget {
  const _TaskListRow({
    required this.project,
    required this.task,
  });

  final Project project;
  final TaskItem task;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final isDone = state.isTaskDone(task);
    final overdue = task.isOverdue(isDone);
    final wide = MediaQuery.sizeOf(context).width >= 680;
    final padV = state.themePrefs.density.cardPadding - 4;

    return InkWell(
      onTap: () => showTaskEditorSheet(context, existingTask: task),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: padV),
        child: Row(
          children: [
            InkWell(
              onTap: () => state.toggleTaskCompletion(task.id),
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: isDone ? c.accentBright : c.textMuted,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          decoration:
                              isDone ? TextDecoration.lineThrough : null,
                          color: isDone ? c.textMuted : c.textPrimary,
                        ),
                  ),
                  if (!wide && (task.dueDate != null || task.hasSubtasks)) ...[
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 10,
                      children: [
                        if (task.dueDate != null)
                          Text(
                            formatShortDate(task.dueDate!),
                            style: TextStyle(
                              fontSize: 12,
                              color: overdue
                                  ? const Color(0xFFD65D62)
                                  : c.textMuted,
                            ),
                          ),
                        if (task.hasSubtasks)
                          Text(
                            '${task.completedSubtasks}/${task.subtasks.length} subtasks',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (wide) ...[
              if (task.hasSubtasks) ...[
                Icon(Icons.checklist_rounded, size: 15, color: c.textMuted),
                const SizedBox(width: 4),
                Text(
                  '${task.completedSubtasks}/${task.subtasks.length}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 16),
              ],
              if (task.dueDate != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: overdue
                        ? const Color(0xFFD65D62).withValues(alpha: 0.14)
                        : c.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    formatShortDate(task.dueDate!),
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          overdue ? const Color(0xFFD65D62) : c.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ],
            PriorityBadge(priority: task.priority),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              tooltip: 'Move to stage',
              icon: Icon(Icons.more_horiz_rounded,
                  size: 19, color: c.textMuted),
              color: c.surfaceElevated,
              onSelected: (stageId) => state.moveTaskToStage(task.id, stageId),
              itemBuilder: (context) => project.stages
                  .map(
                    (s) => PopupMenuItem<String>(
                      value: s.id,
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: s.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Move to ${s.name}'),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
