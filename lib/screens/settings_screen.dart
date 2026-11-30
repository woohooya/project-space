import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/theme_preferences.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _workspaceNameCtrl = TextEditingController();
  final _hexCtrl = TextEditingController();
  bool _syncedControllers = false;

  @override
  void dispose() {
    _workspaceNameCtrl.dispose();
    _hexCtrl.dispose();
    super.dispose();
  }

  String _colorToHex(Color color) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  Color? _parseHex(String input) {
    final cleaned = input.trim().replaceAll('#', '');
    if (cleaned.length != 6) return null;
    final val = int.tryParse(cleaned, radix: 16);
    if (val == null) return null;
    return Color(0xFF000000 | val);
  }

  Future<void> _showExportDialog(BuildContext context, AppState state) async {
    final jsonText = state.exportJson();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export Workspace Backup (JSON)'),
        content: SizedBox(
          width: 540,
          height: 340,
          child: SingleChildScrollView(
            child: SelectableText(
              jsonText,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: jsonText));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup JSON copied to clipboard')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('Copy JSON'),
          ),
        ],
      ),
    );
  }

  Future<void> _showImportDialog(BuildContext context, AppState state) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import Workspace Backup'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: ctrl,
            maxLines: 10,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            decoration: const InputDecoration(
              hintText: 'Paste exported Canopy JSON here...',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final err = state.importJson(ctrl.text);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(err ?? 'Workspace restored successfully!'),
                ),
              );
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final prefs = state.themePrefs;
    final hsl = HSLColor.fromColor(prefs.accentColor);

    if (!_syncedControllers) {
      _workspaceNameCtrl.text = prefs.workspaceName;
      _hexCtrl.text = _colorToHex(prefs.accentColor);
      _syncedControllers = true;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 100),
          children: [
            Text('Appearance & Preferences',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Tailor colors, spacing, and card details to suit how you like to work.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),

            // 1. Accent Color Studio
            _SettingsSection(
              title: 'Accent Color',
              subtitle:
                  'Starts with sophisticated dark green — pick any preset or craft your own color.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: kAccentPresets.map((preset) {
                      final selected =
                          prefs.accentColorValue == preset.color.toARGB32();
                      return InkWell(
                        onTap: () {
                          state.updateThemePrefs(
                            prefs.copyWith(
                              accentColorValue: preset.color.toARGB32(),
                            ),
                          );
                          _hexCtrl.text = _colorToHex(preset.color);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? c.accentSoft : c.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? c.accentBright : c.border,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: preset.color,
                                  shape: BoxShape.circle,
                                ),
                                child: selected
                                    ? const Icon(Icons.check_rounded,
                                        size: 12, color: Colors.white)
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                preset.name,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  const Divider(),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: prefs.accentColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.borderStrong),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Custom Color Mixer',
                                style: Theme.of(context).textTheme.titleSmall),
                            Text(
                              'Fine-tune hue, saturation, and depth or enter a hex code',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 112,
                        child: TextField(
                          controller: _hexCtrl,
                          decoration: const InputDecoration(
                            isDense: true,
                            labelText: 'Hex',
                          ),
                          onSubmitted: (val) {
                            final parsed = _parseHex(val);
                            if (parsed != null) {
                              state.updateThemePrefs(
                                prefs.copyWith(
                                  accentColorValue: parsed.toARGB32(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _ColorSliderRow(
                    label: 'Hue',
                    value: hsl.hue,
                    min: 0,
                    max: 360,
                    activeColor: prefs.accentColor,
                    onChanged: (v) {
                      final next = hsl.withHue(v).toColor();
                      _hexCtrl.text = _colorToHex(next);
                      state.updateThemePrefs(
                        prefs.copyWith(accentColorValue: next.toARGB32()),
                      );
                    },
                  ),
                  _ColorSliderRow(
                    label: 'Saturation',
                    value: hsl.saturation,
                    min: 0.1,
                    max: 0.9,
                    activeColor: prefs.accentColor,
                    onChanged: (v) {
                      final next = hsl.withSaturation(v).toColor();
                      _hexCtrl.text = _colorToHex(next);
                      state.updateThemePrefs(
                        prefs.copyWith(accentColorValue: next.toARGB32()),
                      );
                    },
                  ),
                  _ColorSliderRow(
                    label: 'Depth',
                    value: hsl.lightness,
                    min: 0.22,
                    max: 0.62,
                    activeColor: prefs.accentColor,
                    onChanged: (v) {
                      final next = hsl.withLightness(v).toColor();
                      _hexCtrl.text = _colorToHex(next);
                      state.updateThemePrefs(
                        prefs.copyWith(accentColorValue: next.toARGB32()),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 2. Surface Mood
            _SettingsSection(
              title: 'Surface Palette',
              subtitle: 'Choose the background tone for your workspace.',
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final twoCol = constraints.maxWidth >= 560;
                  final w = twoCol
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: SurfacePreset.values.map((preset) {
                      final selected = prefs.surfacePreset == preset;
                      final previewPalette = AppTheme.paletteFor(
                        prefs.copyWith(surfacePreset: preset),
                      );
                      return SizedBox(
                        width: w,
                        child: InkWell(
                          onTap: () => state.updateThemePrefs(
                            prefs.copyWith(surfacePreset: preset),
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: selected ? c.accentSoft : c.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected ? c.accentBright : c.border,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: previewPalette.canvas,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: previewPalette.borderStrong,
                                    ),
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: previewPalette.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(preset.label,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall),
                                      Text(
                                        preset.subtitle,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // 3. Spacing / UI Density
            _SettingsSection(
              title: 'Screen Breathing Room',
              subtitle:
                  'Adjust how airy or compact cards and lists feel.',
              child: SegmentedButton<UiDensity>(
                segments: UiDensity.values
                    .map(
                      (d) => ButtonSegment(
                        value: d,
                        label: Text(d.label),
                      ),
                    )
                    .toList(),
                selected: {prefs.density},
                onSelectionChanged: (v) => state.updateThemePrefs(
                  prefs.copyWith(density: v.first),
                ),
              ),
            ),
            const SizedBox(height: 22),

            // 4. Workspace Identity & Backup
            _SettingsSection(
              title: 'Workspace & Data Ownership',
              subtitle:
                  'Your projects are saved locally on this device. Export JSON anytime for backup.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _workspaceNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Workspace Name',
                          ),
                          onSubmitted: (v) {
                            if (v.trim().isNotEmpty) {
                              state.updateThemePrefs(
                                prefs.copyWith(workspaceName: v.trim()),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () {
                          final v = _workspaceNameCtrl.text.trim();
                          if (v.isNotEmpty) {
                            state.updateThemePrefs(
                              prefs.copyWith(workspaceName: v),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Workspace name updated'),
                              ),
                            );
                          }
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _showExportDialog(context, state),
                        icon: const Icon(Icons.download_outlined, size: 18),
                        label: const Text('Export JSON Backup'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showImportDialog(context, state),
                        icon: const Icon(Icons.upload_outlined, size: 18),
                        label: const Text('Import JSON'),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          state.resetToSampleWorkspace();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Loaded sample multi-project workspace'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Reset Sample Data'),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          state.startBlankWorkspace();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Started a clean blank workspace'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.cleaning_services_outlined,
                            size: 17),
                        label: const Text('Start Blank'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = CanopyColors.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title, subtitle: subtitle),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _ColorSliderRow extends StatelessWidget {
  const _ColorSliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.activeColor,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final Color activeColor;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 78,
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: activeColor,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
