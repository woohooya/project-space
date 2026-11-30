import 'package:material_ui/material_ui.dart';
import '../models/project_models.dart';
import '../models/theme_preferences.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

Future<void> showWorkflowCustomizerDialog(
  BuildContext context,
  Project project,
) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 720),
        child: _WorkflowCustomizerContent(project: project),
      ),
    ),
  );
}

class _WorkflowCustomizerContent extends StatefulWidget {
  const _WorkflowCustomizerContent({required this.project});

  final Project project;

  @override
  State<_WorkflowCustomizerContent> createState() =>
      _WorkflowCustomizerContentState();
}

class _WorkflowCustomizerContentState
    extends State<_WorkflowCustomizerContent> {
  late List<WorkflowStage> _stages;
  final _newStageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _stages = List.of(widget.project.stages);
  }

  @override
  void dispose() {
    _newStageCtrl.dispose();
    super.dispose();
  }

  void _addStage(AppState state) {
    final name = _newStageCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _stages.add(
        WorkflowStage(
          id: state.generateId('stage'),
          name: name,
          colorValue: kAccentPresets[_stages.length % kAccentPresets.length]
              .color
              .toARGB32(),
        ),
      );
      _newStageCtrl.clear();
    });
  }

  void _save(AppState state) {
    if (_stages.isEmpty) return;
    // Ensure at least one done stage exists
    if (!_stages.any((s) => s.isDoneStage)) {
      _stages[_stages.length - 1] =
          _stages.last.copyWith(isDoneStage: true);
    }
    state.updateProject(widget.project.copyWith(stages: _stages));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final cardDisplay = state.themePrefs.cardDisplay;

    return DefaultTabController(
      length: 2,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 14, 8),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: c.accentBright),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Customize Workflow',
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(
                        'Adapt stages, WIP limits, and card detail to how you work',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          TabBar(
            labelColor: c.accentBright,
            unselectedLabelColor: c.textSecondary,
            indicatorColor: c.accentBright,
            dividerColor: c.border,
            tabs: const [
              Tab(text: 'Stages & WIP Limits'),
              Tab(text: 'Card Fields'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Tab 1: Stages
                Column(
                  children: [
                    Expanded(
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.all(18),
                        itemCount: _stages.length,
                        onReorderItem: (oldIndex, newIndex) {
                          setState(() {
                            final item = _stages.removeAt(oldIndex);
                            _stages.insert(newIndex, item);
                          });
                        },
                        itemBuilder: (context, index) {
                          final stage = _stages[index];
                          return Container(
                            key: ValueKey(stage.id),
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: c.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: c.border),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.drag_indicator_rounded,
                                    size: 18, color: c.textMuted),
                                const SizedBox(width: 10),
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: stage.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: stage.name,
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      filled: false,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                    onChanged: (val) {
                                      if (val.trim().isNotEmpty) {
                                        _stages[index] =
                                            stage.copyWith(name: val.trim());
                                      }
                                    },
                                  ),
                                ),
                                Tooltip(
                                  message: 'WIP Limit (blank = unlimited)',
                                  child: SizedBox(
                                    width: 72,
                                    child: TextFormField(
                                      initialValue:
                                          stage.wipLimit?.toString() ?? '',
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      decoration: const InputDecoration(
                                        isDense: true,
                                        hintText: 'WIP',
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 8,
                                        ),
                                      ),
                                      onChanged: (val) {
                                        final parsed = int.tryParse(val.trim());
                                        _stages[index] = parsed == null
                                            ? stage.copyWith(
                                                clearWipLimit: true)
                                            : stage.copyWith(wipLimit: parsed);
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Tooltip(
                                  message: 'Marks tasks in this stage as Done',
                                  child: FilterChip(
                                    label: const Text('Done'),
                                    selected: stage.isDoneStage,
                                    onSelected: (v) {
                                      setState(() {
                                        _stages[index] =
                                            stage.copyWith(isDoneStage: v);
                                      });
                                    },
                                  ),
                                ),
                                if (_stages.length > 2)
                                  IconButton(
                                    tooltip: 'Remove stage',
                                    icon: Icon(Icons.delete_outline_rounded,
                                        size: 18, color: c.textMuted),
                                    onPressed: () {
                                      setState(() => _stages.removeAt(index));
                                    },
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _newStageCtrl,
                              decoration: const InputDecoration(
                                hintText: 'Add a new stage (e.g. QA, Review)...',
                              ),
                              onSubmitted: (_) => _addStage(state),
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () => _addStage(state),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Tab 2: Card Fields
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      'Choose what appears on task cards to keep boards clean and uncluttered.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Priority Badge'),
                      subtitle: const Text('Show Low / Medium / High / Urgent'),
                      value: cardDisplay.showPriority,
                      onChanged: (v) => state.updateThemePrefs(
                        state.themePrefs.copyWith(
                          cardDisplay: cardDisplay.copyWith(showPriority: v),
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Due Date'),
                      subtitle: const Text('Highlight upcoming and overdue dates'),
                      value: cardDisplay.showDueDate,
                      onChanged: (v) => state.updateThemePrefs(
                        state.themePrefs.copyWith(
                          cardDisplay: cardDisplay.copyWith(showDueDate: v),
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Subtask Progress'),
                      subtitle: const Text('Show checklist completion ratio'),
                      value: cardDisplay.showSubtaskProgress,
                      onChanged: (v) => state.updateThemePrefs(
                        state.themePrefs.copyWith(
                          cardDisplay:
                              cardDisplay.copyWith(showSubtaskProgress: v),
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tags'),
                      subtitle: const Text('Show up to 3 category pills'),
                      value: cardDisplay.showTags,
                      onChanged: (v) => state.updateThemePrefs(
                        state.themePrefs.copyWith(
                          cardDisplay: cardDisplay.copyWith(showTags: v),
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Effort Estimate'),
                      subtitle: const Text('Show estimated hours on cards'),
                      value: cardDisplay.showEffort,
                      onChanged: (v) => state.updateThemePrefs(
                        state.themePrefs.copyWith(
                          cardDisplay: cardDisplay.copyWith(showEffort: v),
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Owner / Assignee'),
                      subtitle: const Text('Show who owns the task'),
                      value: cardDisplay.showAssignee,
                      onChanged: (v) => state.updateThemePrefs(
                        state.themePrefs.copyWith(
                          cardDisplay: cardDisplay.copyWith(showAssignee: v),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () => _save(state),
                  child: const Text('Save Workflow'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
