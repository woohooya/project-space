import 'package:material_ui/material_ui.dart';
import '../../models/project_models.dart';
import '../../models/theme_preferences.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/task_card.dart';
import '../../widgets/task_editor_sheet.dart';

class KanbanBoardView extends StatelessWidget {
  const KanbanBoardView({
    super.key,
    required this.project,
    required this.tasks,
  });

  final Project project;
  final List<TaskItem> tasks;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final gap = state.themePrefs.density.itemGap;

    return LayoutBuilder(
      builder: (context, constraints) {
        final colWidth = constraints.maxWidth < 600 ? 295.0 : 316.0;
        return Scrollbar(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            itemCount: project.stages.length,
            separatorBuilder: (_, _) => SizedBox(width: gap + 4),
            itemBuilder: (context, index) {
              final stage = project.stages[index];
              final stageTasks =
                  tasks.where((t) => t.stageId == stage.id).toList();
              return SizedBox(
                width: colWidth,
                child: _KanbanColumn(
                  project: project,
                  stage: stage,
                  tasks: stageTasks,
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _KanbanColumn extends StatefulWidget {
  const _KanbanColumn({
    required this.project,
    required this.stage,
    required this.tasks,
  });

  final Project project;
  final WorkflowStage stage;
  final List<TaskItem> tasks;

  @override
  State<_KanbanColumn> createState() => _KanbanColumnState();
}

class _KanbanColumnState extends State<_KanbanColumn> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final gap = state.themePrefs.density.itemGap;
    final wipLimit = widget.stage.wipLimit;
    final overWip = wipLimit != null && widget.tasks.length > wipLimit;

    return DragTarget<TaskItem>(
      onWillAcceptWithDetails: (details) {
        if (!_isHovered) setState(() => _isHovered = true);
        return details.data.stageId != widget.stage.id;
      },
      onLeave: (_) {
        if (_isHovered) setState(() => _isHovered = false);
      },
      onAcceptWithDetails: (details) {
        setState(() => _isHovered = false);
        state.moveTaskToStage(details.data.id, widget.stage.id);
      },
      builder: (context, candidateData, rejectedData) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: _isHovered ? c.accentSoft.withValues(alpha: 0.45) : c.surfaceSubtle,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _isHovered
                  ? c.accentBright
                  : overWip
                      ? const Color(0xFFD99B38).withValues(alpha: 0.6)
                      : c.border,
              width: _isHovered ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              // Column header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: widget.stage.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        widget.stage.name,
                        style: Theme.of(context).textTheme.titleSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: overWip
                            ? const Color(0xFFD99B38).withValues(alpha: 0.18)
                            : c.surfaceElevated,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        wipLimit != null
                            ? '${widget.tasks.length}/$wipLimit'
                            : '${widget.tasks.length}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: overWip
                              ? const Color(0xFFD99B38)
                              : c.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Add task to ${widget.stage.name}',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.add_rounded,
                          size: 19, color: c.textSecondary),
                      onPressed: () => showTaskEditorSheet(
                        context,
                        initialProjectId: widget.project.id,
                        initialStageId: widget.stage.id,
                      ),
                    ),
                  ],
                ),
              ),
              if (overWip)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD99B38).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 14, color: Color(0xFFD99B38)),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'WIP limit exceeded — finish before starting new',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFFD99B38),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Tasks
              Expanded(
                child: widget.tasks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Drop tasks here',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 2, 12, 14),
                        itemCount: widget.tasks.length,
                        separatorBuilder: (_, _) => SizedBox(height: gap),
                        itemBuilder: (context, idx) {
                          final task = widget.tasks[idx];
                          return LongPressDraggable<TaskItem>(
                            data: task,
                            delay: const Duration(milliseconds: 140),
                            feedback: SizedBox(
                              width: 292,
                              child: TaskCard(
                                task: task,
                                onTap: () {},
                                isDragging: true,
                              ),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: TaskCard(task: task, onTap: () {}),
                            ),
                            child: TaskCard(
                              task: task,
                              onTap: () => showTaskEditorSheet(
                                context,
                                existingTask: task,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
