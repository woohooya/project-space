import 'package:material_ui/material_ui.dart';
import '../../models/project_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/task_editor_sheet.dart';

class TimelineView extends StatelessWidget {
  const TimelineView({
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
    final milestones = state.milestonesForProject(project.id);

    final scheduled = tasks
        .where((t) => t.startDate != null || t.dueDate != null)
        .toList()
      ..sort((a, b) {
        final aDate = a.startDate ?? a.dueDate!;
        final bDate = b.startDate ?? b.dueDate!;
        return aDate.compareTo(bDate);
      });
    final unscheduled =
        tasks.where((t) => t.startDate == null && t.dueDate == null).toList();

    if (scheduled.isEmpty && milestones.isEmpty) {
      return EmptyStateView(
        icon: Icons.view_timeline_outlined,
        title: 'No scheduled dates yet',
        subtitle:
            'Add start or due dates to tasks (or create milestones) to visualize your project timeline.',
        actionLabel: 'Add Scheduled Task',
        onAction: () =>
            showTaskEditorSheet(context, initialProjectId: project.id),
      );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var minDate = today.subtract(const Duration(days: 5));
    var maxDate = today.add(const Duration(days: 21));

    for (final t in scheduled) {
      final s = t.startDate ?? t.dueDate!;
      final e = t.dueDate ?? t.startDate!;
      if (s.isBefore(minDate)) minDate = s.subtract(const Duration(days: 2));
      if (e.isAfter(maxDate)) maxDate = e.add(const Duration(days: 4));
    }
    for (final m in milestones) {
      if (m.targetDate.isBefore(minDate)) {
        minDate = m.targetDate.subtract(const Duration(days: 2));
      }
      if (m.targetDate.isAfter(maxDate)) {
        maxDate = m.targetDate.add(const Duration(days: 4));
      }
    }

    final totalDays =
        (maxDate.difference(minDate).inDays + 1).clamp(14, 120);
    final todayOffset = today.difference(minDate).inDays.clamp(0, totalDays);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 90),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Schedule Overview',
                          style: Theme.of(context).textTheme.titleMedium),
                      const Spacer(),
                      Text(
                        '${formatShortDate(minDate)} — ${formatShortDate(maxDate)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (milestones.isNotEmpty) ...[
                    Text('MILESTONES',
                        style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: 10),
                    ...milestones.map((m) {
                      final dayPos = m.targetDate
                          .difference(minDate)
                          .inDays
                          .clamp(0, totalDays - 1);
                      final fraction = dayPos / totalDays;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _TimelineRow(
                          title: m.title,
                          subtitle: formatShortDate(m.targetDate),
                          isMilestone: true,
                          isDone: m.isCompleted,
                          barColor: c.accentBright,
                          startFraction: fraction,
                          widthFraction: 0.04,
                          todayFraction: todayOffset / totalDays,
                        ),
                      );
                    }),
                    const Divider(height: 28),
                  ],
                  Text('SCHEDULED TASKS',
                      style: Theme.of(context).textTheme.labelSmall),
                  const SizedBox(height: 12),
                  ...scheduled.map((task) {
                    final s = task.startDate ??
                        task.dueDate!.subtract(const Duration(days: 2));
                    final e = task.dueDate ??
                        task.startDate!.add(const Duration(days: 2));
                    final startDay =
                        s.difference(minDate).inDays.clamp(0, totalDays - 1);
                    final endDay =
                        e.difference(minDate).inDays.clamp(startDay, totalDays);
                    final span = (endDay - startDay + 1).clamp(1, totalDays);
                    final stage = project.stageById(task.stageId);
                    final isDone = state.isTaskDone(task);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () =>
                            showTaskEditorSheet(context, existingTask: task),
                        borderRadius: BorderRadius.circular(10),
                        child: _TimelineRow(
                          title: task.title,
                          subtitle:
                              '${stage?.name ?? ''} • ${task.dueDate != null ? formatShortDate(task.dueDate!) : ''}',
                          isDone: isDone,
                          barColor: stage?.color ?? c.accent,
                          startFraction: startDay / totalDays,
                          widthFraction: (span / totalDays).clamp(0.05, 1.0),
                          todayFraction: todayOffset / totalDays,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            if (unscheduled.isNotEmpty) ...[
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Unscheduled Tasks',
                subtitle: 'Click a task to assign start or due dates',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: unscheduled.map((t) {
                  return ActionChip(
                    avatar: Icon(Icons.calendar_today_outlined,
                        size: 14, color: c.textMuted),
                    label: Text(t.title),
                    onPressed: () =>
                        showTaskEditorSheet(context, existingTask: t),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.barColor,
    required this.startFraction,
    required this.widthFraction,
    required this.todayFraction,
    this.isMilestone = false,
    this.isDone = false,
  });

  final String title;
  final String subtitle;
  final Color barColor;
  final double startFraction;
  final double widthFraction;
  final double todayFraction;
  final bool isMilestone;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final c = CanopyColors.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 700;

    final labelWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (isMilestone) ...[
              Icon(Icons.flag_rounded, size: 14, color: barColor),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? c.textMuted : c.textPrimary,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );

    final track = LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final left = (startFraction * w).clamp(0.0, w - 18);
        final barW = isMilestone
            ? 14.0
            : (widthFraction * w).clamp(24.0, w - left);
        final todayX = (todayFraction * w).clamp(0.0, w - 2);

        return SizedBox(
          height: 28,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Positioned(
                left: todayX,
                top: 0,
                bottom: 0,
                child: Container(
                  width: 1.5,
                  color: c.accentBright.withValues(alpha: 0.55),
                ),
              ),
              if (isMilestone)
                Positioned(
                  left: left,
                  child: Transform.rotate(
                    angle: 0.785398,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isDone ? c.accentBright : barColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                )
              else
                Positioned(
                  left: left,
                  child: Container(
                    width: barW,
                    height: 14,
                    decoration: BoxDecoration(
                      color: isDone
                          ? barColor.withValues(alpha: 0.4)
                          : barColor.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );

    if (wide) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(width: 240, child: labelWidget),
            const SizedBox(width: 20),
            Expanded(child: track),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          labelWidget,
          const SizedBox(height: 8),
          track,
        ],
      ),
    );
  }
}
