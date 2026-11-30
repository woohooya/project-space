import 'package:material_ui/material_ui.dart';
import '../models/project_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

Future<void> showTaskEditorSheet(
  BuildContext context, {
  TaskItem? existingTask,
  String? initialProjectId,
  String? initialStageId,
}) async {
  final state = AppStateScope.of(context);
  if (state.activeProjects.isEmpty && existingTask == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Create a project first to add tasks.')),
    );
    return;
  }

  final isWide = MediaQuery.sizeOf(context).width >= 720;

  if (isWide) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620, maxHeight: 760),
          child: _TaskEditorContent(
            existingTask: existingTask,
            initialProjectId: initialProjectId,
            initialStageId: initialStageId,
          ),
        ),
      ),
    );
  } else {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => _TaskEditorContent(
          existingTask: existingTask,
          initialProjectId: initialProjectId,
          initialStageId: initialStageId,
          scrollController: scrollController,
        ),
      ),
    );
  }
}

class _TaskEditorContent extends StatefulWidget {
  const _TaskEditorContent({
    this.existingTask,
    this.initialProjectId,
    this.initialStageId,
    this.scrollController,
  });

  final TaskItem? existingTask;
  final String? initialProjectId;
  final String? initialStageId;
  final ScrollController? scrollController;

  @override
  State<_TaskEditorContent> createState() => _TaskEditorContentState();
}

