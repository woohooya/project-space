import 'package:material_ui/material_ui.dart';

enum ProjectHealth {
  onTrack,
  atRisk,
  blocked,
  paused,
  completed,
}

extension ProjectHealthX on ProjectHealth {
  String get label {
    switch (this) {
      case ProjectHealth.onTrack:
        return 'On Track';
      case ProjectHealth.atRisk:
        return 'At Risk';
      case ProjectHealth.blocked:
        return 'Blocked';
      case ProjectHealth.paused:
        return 'Paused';
      case ProjectHealth.completed:
        return 'Completed';
    }
  }

  Color get color {
    switch (this) {
      case ProjectHealth.onTrack:
        return const Color(0xFF3FA374);
      case ProjectHealth.atRisk:
        return const Color(0xFFD99B38);
      case ProjectHealth.blocked:
        return const Color(0xFFD65D62);
      case ProjectHealth.paused:
        return const Color(0xFF7D8E87);
      case ProjectHealth.completed:
        return const Color(0xFF4F9AD8);
    }
  }

  IconData get icon {
    switch (this) {
      case ProjectHealth.onTrack:
        return Icons.check_circle_outline_rounded;
      case ProjectHealth.atRisk:
        return Icons.warning_amber_rounded;
      case ProjectHealth.blocked:
        return Icons.block_rounded;
      case ProjectHealth.paused:
        return Icons.pause_circle_outline_rounded;
      case ProjectHealth.completed:
        return Icons.verified_outlined;
    }
  }
}

enum TaskPriority {
  low,
  medium,
  high,
  urgent,
}

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.urgent:
        return 'Urgent';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.low:
        return const Color(0xFF7D9389);
      case TaskPriority.medium:
        return const Color(0xFF4B9E78);
      case TaskPriority.high:
        return const Color(0xFFD99B38);
      case TaskPriority.urgent:
        return const Color(0xFFD65D62);
    }
  }

  int get sortWeight {
    switch (this) {
      case TaskPriority.urgent:
        return 4;
      case TaskPriority.high:
        return 3;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.low:
        return 1;
    }
  }
}

enum ProjectViewType {
  board,
  list,
  timeline,
  milestones,
  risks,
}

extension ProjectViewTypeX on ProjectViewType {
  String get label {
    switch (this) {
      case ProjectViewType.board:
        return 'Board';
      case ProjectViewType.list:
        return 'List';
      case ProjectViewType.timeline:
        return 'Timeline';
      case ProjectViewType.milestones:
        return 'Milestones';
      case ProjectViewType.risks:
        return 'Risks';
    }
  }

  IconData get icon {
    switch (this) {
      case ProjectViewType.board:
        return Icons.view_kanban_outlined;
      case ProjectViewType.list:
        return Icons.format_list_bulleted_rounded;
      case ProjectViewType.timeline:
        return Icons.view_timeline_outlined;
      case ProjectViewType.milestones:
        return Icons.flag_outlined;
      case ProjectViewType.risks:
        return Icons.shield_outlined;
    }
  }
}

enum WorkflowTemplate {
  kanban,
  agileSprint,
  simpleFocus,
  productLaunch,
}

extension WorkflowTemplateX on WorkflowTemplate {
  String get label {
    switch (this) {
      case WorkflowTemplate.kanban:
        return 'Kanban Flow';
      case WorkflowTemplate.agileSprint:
        return 'Agile Sprint';
      case WorkflowTemplate.simpleFocus:
        return 'Simple & Calm';
      case WorkflowTemplate.productLaunch:
        return 'Milestone Launch';
    }
  }

  String get description {
    switch (this) {
      case WorkflowTemplate.kanban:
        return 'Backlog → Ready → In Progress → Done (with WIP limit)';
      case WorkflowTemplate.agileSprint:
        return 'Backlog → Sprint → Building → Review → Shipped';
      case WorkflowTemplate.simpleFocus:
        return 'To Do → Doing → Done (minimal 3-stage flow)';
      case WorkflowTemplate.productLaunch:
        return 'Discovery → Plan → Execute → Verify → Launched';
    }
  }

