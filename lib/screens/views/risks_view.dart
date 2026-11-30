import 'package:material_ui/material_ui.dart';
import '../../models/project_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class RisksView extends StatelessWidget {
  const RisksView({super.key, required this.project});

  final Project project;

  Future<void> _showRiskDialog(
    BuildContext context, {
    RiskItem? existing,
  }) async {
    final state = AppStateScope.of(context);
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final planCtrl = TextEditingController(text: existing?.mitigationPlan ?? '');
    final ownerCtrl = TextEditingController(text: existing?.owner ?? '');
    var severity = existing?.severity ?? RiskSeverity.medium;
    var status = existing?.status ?? RiskStatus.open;
    var isDecision = existing?.isDecision ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Log Risk or Decision' : 'Edit Entry'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Risk / Blocker'),
                        icon: Icon(Icons.shield_outlined, size: 17),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Key Decision'),
                        icon: Icon(Icons.gavel_rounded, size: 17),
                      ),
                    ],
                    selected: {isDecision},
                    onSelectionChanged: (v) =>
                        setState(() => isDecision = v.first),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: isDecision ? 'Decision Summary' : 'Risk Title',
                      hintText: isDecision
                          ? 'What was decided?'
                          : 'What could slow down or block the project?',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: planCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: isDecision ? 'Rationale & Context' : 'Mitigation Plan',
                      hintText: isDecision
                          ? 'Why did we choose this direction?'
                          : 'How will we reduce or handle this risk?',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (!isDecision) ...[
                        Expanded(
                          child: DropdownButtonFormField<RiskSeverity>(
                            initialValue: severity,
                            decoration:
                                const InputDecoration(labelText: 'Severity'),
                            items: RiskSeverity.values
                                .map((s) => DropdownMenuItem(
                                    value: s, child: Text(s.label)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => severity = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: DropdownButtonFormField<RiskStatus>(
                          initialValue: status,
                          decoration: const InputDecoration(labelText: 'Status'),
                          items: RiskStatus.values
                              .map((s) => DropdownMenuItem(
                                  value: s, child: Text(s.label)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => status = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: ownerCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Owner',
                      hintText: 'Optional',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () {
                  state.deleteRisk(existing.id);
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
                  state.updateRisk(
                    existing.copyWith(
                      title: title,
                      mitigationPlan: planCtrl.text.trim(),
                      severity: severity,
                      status: status,
                      owner: ownerCtrl.text.trim(),
                      isDecision: isDecision,
                    ),
                  );
                } else {
                  state.addRisk(
                    RiskItem(
                      id: state.generateId('risk'),
                      projectId: project.id,
                      title: title,
                      mitigationPlan: planCtrl.text.trim(),
                      severity: severity,
                      status: status,
                      owner: ownerCtrl.text.trim(),
                      isDecision: isDecision,
                      createdAt: DateTime.now(),
                    ),
                  );
                }
                Navigator.of(ctx).pop();
              },
              child: Text(existing == null ? 'Add Entry' : 'Save'),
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
    final items = state.risksForProject(project.id);

    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.shield_outlined,
        title: 'Risks & Decisions Register',
        subtitle:
            'Capture potential blockers early and document important project decisions in one calm place.',
        actionLabel: 'Log Risk or Decision',
        onAction: () => _showRiskDialog(context),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 90),
          children: [
            SectionHeader(
              title: 'Risks & Key Decisions',
              subtitle:
                  'Proactive risk mitigation and lightweight decision log',
              trailing: FilledButton.tonalIcon(
                onPressed: () => _showRiskDialog(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Entry'),
              ),
            ),
            const SizedBox(height: 18),
            ...items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => _showRiskDialog(context, existing: item),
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
                              Icon(
                                item.isDecision
                                    ? Icons.gavel_rounded
                                    : Icons.shield_outlined,
                                size: 19,
                                color: item.isDecision
                                    ? c.accentBright
                                    : item.severity.color,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              if (!item.isDecision) ...[
                                StatusPill(
                                  label: '${item.severity.label} Risk',
                                  color: item.severity.color,
                                  compact: true,
                                ),
                                const SizedBox(width: 8),
                              ],
                              StatusPill(
                                label: item.status.label,
                                color: item.status == RiskStatus.resolved
                                    ? c.accentBright
                                    : c.textSecondary,
                                compact: true,
                              ),
                            ],
                          ),
                          if (item.mitigationPlan.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              item.mitigationPlan,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          if (item.owner.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Owner: ${item.owner}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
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
