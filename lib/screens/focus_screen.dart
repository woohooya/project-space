import 'package:material_ui/material_ui.dart';
import '../models/project_models.dart';
import '../models/theme_preferences.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/task_card.dart';
import '../widgets/task_editor_sheet.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  String? _projectFilterId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final gap = state.themePrefs.density.sectionGap;

    final activeProjectIds = state.activeProjects.map((p) => p.id).toSet();
    final openTasks = state.tasks.where((t) {
      if (!activeProjectIds.contains(t.projectId)) return false;
      if (state.isTaskDone(t)) return false;
      if (_projectFilterId != null && t.projectId != _projectFilterId) {
        return false;
      }
      return true;
    }).toList();

    final overdue = openTasks.where((t) => t.isOverdue(false)).toList();
    final dueToday = openTasks.where((t) => t.isDueToday()).toList();
    final usedIds = {...overdue.map((e) => e.id), ...dueToday.map((e) => e.id)};
    final highPriority = openTasks
        .where((t) =>
            !usedIds.contains(t.id) &&
            (t.priority == TaskPriority.urgent ||
                t.priority == TaskPriority.high))
        .toList();
    final usedIds2 = {...usedIds, ...highPriority.map((e) => e.id)};
    final upcoming = openTasks.where((t) => !usedIds2.contains(t.id)).toList()
      ..sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 100),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Focus',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Cross-project clarity on what matters most right now.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => showTaskEditorSheet(
                    context,
                    initialProjectId: _projectFilterId,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New Task'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Cross-project filter chips
            if (state.activeProjects.length > 1) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All Projects'),
                    selected: _projectFilterId == null,
                    onSelected: (_) => setState(() => _projectFilterId = null),
                  ),
                  ...state.activeProjects.map((p) {
                    return ChoiceChip(
                      avatar: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: p.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      label: Text(p.name),
                      selected: _projectFilterId == p.id,
                      onSelected: (_) =>
                          setState(() => _projectFilterId = p.id),
                    );
                  }),
                ],
              ),
              SizedBox(height: gap),
            ],

            if (openTasks.isEmpty)
              EmptyStateView(
                icon: Icons.spa_outlined,
                title: 'All clear!',
                subtitle:
                    'You have no open tasks matching this view. Take a breath or add a new task.',
                actionLabel: 'Add Task',
                onAction: () => showTaskEditorSheet(context),
              )
            else ...[
              if (overdue.isNotEmpty) ...[
                _FocusGroup(
                  title: 'Overdue',
                  count: overdue.length,
                  accentColor: const Color(0xFFD65D62),
                  tasks: overdue,
                ),
                SizedBox(height: gap),
              ],
              if (dueToday.isNotEmpty) ...[
                _FocusGroup(
                  title: 'Due Today',
                  count: dueToday.length,
                  accentColor: const Color(0xFFD99B38),
                  tasks: dueToday,
                ),
                SizedBox(height: gap),
              ],
              if (highPriority.isNotEmpty) ...[
                _FocusGroup(
                  title: 'High Priority',
                  count: highPriority.length,
                  accentColor: c.accentBright,
                  tasks: highPriority,
                ),
                SizedBox(height: gap),
              ],
              if (upcoming.isNotEmpty)
                _FocusGroup(
                  title: 'Up Next',
                  count: upcoming.length,
                  accentColor: c.textSecondary,
                  tasks: upcoming,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FocusGroup extends StatelessWidget {
  const _FocusGroup({
    required this.title,
    required this.count,
    required this.accentColor,
    required this.tasks,
  });

  final String title;
  final int count;
  final Color accentColor;
  final List<TaskItem> tasks;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final gap = state.themePrefs.density.itemGap;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: 8),
            Text('$count', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 680;
            if (!twoCol) {
              return Column(
                children: tasks
                    .map(
                      (t) => Padding(
                        padding: EdgeInsets.only(bottom: gap),
                        child: TaskCard(
                          task: t,
                          showProjectBadge: true,
                          onTap: () =>
                              showTaskEditorSheet(context, existingTask: t),
                        ),
                      ),
                    )
                    .toList(),
              );
            }
            final cardW = (constraints.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: tasks
                  .map(
                    (t) => SizedBox(
                      width: cardW,
                      child: TaskCard(
                        task: t,
                        showProjectBadge: true,
                        onTap: () =>
                            showTaskEditorSheet(context, existingTask: t),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
