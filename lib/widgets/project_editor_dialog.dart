import 'package:material_ui/material_ui.dart';
import '../models/project_models.dart';
import '../models/theme_preferences.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

Future<void> showProjectEditorDialog(
  BuildContext context, {
  Project? existingProject,
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 740),
        child: _ProjectEditorContent(existingProject: existingProject),
      ),
    ),
  );
}

class _ProjectEditorContent extends StatefulWidget {
  const _ProjectEditorContent({this.existingProject});

  final Project? existingProject;

  @override
  State<_ProjectEditorContent> createState() => _ProjectEditorContentState();
}

class _ProjectEditorContentState extends State<_ProjectEditorContent> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late int _colorValue;
  late String _iconName;
  late ProjectHealth _health;
  late WorkflowTemplate _template;
  late ProjectModules _modules;
  DateTime? _targetDate;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProject;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _colorValue = p?.colorValue ?? kAccentPresets.first.color.toARGB32();
    _iconName = p?.iconName ?? 'forest';
    _health = p?.health ?? ProjectHealth.onTrack;
    _template = WorkflowTemplate.kanban;
    _modules = p?.modules ?? const ProjectModules();
    _targetDate = p?.targetDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  void _save(AppState state) {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please give your project a name.')),
      );
      return;
    }

    if (widget.existingProject != null) {
      state.updateProject(
        widget.existingProject!.copyWith(
          name: name,
          description: _descCtrl.text.trim(),
          colorValue: _colorValue,
          iconName: _iconName,
          health: _health,
          modules: _modules,
          targetDate: _targetDate,
          clearTargetDate: _targetDate == null,
        ),
      );
    } else {
      final id = state.generateId('proj');
      final proj = Project(
        id: id,
        name: name,
        description: _descCtrl.text.trim(),
        colorValue: _colorValue,
        iconName: _iconName,
        health: _health,
        stages: _template.buildStages(id),
        modules: _modules,
        createdAt: DateTime.now(),
        targetDate: _targetDate,
      );
      state.addProject(proj);
      state.openProject(proj.id);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final isNew = widget.existingProject == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 14, 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Color(_colorValue).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  projectIconFromName(_iconName),
                  size: 18,
                  color: Color(_colorValue),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isNew ? 'New Project' : 'Project Settings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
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
            padding: const EdgeInsets.all(22),
            children: [
              TextField(
                controller: _nameCtrl,
                autofocus: isNew,
                decoration: const InputDecoration(
                  labelText: 'Project Name',
                  hintText: 'e.g. Mobile App Launch, Q1 Marketing...',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Goal / Summary',
                  hintText: 'What does success look like for this project?',
                ),
              ),
              const SizedBox(height: 20),
              Text('Project Color',
                  style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: kAccentPresets.map((preset) {
                  final selected = _colorValue == preset.color.toARGB32();
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _colorValue = preset.color.toARGB32()),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: preset.color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? c.textPrimary : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check_rounded,
                              size: 16, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Icon', style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kProjectIcons.entries.map((entry) {
                  final selected = _iconName == entry.key;
                  return InkWell(
                    onTap: () => setState(() => _iconName = entry.key),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: selected ? c.accentSoft : c.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? c.accentBright : c.border,
                        ),
                      ),
                      child: Icon(
                        entry.value,
                        size: 19,
                        color: selected ? c.accentBright : c.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<ProjectHealth>(
                      initialValue: _health,
                      decoration:
                          const InputDecoration(labelText: 'Project Health'),
                      dropdownColor: c.surfaceElevated,
                      items: ProjectHealth.values.map((h) {
                        return DropdownMenuItem(
                          value: h,
                          child: Row(
                            children: [
                              Icon(h.icon, size: 16, color: h.color),
                              const SizedBox(width: 8),
                              Text(h.label),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _health = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _pickTargetDate,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Target Date',
                          suffixIcon: _targetDate != null
                              ? IconButton(
                                  icon:
                                      const Icon(Icons.close_rounded, size: 16),
                                  onPressed: () =>
                                      setState(() => _targetDate = null),
                                )
                              : Icon(Icons.calendar_today_outlined,
                                  size: 16, color: c.textMuted),
                        ),
                        child: Text(
                          _targetDate != null
                              ? formatShortDate(_targetDate!)
                              : 'Flexible',
                          style: TextStyle(
                            color: _targetDate != null
                                ? c.textPrimary
                                : c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (isNew) ...[
                const SizedBox(height: 22),
                Text('Starting Workflow Style',
                    style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(
                  'You can rename, add, or reorder stages anytime.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                ...WorkflowTemplate.values.map((tpl) {
                  final selected = _template == tpl;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => setState(() => _template = tpl),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selected ? c.accentSoft : c.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? c.accentBright : c.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 19,
                              color:
                                  selected ? c.accentBright : c.textMuted,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tpl.label,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall),
                                  const SizedBox(height: 2),
                                  Text(tpl.description,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 18),
              Text('Enabled Modules',
                  style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 4),
              Text(
                'Turn off modules you don\'t need to keep screens calm.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Timeline & Schedule View'),
                value: _modules.enableTimeline,
                onChanged: (v) => setState(
                  () => _modules = _modules.copyWith(enableTimeline: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Goals & Milestones'),
                value: _modules.enableMilestones,
                onChanged: (v) => setState(
                  () => _modules = _modules.copyWith(enableMilestones: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Risks & Decisions Register'),
                value: _modules.enableRisks,
                onChanged: (v) => setState(
                  () => _modules = _modules.copyWith(enableRisks: v),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Effort Hour Estimates'),
                value: _modules.enableEffort,
                onChanged: (v) => setState(
                  () => _modules = _modules.copyWith(enableEffort: v),
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
          child: Row(
            children: [
              if (!isNew)
                TextButton.icon(
                  onPressed: () {
                    state.toggleProjectArchive(widget.existingProject!.id);
                    Navigator.of(context).pop();
                  },
                  icon: Icon(
                    widget.existingProject!.isArchived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                    size: 18,
                  ),
                  label: Text(
                    widget.existingProject!.isArchived ? 'Restore' : 'Archive',
                  ),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: () => _save(state),
                child: Text(isNew ? 'Create Project' : 'Save Project'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
