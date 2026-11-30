import 'package:material_ui/material_ui.dart';
import '../models/project_models.dart';
import '../models/theme_preferences.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/project_editor_dialog.dart';
import '../widgets/task_editor_sheet.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  ProjectHealth? _healthFilter;
  bool _showArchived = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final gap = state.themePrefs.density.sectionGap;

    final baseProjects = _showArchived
        ? state.archivedProjects
        : state.activeProjects;

    final filteredProjects = baseProjects.where((p) {
      if (_healthFilter != null && p.health != _healthFilter) return false;
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.createdAt.compareTo(a.createdAt);
      });

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 100),
          children: [
            // Calm Header
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 14,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.themePrefs.workspaceName,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'A calm overview across all your active projects.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => showTaskEditorSheet(context),
                      icon: const Icon(Icons.add_task_rounded, size: 18),
                      label: const Text('Quick Task'),
                    ),
                    FilledButton.icon(
                      onPressed: () => showProjectEditorDialog(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New Project'),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: gap + 4),

            // Calm Portfolio Metrics
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 900
                    ? 4
                    : constraints.maxWidth >= 520
                        ? 2
                        : 1;
                final cardW = (constraints.maxWidth - (cols - 1) * 14) / cols;
                return Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: cardW,
                      child: CalmMetricCard(
                        label: 'Active Projects',
                        value: '${state.activeProjects.length}',
                        icon: Icons.workspaces_outlined,
                      ),
                    ),
                    SizedBox(
                      width: cardW,
                      child: CalmMetricCard(
                        label: 'Open Tasks',
                        value: '${state.totalOpenTasks}',
                        icon: Icons.check_circle_outline_rounded,
                        onTap: () =>
                            state.selectDestination(TopDestination.focus),
                      ),
                    ),
                    SizedBox(
                      width: cardW,
                      child: CalmMetricCard(
                        label: 'Due Today',
                        value: '${state.totalDueTodayTasks}',
                        icon: Icons.today_outlined,
                        accentColor: const Color(0xFFD99B38),
                        onTap: () =>
                            state.selectDestination(TopDestination.focus),
                      ),
                    ),
                    SizedBox(
                      width: cardW,
                      child: CalmMetricCard(
                        label: 'Needs Attention',
                        value: '${state.totalOverdueTasks}',
                        subtitle: 'overdue',
                        icon: Icons.schedule_rounded,
                        accentColor: state.totalOverdueTasks > 0
                            ? const Color(0xFFD65D62)
                            : c.accentBright,
                        onTap: () =>
                            state.selectDestination(TopDestination.focus),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: gap + 8),

            // Filter Strip
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _healthFilter == null && !_showArchived,
                  onSelected: (_) => setState(() {
                    _healthFilter = null;
                    _showArchived = false;
                  }),
                ),
                ChoiceChip(
                  label: const Text('On Track'),
                  selected: _healthFilter == ProjectHealth.onTrack &&
                      !_showArchived,
                  onSelected: (_) => setState(() {
                    _healthFilter = ProjectHealth.onTrack;
                    _showArchived = false;
                  }),
                ),
                ChoiceChip(
                  label: const Text('At Risk'),
                  selected:
                      _healthFilter == ProjectHealth.atRisk && !_showArchived,
                  onSelected: (_) => setState(() {
                    _healthFilter = ProjectHealth.atRisk;
                    _showArchived = false;
                  }),
                ),
                ChoiceChip(
                  label: const Text('Blocked'),
                  selected: _healthFilter == ProjectHealth.blocked &&
                      !_showArchived,
                  onSelected: (_) => setState(() {
                    _healthFilter = ProjectHealth.blocked;
                    _showArchived = false;
                  }),
                ),
                if (state.archivedProjects.isNotEmpty)
                  ChoiceChip(
                    label: Text('Archived (${state.archivedProjects.length})'),
                    selected: _showArchived,
                    onSelected: (_) => setState(() {
                      _showArchived = true;
                      _healthFilter = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 18),

            // Projects Grid
            if (filteredProjects.isEmpty)
              EmptyStateView(
                icon: Icons.park_outlined,
                title: _showArchived
                    ? 'No archived projects'
                    : 'Start your first project',
                subtitle: _showArchived
                    ? 'Projects you archive will appear here safely.'
                    : 'Create a project with your preferred workflow stages and modules.',
                actionLabel: _showArchived ? null : 'New Project',
                onAction: _showArchived
                    ? null
                    : () => showProjectEditorDialog(context),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 960
                      ? 3
                      : constraints.maxWidth >= 600
                          ? 2
                          : 1;
                  final cardWidth =
                      (constraints.maxWidth - (cols - 1) * 18) / cols;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: filteredProjects.map((project) {
                      return SizedBox(
                        width: cardWidth,
                        child: _ProjectCard(project: project),
                      );
                    }).toList(),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final tasks = state.tasksForProject(project.id);
    final doneCount = tasks.where(state.isTaskDone).length;
    final progress = state.projectProgress(project.id);
    final overdue = state.projectOverdueCount(project.id);
    final milestones = state
        .milestonesForProject(project.id)
        .where((m) => !m.isCompleted)
        .toList();
    final nextMilestone = milestones.isNotEmpty ? milestones.first : null;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => state.openProject(project.id),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: EdgeInsets.all(state.themePrefs.density.cardPadding + 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: project.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(project.icon, color: project.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (project.targetDate != null)
                          Text(
                            'Target ${formatShortDate(project.targetDate!)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: project.isPinned ? 'Unpin' : 'Pin project',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      project.isPinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                      size: 18,
                      color: project.isPinned ? c.accentBright : c.textMuted,
                    ),
                    onPressed: () => state.toggleProjectPin(project.id),
                  ),
                  IconButton(
                    tooltip: 'Project settings',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.more_horiz_rounded,
                        size: 19, color: c.textMuted),
                    onPressed: () => showProjectEditorDialog(
                      context,
                      existingProject: project,
                    ),
                  ),
                ],
              ),
              if (project.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  project.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  HealthBadge(health: project.health, compact: true),
                  const Spacer(),
                  if (overdue > 0)
                    Text(
                      '$overdue overdue',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFD65D62),
                      ),
                    )
                  else
                    Text(
                      '${(progress * 100).round()}% done',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: c.surfaceElevated,
                  valueColor: AlwaysStoppedAnimation(project.color),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(Icons.task_alt_rounded, size: 14, color: c.textMuted),
                  const SizedBox(width: 5),
                  Text(
                    '$doneCount/${tasks.length} tasks',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (nextMilestone != null) ...[
                    const SizedBox(width: 14),
                    Icon(Icons.flag_outlined, size: 14, color: c.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        nextMilestone.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