class _TaskEditorContentState extends State<_TaskEditorContent> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _assigneeCtrl;
  late final TextEditingController _effortCtrl;
  late final TextEditingController _tagCtrl;
  late final TextEditingController _subtaskCtrl;

  late String _projectId;
  late String _stageId;
  late TaskPriority _priority;
  DateTime? _startDate;
  DateTime? _dueDate;
  String? _milestoneId;
  String? _blockedByTaskId;
  late List<String> _tags;
  late List<SubTask> _subtasks;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _assigneeCtrl = TextEditingController(text: t?.assignee ?? '');
    _effortCtrl = TextEditingController(
      text: t?.effortHours != null ? t!.effortHours.toString() : '',
    );
    _tagCtrl = TextEditingController();
    _subtaskCtrl = TextEditingController();

    _priority = t?.priority ?? TaskPriority.medium;
    _startDate = t?.startDate;
    _dueDate = t?.dueDate;
    _milestoneId = t?.milestoneId;
    _blockedByTaskId = t?.blockedByTaskId;
    _tags = List.of(t?.tags ?? []);
    _subtasks = List.of(t?.subtasks ?? []);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final state = AppStateScope.of(context);
    final t = widget.existingTask;
    final defaultProj = state.projectById(
          t?.projectId ?? widget.initialProjectId ?? state.activeProjectId ?? '',
        ) ??
        state.activeProjects.first;
    _projectId = defaultProj.id;
    _stageId = t?.stageId ??
        widget.initialStageId ??
        (defaultProj.stages.isNotEmpty ? defaultProj.stages.first.id : '');
    _initialized = true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _assigneeCtrl.dispose();
    _effortCtrl.dispose();
    _tagCtrl.dispose();
    _subtaskCtrl.dispose();
    super.dispose();
  }

  void _addTag() {
    final val = _tagCtrl.text.trim();
    if (val.isEmpty || _tags.contains(val)) return;
    setState(() {
      _tags.add(val);
      _tagCtrl.clear();
    });
  }

  void _addSubtask(AppState state) {
    final val = _subtaskCtrl.text.trim();
    if (val.isEmpty) return;
    setState(() {
      _subtasks.add(SubTask(id: state.generateId('st'), title: val));
      _subtaskCtrl.clear();
    });
  }

  Future<void> _pickDate({required bool isDue}) async {
    final initial =
        (isDue ? _dueDate : _startDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        if (isDue) {
          _dueDate = picked;
        } else {
          _startDate = picked;
        }
      });
    }
  }

  void _save(AppState state) {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title.')),
      );
      return;
    }

    final effort = double.tryParse(_effortCtrl.text.trim());
    if (widget.existingTask != null) {
      state.updateTask(
        widget.existingTask!.copyWith(
          projectId: _projectId,
          stageId: _stageId,
          title: title,
          description: _descCtrl.text.trim(),
          priority: _priority,
          startDate: _startDate,
          clearStartDate: _startDate == null,
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
          effortHours: effort,
          clearEffort: effort == null,
          tags: _tags,
          assignee: _assigneeCtrl.text.trim(),
          subtasks: _subtasks,
          milestoneId: _milestoneId,
          clearMilestone: _milestoneId == null,
          blockedByTaskId: _blockedByTaskId,
          clearBlockedBy: _blockedByTaskId == null,
        ),
      );
    } else {
      state.addTask(
        TaskItem(
          id: state.generateId('task'),
          projectId: _projectId,
          stageId: _stageId,
          title: title,
          description: _descCtrl.text.trim(),
          priority: _priority,
          startDate: _startDate,
          dueDate: _dueDate,
          effortHours: effort,
          tags: _tags,
          assignee: _assigneeCtrl.text.trim(),
          subtasks: _subtasks,
          milestoneId: _milestoneId,
          blockedByTaskId: _blockedByTaskId,
          createdAt: DateTime.now(),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final project = state.projectById(_projectId) ?? state.activeProjects.first;
    final stages = project.stages;
    if (!stages.any((s) => s.id == _stageId) && stages.isNotEmpty) {
      _stageId = stages.first.id;
    }
    final milestones = state.milestonesForProject(project.id);
    if (_milestoneId != null && !milestones.any((m) => m.id == _milestoneId)) {
      _milestoneId = null;
    }
    final otherTasks = state
        .tasksForProject(project.id)
        .where((t) => t.id != widget.existingTask?.id)
        .toList();
    if (_blockedByTaskId != null &&
        !otherTasks.any((t) => t.id == _blockedByTaskId)) {
      _blockedByTaskId = null;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 14, 12),
          child: Row(
            children: [
              Icon(
                widget.existingTask == null
                    ? Icons.add_task_rounded
                    : Icons.edit_note_rounded,
                color: c.accentBright,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.existingTask == null ? 'New Task' : 'Edit Task',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (widget.existingTask != null)
                IconButton(
                  tooltip: 'Delete task',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFD65D62),
                  ),
                  onPressed: () {
                    state.deleteTask(widget.existingTask!.id);
                    Navigator.of(context).pop();
                  },
                ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.all(22),
            children: [
              TextField(
                controller: _titleCtrl,
                autofocus: widget.existingTask == null,
                style: Theme.of(context).textTheme.titleMedium,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'What needs to move forward?',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes & Acceptance Criteria',
                  hintText: 'Add context, links, or definition of done...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _projectId,
                      decoration: const InputDecoration(labelText: 'Project'),
                      dropdownColor: c.surfaceElevated,
                      items: state.activeProjects.map((p) {
                        return DropdownMenuItem(
                          value: p.id,
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: p.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  p.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        final newProj = state.projectById(val);
                        setState(() {
                          _projectId = val;
                          if (newProj != null && newProj.stages.isNotEmpty) {
                            _stageId = newProj.stages.first.id;
                          }
                          _milestoneId = null;
                          _blockedByTaskId = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _stageId,
                      decoration: const InputDecoration(labelText: 'Stage'),
                      dropdownColor: c.surfaceElevated,
                      items: stages.map((s) {
                        return DropdownMenuItem(
                          value: s.id,
                          child: Text(s.name, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _stageId = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text('Priority', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TaskPriority.values.map((p) {
                  final selected = _priority == p;
                  return ChoiceChip(
                    label: Text(p.label),
                    selected: selected,
                    selectedColor: p.color.withValues(alpha: 0.22),
                    side: BorderSide(
                      color: selected ? p.color : c.border,
                    ),
                    labelStyle: TextStyle(
                      color: selected ? p.color : c.textSecondary,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                    onSelected: (_) => setState(() => _priority = p),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _DateFieldButton(
                      label: 'Start Date',
                      date: _startDate,
                      onTap: () => _pickDate(isDue: false),
                      onClear: _startDate != null
                          ? () => setState(() => _startDate = null)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateFieldButton(
                      label: 'Due Date',
                      date: _dueDate,
                      onTap: () => _pickDate(isDue: true),
                      onClear: _dueDate != null
                          ? () => setState(() => _dueDate = null)
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _assigneeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Owner / Assignee',
                        hintText: 'Optional',
                      ),
                    ),
                  ),
                  if (project.modules.enableEffort) ...[
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 130,
                      child: TextField(
                        controller: _effortCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Effort (hrs)',
                          hintText: 'e.g. 3',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (project.modules.enableMilestones && milestones.isNotEmpty) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  initialValue: _milestoneId,
                  decoration: const InputDecoration(
                    labelText: 'Linked Milestone',
                  ),
                  dropdownColor: c.surfaceElevated,
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('None'),
                    ),
                    ...milestones.map(
                      (m) => DropdownMenuItem<String?>(
                        value: m.id,
                        child: Text(m.title, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _milestoneId = val),
                ),
              ],
              if (otherTasks.isNotEmpty) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  initialValue: _blockedByTaskId,
                  decoration: const InputDecoration(
                    labelText: 'Dependency (Blocked By)',
                  ),
                  dropdownColor: c.surfaceElevated,
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('No blocker'),
                    ),
                    ...otherTasks.map(
                      (t) => DropdownMenuItem<String?>(
                        value: t.id,
                        child: Text(t.title, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _blockedByTaskId = val),
                ),
              ],
              const SizedBox(height: 22),
              Text('Subtasks Checklist',
                  style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              ..._subtasks.map((st) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Checkbox(
                        value: st.isDone,
                        activeColor: c.accent,
                        onChanged: (v) {
                          setState(() {
                            final i = _subtasks.indexWhere((x) => x.id == st.id);
                            if (i != -1) {
                              _subtasks[i] = st.copyWith(isDone: v ?? false);
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: Text(
                          st.title,
                          style: TextStyle(
                            decoration:
                                st.isDone ? TextDecoration.lineThrough : null,
                            color: st.isDone ? c.textMuted : c.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded,
                            size: 18, color: c.textMuted),
                        onPressed: () => setState(
                          () => _subtasks.removeWhere((x) => x.id == st.id),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _subtaskCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Add a checklist step...',
                      ),
                      onSubmitted: (_) => _addSubtask(state),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => _addSubtask(state),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text('Tags', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              if (_tags.isNotEmpty) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _tags.map((tag) {
                    return InputChip(
                      label: Text(tag),
                      onDeleted: () => setState(() => _tags.remove(tag)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Add tag (e.g. Design, Backend)...',
                      ),
                      onSubmitted: (_) => _addTag(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _addTag,
                    child: const Text('Add'),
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
                child: Text(
                  widget.existingTask == null ? 'Create Task' : 'Save Changes',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateFieldButton extends StatelessWidget {
  const _DateFieldButton({
    required this.label,
    required this.date,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = CanopyColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: onClear != null
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 16),
                  onPressed: onClear,
                )
              : Icon(Icons.calendar_today_outlined,
                  size: 16, color: c.textMuted),
        ),
        child: Text(
          date != null ? formatShortDate(date!) : 'Not set',
          style: TextStyle(
            color: date != null ? c.textPrimary : c.textMuted,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