  List<WorkflowStage> buildStages(String prefix) {
    switch (this) {
      case WorkflowTemplate.kanban:
        return [
          WorkflowStage(
            id: '${prefix}_backlog',
            name: 'Backlog',
            colorValue: 0xFF6B7F75,
          ),
          WorkflowStage(
            id: '${prefix}_ready',
            name: 'Ready',
            colorValue: 0xFF4C8E7A,
            wipLimit: 5,
          ),
          WorkflowStage(
            id: '${prefix}_progress',
            name: 'In Progress',
            colorValue: 0xFF2D7A56,
            wipLimit: 3,
          ),
          WorkflowStage(
            id: '${prefix}_done',
            name: 'Done',
            colorValue: 0xFF3FA374,
            isDoneStage: true,
          ),
        ];
      case WorkflowTemplate.agileSprint:
        return [
          WorkflowStage(
            id: '${prefix}_backlog',
            name: 'Backlog',
            colorValue: 0xFF6B7F75,
          ),
          WorkflowStage(
            id: '${prefix}_sprint',
            name: 'This Sprint',
            colorValue: 0xFF4F88A6,
          ),
          WorkflowStage(
            id: '${prefix}_building',
            name: 'Building',
            colorValue: 0xFF2D7A56,
            wipLimit: 3,
          ),
          WorkflowStage(
            id: '${prefix}_review',
            name: 'In Review',
            colorValue: 0xFFC08234,
            wipLimit: 2,
          ),
          WorkflowStage(
            id: '${prefix}_shipped',
            name: 'Shipped',
            colorValue: 0xFF3FA374,
            isDoneStage: true,
          ),
        ];
      case WorkflowTemplate.simpleFocus:
        return [
          WorkflowStage(
            id: '${prefix}_todo',
            name: 'To Do',
            colorValue: 0xFF6B7F75,
          ),
          WorkflowStage(
            id: '${prefix}_doing',
            name: 'Doing',
            colorValue: 0xFF2D7A56,
            wipLimit: 3,
          ),
          WorkflowStage(
            id: '${prefix}_done',
            name: 'Done',
            colorValue: 0xFF3FA374,
            isDoneStage: true,
          ),
        ];
      case WorkflowTemplate.productLaunch:
        return [
          WorkflowStage(
            id: '${prefix}_discovery',
            name: 'Discovery',
            colorValue: 0xFF6B7F75,
          ),
          WorkflowStage(
            id: '${prefix}_plan',
            name: 'Planning',
            colorValue: 0xFF4F88A6,
          ),
          WorkflowStage(
            id: '${prefix}_execute',
            name: 'Execution',
            colorValue: 0xFF2D7A56,
            wipLimit: 4,
          ),
          WorkflowStage(
            id: '${prefix}_verify',
            name: 'QA & Verify',
            colorValue: 0xFFC08234,
          ),
          WorkflowStage(
            id: '${prefix}_launched',
            name: 'Launched',
            colorValue: 0xFF3FA374,
            isDoneStage: true,
          ),
        ];
    }
  }
}

class WorkflowStage {
  const WorkflowStage({
    required this.id,
    required this.name,
    required this.colorValue,
    this.wipLimit,
    this.isDoneStage = false,
  });

  final String id;
  final String name;
  final int colorValue;
  final int? wipLimit;
  final bool isDoneStage;

  Color get color => Color(colorValue);

