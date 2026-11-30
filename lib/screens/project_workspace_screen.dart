import 'package:material_ui/material_ui.dart';
import '../models/project_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/project_editor_dialog.dart';
import '../widgets/task_editor_sheet.dart';
import '../widgets/workflow_customizer_dialog.dart';
import 'views/kanban_board_view.dart';
import 'views/milestones_view.dart';
import 'views/risks_view.dart';
import 'views/task_list_view.dart';
import 'views/timeline_view.dart';

class ProjectWorkspaceScreen extends StatefulWidget {
  const ProjectWorkspaceScreen({super.key, required this.project});

  final Project project;

  @override
  State<ProjectWorkspaceScreen> createState() => _ProjectWorkspaceScreenState();
}

class _ProjectWorkspaceScreenState extends State<ProjectWorkspaceScreen> {
  String _searchQuery = '';
  TaskPriority? _priorityFilter;
  bool _showSearch = false;

  List<ProjectViewType> _availableViews(Project project) {
    return [
      ProjectViewType.board,
      ProjectViewType.list,
      if (project.modules.enableTimeline) ProjectViewType.timeline,
      if (project.modules.enableMilestones) ProjectViewType.milestones,
      if (project.modules.enableRisks) ProjectViewType.risks,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final project = widget.project;
    final availableViews = _availableViews(project);
    final activeView = availableViews.contains(project.preferredView)
        ? project.preferredView
        : ProjectViewType.board;

    final allTasks = state.tasksForProject(project.id);
    final filteredTasks = allTasks.where((t) {
      if (_priorityFilter != null && t.priority != _priorityFilter) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesTitle = t.title.toLowerCase().contains(q);
        final matchesDesc = t.description.toLowerCase().contains(q);
        final matchesTag = t.tags.any((tag) => tag.toLowerCase().contains(q));
        if (!matchesTitle && !matchesDesc && !matchesTag) return false;
      }
      return true;
    }).toList();

    final progress = state.projectProgress(project.id);
    final isWide = MediaQuery.sizeOf(context).width >= 780;

    return Column(
      children: [
        // Spacious, clean workspace header
        Container(
          padding: EdgeInsets.fromLTRB(
            isWide ? 28 : 18,
            isWide ? 22 : 14,
            isWide ? 28 : 18,
            14,
          ),
          decoration: BoxDecoration(
            color: c.canvas,
            border: Border(bottom: BorderSide(color: c.border)),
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
                    child: Icon(project.icon, color: project.color, size: 21),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                project.name,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 10),
                            HealthBadge(health: project.health, compact: true),
                          ],
                        ),
                        if (project.description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            project.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isWide) ...[
                    SizedBox(
                      width: 110,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(progress * 100).round()}% complete',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 5,
                              backgroundColor: c.surfaceElevated,
                              valueColor: AlwaysStoppedAnimation(project.color),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  IconButton(
                    tooltip: 'Filter & Search',
                    icon: Icon(
                      _showSearch ? Icons.search_off_rounded : Icons.search_rounded,
                      color: _showSearch || _priorityFilter != null
                          ? c.accentBright
                          : c.textSecondary,
                    ),
                    onPressed: () => setState(() {
                      _showSearch = !_showSearch;
                      if (!_showSearch) {
                        _searchQuery = '';
                        _priorityFilter = null;
                      }
                    }),
                  ),
                  IconButton(
                    tooltip: 'Customize workflow & cards',
                    icon: Icon(Icons.tune_rounded, color: c.textSecondary),
                    onPressed: () =>
                        showWorkflowCustomizerDialog(context, project),
                  ),
                  IconButton(
                    tooltip: 'Project settings',
                    icon: Icon(Icons.settings_outlined, color: c.textSecondary),
                    onPressed: () => showProjectEditorDialog(
                      context,
                      existingProject: project,
                    ),
                  ),
                  if (isWide) ...[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => showTaskEditorSheet(
                        context,
                        initialProjectId: project.id,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New Task'),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // View switcher pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: availableViews.map((view) {
                    final selected = activeView == view;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () => state.updateProject(
                          project.copyWith(preferredView: view),
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? c.accentSoft : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected ? c.accentBright : c.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                view.icon,
                                size: 16,
                                color: selected
                                    ? c.accentBright
                                    : c.textSecondary,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                view.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: selected
                                      ? c.accentBright
                                      : c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Optional Search & Filter Bar (progressive disclosure!)
              if (_showSearch) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 260,
                      child: TextField(
                        autofocus: true,
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Search tasks or tags...',
                          prefixIcon: Icon(Icons.search_rounded, size: 18),
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                    ...TaskPriority.values.map((p) {
                      final selected = _priorityFilter == p;
                      return FilterChip(
                        label: Text(p.label),
                        selected: selected,
                        onSelected: (v) => setState(
                          () => _priorityFilter = v ? p : null,
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Active View Canvas
        Expanded(
          child: switch (activeView) {
            ProjectViewType.board =>
              KanbanBoardView(project: project, tasks: filteredTasks),
            ProjectViewType.list =>
              TaskListView(project: project, tasks: filteredTasks),
            ProjectViewType.timeline =>
              TimelineView(project: project, tasks: filteredTasks),
            ProjectViewType.milestones => MilestonesView(project: project),
            ProjectViewType.risks => RisksView(project: project),
          },
        ),
      ],
    );
  }
}
