import 'package:material_ui/material_ui.dart';
import '../../models/project_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class MilestonesView extends StatelessWidget {
  const MilestonesView({super.key, required this.project});

  final Project project;

  Future<void> _showMilestoneDialog(
    BuildContext context, {
    Milestone? existing,
  }) async {
    final state = AppStateScope.of(context);
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    var targetDate =
        existing?.targetDate ?? DateTime.now().add(const Duration(days: 14));

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'New Milestone' : 'Edit Milestone'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Milestone Title',
                    hintText: 'e.g. Beta Launch, Design Sign-Off...',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Success Criteria',
                    hintText: 'What defines completion?',
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined, size: 19),
                  title: const Text('Target Date'),
                  trailing: TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: targetDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        setState(() => targetDate = picked);
                      }
                    },
                    child: Text(formatShortDate(targetDate)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () {
                  state.deleteMilestone(existing.id);
                  Navigator.of(ctx).pop();
                },
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Color(0xFFD65D62)),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final title = titleCtrl.text.trim();
                if (title.isEmpty) return;
                if (existing != null) {
                  state.updateMilestone(
                    existing.copyWith(
                      title: title,
                      description: descCtrl.text.trim(),
                      targetDate: targetDate,
                    ),
                  );
                } else {
                  state.addMilestone(
                    Milestone(
                      id: state.generateId('ms'),
                      projectId: project.id,
                      title: title,
                      description: descCtrl.text.trim(),
                      targetDate: targetDate,
                    ),
                  );
                }
                Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Add Milestone' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final milestones = state.milestonesForProject(project.id);
    final projectTasks = state.tasksForProject(project.id);

    if (milestones.isEmpty) {
      return EmptyStateView(
        icon: Icons.flag_outlined,
        title: 'Define clear project milestones',
        subtitle:
            'Break long projects into concrete checkpoints and link tasks to track real progress.',
        actionLabel: 'Create Milestone',
        onAction: () => _showMilestoneDialog(context),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 90),
          children: [
            SectionHeader(
              title: 'Goals & Milestones',
              subtitle: 'Key checkpoints keeping this project aligned',
              trailing: FilledButton.tonalIcon(
                onPressed: () => _showMilestoneDialog(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Milestone'),
              ),
            ),
            const SizedBox(height: 18),
            ...milestones.map((m) {
              final linked =
                  projectTasks.where((t) => t.milestoneId == m.id).toList();
              final linkedDone = linked.where(state.isTaskDone).length;
              final progress = linked.isEmpty
                  ? (m.isCompleted ? 1.0 : 0.0)
                  : linkedDone / linked.length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => _showMilestoneDialog(context, existing: m),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: () => state.updateMilestone(
                                  m.copyWith(isCompleted: !m.isCompleted),
                                ),
                                borderRadius: BorderRadius.circular(999),
                                child: Icon(
                                  m.isCompleted
                                      ? Icons.check_circle_rounded
                                      : Icons.flag_circle_outlined,
                                  color: m.isCompleted
                                      ? c.accentBright
                                      : c.textSecondary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  m.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        decoration: m.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: m.isCompleted
                                            ? c.textMuted
                                            : c.textPrimary,
                                      ),
                                ),
                              ),
                              StatusPill(
                                label: formatShortDate(m.targetDate),
                                color: m.isCompleted
                                    ? c.accentBright
                                    : c.textSecondary,
                                icon: Icons.calendar_today_outlined,
                                compact: true,
                              ),
                            ],
                          ),
                          if (m.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(m.description,
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 7,
                                    backgroundColor: c.surfaceElevated,
                                    valueColor: AlwaysStoppedAnimation(
                                      c.accentBright,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                linked.isEmpty
                                    ? (m.isCompleted ? 'Completed' : 'No linked tasks')
                                    : '$linkedDone / ${linked.length} tasks',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
