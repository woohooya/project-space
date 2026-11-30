import 'package:material_ui/material_ui.dart';

enum SurfacePreset {
  obsidianForest,
  midnightSlate,
  warmCharcoal,
  softLinen,
}

extension SurfacePresetX on SurfacePreset {
  String get label {
    switch (this) {
      case SurfacePreset.obsidianForest:
        return 'Obsidian Forest';
      case SurfacePreset.midnightSlate:
        return 'Midnight Slate';
      case SurfacePreset.warmCharcoal:
        return 'Warm Charcoal';
      case SurfacePreset.softLinen:
        return 'Soft Linen (Light)';
    }
  }

  String get subtitle {
    switch (this) {
      case SurfacePreset.obsidianForest:
        return 'Deep charcoal with subtle forest warmth';
      case SurfacePreset.midnightSlate:
        return 'Crisp cool-toned dark workspace';
      case SurfacePreset.warmCharcoal:
        return 'Soft earthy dark tones';
      case SurfacePreset.softLinen:
        return 'Calm daylight surface';
    }
  }

  bool get isDark => this != SurfacePreset.softLinen;
}

enum UiDensity {
  airy,
  balanced,
  compact,
}

extension UiDensityX on UiDensity {
  String get label {
    switch (this) {
      case UiDensity.airy:
        return 'Airy';
      case UiDensity.balanced:
        return 'Balanced';
      case UiDensity.compact:
        return 'Compact';
    }
  }

  String get description {
    switch (this) {
      case UiDensity.airy:
        return 'Generous breathing room and calm spacing';
      case UiDensity.balanced:
        return 'Comfortable everyday balance';
      case UiDensity.compact:
        return 'Fit more items on screen';
    }
  }

  double get cardPadding {
    switch (this) {
      case UiDensity.airy:
        return 18.0;
      case UiDensity.balanced:
        return 14.0;
      case UiDensity.compact:
        return 10.0;
    }
  }

  double get sectionGap {
    switch (this) {
      case UiDensity.airy:
        return 24.0;
      case UiDensity.balanced:
        return 18.0;
      case UiDensity.compact:
        return 12.0;
    }
  }

  double get itemGap {
    switch (this) {
      case UiDensity.airy:
        return 14.0;
      case UiDensity.balanced:
        return 10.0;
      case UiDensity.compact:
        return 7.0;
    }
  }
}

class AccentPreset {
  const AccentPreset({
    required this.name,
    required this.color,
  });

  final String name;
  final Color color;
}

const List<AccentPreset> kAccentPresets = [
  AccentPreset(name: 'Forest Canopy', color: Color(0xFF2D7A56)),
  AccentPreset(name: 'Deep Pine', color: Color(0xFF1F6346)),
  AccentPreset(name: 'Sage Moss', color: Color(0xFF4B8B68)),
  AccentPreset(name: 'Fjord Teal', color: Color(0xFF267D84)),
  AccentPreset(name: 'Slate Indigo', color: Color(0xFF5668B8)),
  AccentPreset(name: 'Warm Amber', color: Color(0xFFC08234)),
  AccentPreset(name: 'Terracotta', color: Color(0xFFB35760)),
  AccentPreset(name: 'Dusk Plum', color: Color(0xFF845AA6)),
];

class CardDisplayConfig {
  const CardDisplayConfig({
    this.showPriority = true,
    this.showDueDate = true,
    this.showSubtaskProgress = true,
    this.showTags = true,
    this.showEffort = false,
    this.showAssignee = false,
  });

  final bool showPriority;
  final bool showDueDate;
  final bool showSubtaskProgress;
  final bool showTags;
  final bool showEffort;
  final bool showAssignee;

  CardDisplayConfig copyWith({
    bool? showPriority,
    bool? showDueDate,
    bool? showSubtaskProgress,
    bool? showTags,
    bool? showEffort,
    bool? showAssignee,
  }) {
    return CardDisplayConfig(
      showPriority: showPriority ?? this.showPriority,
      showDueDate: showDueDate ?? this.showDueDate,
      showSubtaskProgress: showSubtaskProgress ?? this.showSubtaskProgress,
      showTags: showTags ?? this.showTags,
      showEffort: showEffort ?? this.showEffort,
      showAssignee: showAssignee ?? this.showAssignee,
    );
  }

  Map<String, dynamic> toJson() => {
        'showPriority': showPriority,
        'showDueDate': showDueDate,
        'showSubtaskProgress': showSubtaskProgress,
        'showTags': showTags,
        'showEffort': showEffort,
        'showAssignee': showAssignee,
      };

  factory CardDisplayConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const CardDisplayConfig();
    return CardDisplayConfig(
      showPriority: json['showPriority'] as bool? ?? true,
      showDueDate: json['showDueDate'] as bool? ?? true,
      showSubtaskProgress: json['showSubtaskProgress'] as bool? ?? true,
      showTags: json['showTags'] as bool? ?? true,
      showEffort: json['showEffort'] as bool? ?? false,
      showAssignee: json['showAssignee'] as bool? ?? false,
    );
  }
}

class ThemePreferences {
  const ThemePreferences({
    this.accentColorValue = 0xFF2D7A56,
    this.surfacePreset = SurfacePreset.obsidianForest,
    this.density = UiDensity.airy,
    this.cardDisplay = const CardDisplayConfig(),
    this.workspaceName = 'My Workspace',
  });

  final int accentColorValue;
  final SurfacePreset surfacePreset;
  final UiDensity density;
  final CardDisplayConfig cardDisplay;
  final String workspaceName;

  Color get accentColor => Color(accentColorValue);

  ThemePreferences copyWith({
    int? accentColorValue,
    SurfacePreset? surfacePreset,
    UiDensity? density,
    CardDisplayConfig? cardDisplay,
    String? workspaceName,
  }) {
    return ThemePreferences(
      accentColorValue: accentColorValue ?? this.accentColorValue,
      surfacePreset: surfacePreset ?? this.surfacePreset,
      density: density ?? this.density,
      cardDisplay: cardDisplay ?? this.cardDisplay,
      workspaceName: workspaceName ?? this.workspaceName,
    );
  }

  Map<String, dynamic> toJson() => {
        'accentColorValue': accentColorValue,
        'surfacePreset': surfacePreset.name,
        'density': density.name,
        'cardDisplay': cardDisplay.toJson(),
        'workspaceName': workspaceName,
      };

  factory ThemePreferences.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ThemePreferences();
    return ThemePreferences(
      accentColorValue: json['accentColorValue'] as int? ?? 0xFF2D7A56,
      surfacePreset: SurfacePreset.values.firstWhere(
        (e) => e.name == json['surfacePreset'],
        orElse: () => SurfacePreset.obsidianForest,
      ),
      density: UiDensity.values.firstWhere(
        (e) => e.name == json['density'],
        orElse: () => UiDensity.airy,
      ),
      cardDisplay: CardDisplayConfig.fromJson(
        json['cardDisplay'] as Map<String, dynamic>?,
      ),
      workspaceName: json['workspaceName'] as String? ?? 'My Workspace',
    );
  }
}