  WorkflowStage copyWith({
    String? id,
    String? name,
    int? colorValue,
    int? wipLimit,
    bool clearWipLimit = false,
    bool? isDoneStage,
  }) {
    return WorkflowStage(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      wipLimit: clearWipLimit ? null : (wipLimit ?? this.wipLimit),
      isDoneStage: isDoneStage ?? this.isDoneStage,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'wipLimit': wipLimit,
        'isDoneStage': isDoneStage,
      };

  factory WorkflowStage.fromJson(Map<String, dynamic> json) => WorkflowStage(
        id: json['id'] as String,
        name: json['name'] as String,
        colorValue: json['colorValue'] as int? ?? 0xFF2D7A56,
        wipLimit: json['wipLimit'] as int?,
        isDoneStage: json['isDoneStage'] as bool? ?? false,
      );
}

class ProjectModules {
  const ProjectModules({
    this.enableTimeline = true,
    this.enableMilestones = true,
    this.enableRisks = true,
    this.enableEffort = true,
  });

  final bool enableTimeline;
  final bool enableMilestones;
  final bool enableRisks;
  final bool enableEffort;

  ProjectModules copyWith({
    bool? enableTimeline,
    bool? enableMilestones,
    bool? enableRisks,
    bool? enableEffort,
  }) {
    return ProjectModules(
      enableTimeline: enableTimeline ?? this.enableTimeline,
      enableMilestones: enableMilestones ?? this.enableMilestones,
      enableRisks: enableRisks ?? this.enableRisks,
      enableEffort: enableEffort ?? this.enableEffort,
    );
  }

  Map<String, dynamic> toJson() => {
        'enableTimeline': enableTimeline,
        'enableMilestones': enableMilestones,
        'enableRisks': enableRisks,
        'enableEffort': enableEffort,
      };

  factory ProjectModules.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProjectModules();
    return ProjectModules(
      enableTimeline: json['enableTimeline'] as bool? ?? true,
      enableMilestones: json['enableMilestones'] as bool? ?? true,
      enableRisks: json['enableRisks'] as bool? ?? true,
      enableEffort: json['enableEffort'] as bool? ?? true,
    );
  }
}

class SubTask {
  const SubTask({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  final String id;
  final String title;
  final bool isDone;

  SubTask copyWith({
    String? id,
    String? title,
    bool? isDone,
  }) {
    return SubTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };

  factory SubTask.fromJson(Map<String, dynamic> json) => SubTask(
        id: json['id'] as String,
        title: json['title'] as String,
        isDone: json['isDone'] as bool? ?? false,
      );
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.projectId,
    required this.stageId,
    required this.title,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.startDate,
    this.dueDate,
    this.effortHours,
    this.tags = const [],
    this.assignee = '',
    this.subtasks = const [],
    this.milestoneId,
    this.blockedByTaskId,
    required this.createdAt,
  });

  final String id;
  final String projectId;
  final String stageId;
  final String title;
  final String description;
  final TaskPriority priority;
  final DateTime? startDate;
  final DateTime? dueDate;
  final double? effortHours;
  final List<String> tags;
  final String assignee;
  final List<SubTask> subtasks;
  final String? milestoneId;
  final String? blockedByTaskId;
  final DateTime createdAt;

  int get completedSubtasks => subtasks.where((s) => s.isDone).length;
  bool get hasSubtasks => subtasks.isNotEmpty;

  bool isOverdue(bool isDone) {
    if (isDone || dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return due.isBefore(today);
  }

  bool isDueToday() {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  TaskItem copyWith({
    String? id,
    String? projectId,
    String? stageId,
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? startDate,
    bool clearStartDate = false,
    DateTime? dueDate,
    bool clearDueDate = false,
    double? effortHours,
    bool clearEffort = false,
    List<String>? tags,
    String? assignee,
    List<SubTask>? subtasks,
    String? milestoneId,
    bool clearMilestone = false,
    String? blockedByTaskId,
    bool clearBlockedBy = false,
    DateTime? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      stageId: stageId ?? this.stageId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      effortHours: clearEffort ? null : (effortHours ?? this.effortHours),
      tags: tags ?? this.tags,
      assignee: assignee ?? this.assignee,
      subtasks: subtasks ?? this.subtasks,
      milestoneId: clearMilestone ? null : (milestoneId ?? this.milestoneId),
      blockedByTaskId:
          clearBlockedBy ? null : (blockedByTaskId ?? this.blockedByTaskId),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'stageId': stageId,
        'title': title,
        'description': description,
        'priority': priority.name,
        'startDate': startDate?.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'effortHours': effortHours,
        'tags': tags,
        'assignee': assignee,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
        'milestoneId': milestoneId,
        'blockedByTaskId': blockedByTaskId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        stageId: json['stageId'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        priority: TaskPriority.values.firstWhere(
          (e) => e.name == json['priority'],
          orElse: () => TaskPriority.medium,
        ),
        startDate: json['startDate'] != null
            ? DateTime.tryParse(json['startDate'] as String)
            : null,
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate'] as String)
            : null,
        effortHours: (json['effortHours'] as num?)?.toDouble(),
        tags: (json['tags'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        assignee: json['assignee'] as String? ?? '',
        subtasks: (json['subtasks'] as List<dynamic>?)
                ?.map((e) => SubTask.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        milestoneId: json['milestoneId'] as String?,
        blockedByTaskId: json['blockedByTaskId'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class Milestone {
  const Milestone({
    required this.id,
    required this.projectId,
    required this.title,
    this.description = '',
    required this.targetDate,
    this.isCompleted = false,
  });

  final String id;
  final String projectId;
  final String title;
  final String description;
  final DateTime targetDate;
  final bool isCompleted;

  Milestone copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    DateTime? targetDate,
    bool? isCompleted,
  }) {
    return Milestone(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDate: targetDate ?? this.targetDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'description': description,
        'targetDate': targetDate.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory Milestone.fromJson(Map<String, dynamic> json) => Milestone(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        targetDate: DateTime.tryParse(json['targetDate'] as String? ?? '') ??
            DateTime.now().add(const Duration(days: 14)),
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}

enum RiskSeverity { low, medium, high }

extension RiskSeverityX on RiskSeverity {
  String get label {
    switch (this) {
      case RiskSeverity.low:
        return 'Low';
      case RiskSeverity.medium:
        return 'Medium';
      case RiskSeverity.high:
        return 'High';
    }
  }

  Color get color {
    switch (this) {
      case RiskSeverity.low:
        return const Color(0xFF4B9E78);
      case RiskSeverity.medium:
        return const Color(0xFFD99B38);
      case RiskSeverity.high:
        return const Color(0xFFD65D62);
    }
  }
}

enum RiskStatus { open, mitigated, resolved }

extension RiskStatusX on RiskStatus {
  String get label {
    switch (this) {
      case RiskStatus.open:
        return 'Open';
      case RiskStatus.mitigated:
        return 'Mitigated';
      case RiskStatus.resolved:
        return 'Resolved';
    }
  }
}

class RiskItem {
  const RiskItem({
    required this.id,
    required this.projectId,
    required this.title,
    this.mitigationPlan = '',
    this.severity = RiskSeverity.medium,
    this.status = RiskStatus.open,
    this.owner = '',
    this.isDecision = false,
    required this.createdAt,
  });

  final String id;
  final String projectId;
  final String title;
  final String mitigationPlan;
  final RiskSeverity severity;
  final RiskStatus status;
  final String owner;
  final bool isDecision;
  final DateTime createdAt;

  RiskItem copyWith({
    String? id,
    String? projectId,
    String? title,
    String? mitigationPlan,
    RiskSeverity? severity,
    RiskStatus? status,
    String? owner,
    bool? isDecision,
    DateTime? createdAt,
  }) {
    return RiskItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      mitigationPlan: mitigationPlan ?? this.mitigationPlan,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      owner: owner ?? this.owner,
      isDecision: isDecision ?? this.isDecision,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'mitigationPlan': mitigationPlan,
        'severity': severity.name,
        'status': status.name,
        'owner': owner,
        'isDecision': isDecision,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RiskItem.fromJson(Map<String, dynamic> json) => RiskItem(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        title: json['title'] as String,
        mitigationPlan: json['mitigationPlan'] as String? ?? '',
        severity: RiskSeverity.values.firstWhere(
          (e) => e.name == json['severity'],
          orElse: () => RiskSeverity.medium,
        ),
        status: RiskStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => RiskStatus.open,
        ),
        owner: json['owner'] as String? ?? '',
        isDecision: json['isDecision'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class Project {
  const Project({
    required this.id,
    required this.name,
    this.description = '',
    this.colorValue = 0xFF2D7A56,
    this.iconName = 'forest',
    this.health = ProjectHealth.onTrack,
    this.preferredView = ProjectViewType.board,
    required this.stages,
    this.modules = const ProjectModules(),
    this.isPinned = false,
    this.isArchived = false,
    required this.createdAt,
    this.targetDate,
  });

  final String id;
  final String name;
  final String description;
  final int colorValue;
  final String iconName;
  final ProjectHealth health;
  final ProjectViewType preferredView;
  final List<WorkflowStage> stages;
  final ProjectModules modules;
  final bool isPinned;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime? targetDate;

  Color get color => Color(colorValue);
  IconData get icon => projectIconFromName(iconName);

  WorkflowStage? stageById(String id) {
    for (final s in stages) {
      if (s.id == id) return s;
    }
    return stages.isNotEmpty ? stages.first : null;
  }

  WorkflowStage get doneStage {
    for (final s in stages) {
      if (s.isDoneStage) return s;
    }
    return stages.last;
  }

  bool isStageDone(String stageId) {
    final s = stageById(stageId);
    return s?.isDoneStage ?? false;
  }

  Project copyWith({
    String? id,
    String? name,
    String? description,
    int? colorValue,
    String? iconName,
    ProjectHealth? health,
    ProjectViewType? preferredView,
    List<WorkflowStage>? stages,
    ProjectModules? modules,
    bool? isPinned,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? targetDate,
    bool clearTargetDate = false,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      health: health ?? this.health,
      preferredView: preferredView ?? this.preferredView,
      stages: stages ?? this.stages,
      modules: modules ?? this.modules,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'colorValue': colorValue,
        'iconName': iconName,
        'health': health.name,
        'preferredView': preferredView.name,
        'stages': stages.map((s) => s.toJson()).toList(),
        'modules': modules.toJson(),
        'isPinned': isPinned,
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'targetDate': targetDate?.toIso8601String(),
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        colorValue: json['colorValue'] as int? ?? 0xFF2D7A56,
        iconName: json['iconName'] as String? ?? 'forest',
        health: ProjectHealth.values.firstWhere(
          (e) => e.name == json['health'],
          orElse: () => ProjectHealth.onTrack,
        ),
        preferredView: ProjectViewType.values.firstWhere(
          (e) => e.name == json['preferredView'],
          orElse: () => ProjectViewType.board,
        ),
        stages: (json['stages'] as List<dynamic>?)
                ?.map((e) => WorkflowStage.fromJson(e as Map<String, dynamic>))
                .toList() ??
            WorkflowTemplate.kanban.buildStages(json['id'] as String),
        modules: ProjectModules.fromJson(
          json['modules'] as Map<String, dynamic>?,
        ),
        isPinned: json['isPinned'] as bool? ?? false,
        isArchived: json['isArchived'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        targetDate: json['targetDate'] != null
            ? DateTime.tryParse(json['targetDate'] as String)
            : null,
      );
}

const Map<String, IconData> kProjectIcons = {
  'forest': Icons.park_outlined,
  'rocket': Icons.rocket_launch_outlined,
  'palette': Icons.palette_outlined,
  'code': Icons.code_rounded,
  'compass': Icons.explore_outlined,
  'architecture': Icons.architecture_rounded,
  'layers': Icons.layers_outlined,
  'lightbulb': Icons.lightbulb_outline_rounded,
  'home': Icons.home_work_outlined,
  'campaign': Icons.campaign_outlined,
};

IconData projectIconFromName(String name) {
  return kProjectIcons[name] ?? Icons.park_outlined;
}

String formatShortDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final diff = target.difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  return '${months[date.month - 1]} ${date.day}';
}
