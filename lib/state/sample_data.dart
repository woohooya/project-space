import '../models/project_models.dart';

class SampleWorkspaceData {
  const SampleWorkspaceData({
    required this.projects,
    required this.tasks,
    required this.milestones,
    required this.risks,
  });

  final List<Project> projects;
  final List<TaskItem> tasks;
  final List<Milestone> milestones;
  final List<RiskItem> risks;

  static SampleWorkspaceData generate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final p1Stages = WorkflowTemplate.agileSprint.buildStages('p1');
    final p2Stages = WorkflowTemplate.productLaunch.buildStages('p2');
    final p3Stages = WorkflowTemplate.simpleFocus.buildStages('p3');

    final projects = [
      Project(
        id: 'proj_verdant',
        name: 'Verdant Mobile v2',
        description:
            'Cross-platform companion app redesign with offline sync and dark-mode ergonomics.',
        colorValue: 0xFF2D7A56,
        iconName: 'rocket',
        health: ProjectHealth.onTrack,
        preferredView: ProjectViewType.board,
        stages: p1Stages,
        isPinned: true,
        createdAt: today.subtract(const Duration(days: 20)),
        targetDate: today.add(const Duration(days: 28)),
      ),
      Project(
        id: 'proj_brand',
        name: 'Q4 Brand & Web Refresh',
        description:
            'Updated visual identity, landing pages, and customer onboarding guide.',
        colorValue: 0xFF267D84,
        iconName: 'palette',
        health: ProjectHealth.atRisk,
        preferredView: ProjectViewType.list,
        stages: p2Stages,
        isPinned: true,
        createdAt: today.subtract(const Duration(days: 14)),
        targetDate: today.add(const Duration(days: 18)),
      ),
      Project(
        id: 'proj_studio',
        name: 'Workspace & Automation',
        description:
            'Personal productivity workflows, CI pipelines, and documentation cleanup.',
        colorValue: 0xFF4B8B68,
        iconName: 'forest',
        health: ProjectHealth.onTrack,
        preferredView: ProjectViewType.board,
        stages: p3Stages,
        modules: const ProjectModules(
          enableTimeline: true,
          enableMilestones: true,
          enableRisks: false,
          enableEffort: false,
        ),
        createdAt: today.subtract(const Duration(days: 7)),
        targetDate: today.add(const Duration(days: 40)),
      ),
    ];

    final milestones = [
      Milestone(
        id: 'ms_1',
        projectId: 'proj_verdant',
        title: 'Design System & Theme Engine Ready',
        description:
            'Finalize dark theme tokens, custom color support, and responsive grid.',
        targetDate: today.add(const Duration(days: 5)),
        isCompleted: true,
      ),
      Milestone(
        id: 'ms_2',
        projectId: 'proj_verdant',
        title: 'Closed Beta Release',
        description: 'Ship TestFlight, Android internal track, and web preview.',
        targetDate: today.add(const Duration(days: 16)),
      ),
      Milestone(
        id: 'ms_3',
        projectId: 'proj_verdant',
        title: 'Public v2 Launch',
        description: 'Full rollout with migration guide and telemetry checks.',
        targetDate: today.add(const Duration(days: 28)),
      ),
      Milestone(
        id: 'ms_4',
        projectId: 'proj_brand',
        title: 'Brand Guidelines Sign-Off',
        description: 'Approve typography, photography direction, and palette.',
        targetDate: today.add(const Duration(days: 4)),
      ),
      Milestone(
        id: 'ms_5',
        projectId: 'proj_brand',
        title: 'Marketing Site Live',
        description: 'Deploy updated homepage and interactive case studies.',
        targetDate: today.add(const Duration(days: 18)),
      ),
      Milestone(
        id: 'ms_6',
        projectId: 'proj_studio',
        title: 'Zero-Touch Release Pipeline',
        description: 'Automate cross-platform builds for Linux, Windows, and Web.',
        targetDate: today.add(const Duration(days: 21)),
      ),
    ];

    final tasks = [
      // Project 1: Verdant Mobile v2
      TaskItem(
        id: 't_1',
        projectId: 'proj_verdant',
        stageId: p1Stages[2].id, // Building
        title: 'Implement offline-first local state sync',
        description:
            'Persist tasks and workflow stages reliably across mobile, desktop, and web.',
        priority: TaskPriority.high,
        startDate: today.subtract(const Duration(days: 2)),
        dueDate: today.add(const Duration(days: 2)),
        effortHours: 6,
        tags: const ['Core', 'Architecture'],
        assignee: 'Alex',
        milestoneId: 'ms_2',
        subtasks: const [
          SubTask(id: 'st_1', title: 'Define JSON schema for projects', isDone: true),
          SubTask(id: 'st_2', title: 'Add debounced local save', isDone: true),
          SubTask(id: 'st_3', title: 'Add JSON export/import backup', isDone: false),
        ],
        createdAt: today.subtract(const Duration(days: 6)),
      ),
      TaskItem(
        id: 't_2',
        projectId: 'proj_verdant',
        stageId: p1Stages[2].id, // Building
        title: 'Refine adaptive tablet & desktop sidebar',
        description:
            'Ensure smooth collapsible navigation without crowding main canvas.',
        priority: TaskPriority.medium,
        startDate: today.subtract(const Duration(days: 1)),
        dueDate: today,
        effortHours: 4,
        tags: const ['UI/UX', 'Responsive'],
        assignee: 'Maya',
        milestoneId: 'ms_2',
        subtasks: const [
          SubTask(id: 'st_4', title: 'Desktop collapsible rail', isDone: true),
          SubTask(id: 'st_5', title: 'Mobile bottom navigation', isDone: false),
        ],
        createdAt: today.subtract(const Duration(days: 5)),
      ),
      TaskItem(
        id: 't_3',
        projectId: 'proj_verdant',
        stageId: p1Stages[3].id, // In Review
        title: 'Custom color accent & theme studio',
        description:
            'Allow users to pick dark green presets or any custom accent color.',
        priority: TaskPriority.high,
        startDate: today.subtract(const Duration(days: 4)),
        dueDate: today.add(const Duration(days: 1)),
        effortHours: 5,
        tags: const ['Design'],
        assignee: 'Maya',
        milestoneId: 'ms_1',
        createdAt: today.subtract(const Duration(days: 8)),
      ),
      TaskItem(
        id: 't_4',
        projectId: 'proj_verdant',
        stageId: p1Stages[1].id, // This Sprint
        title: 'Prepare beta tester onboarding checklist',
        description:
            'Write short feedback survey and setup instructions for 20 early testers.',
        priority: TaskPriority.medium,
        startDate: today.add(const Duration(days: 2)),
        dueDate: today.add(const Duration(days: 7)),
        effortHours: 2.5,
        tags: const ['Launch'],
        assignee: 'Jordan',
        milestoneId: 'ms_2',
        createdAt: today.subtract(const Duration(days: 3)),
      ),
      TaskItem(
        id: 't_5',
        projectId: 'proj_verdant',
        stageId: p1Stages[0].id, // Backlog
        title: 'Keyboard shortcuts for quick task capture',
        description: 'Support N to create task and / to filter across views.',
        priority: TaskPriority.low,
        dueDate: today.add(const Duration(days: 14)),
        effortHours: 3,
        tags: const ['Desktop', 'Polish'],
        milestoneId: 'ms_3',
        createdAt: today.subtract(const Duration(days: 2)),
      ),
      TaskItem(
        id: 't_6',
        projectId: 'proj_verdant',
        stageId: p1Stages[4].id, // Shipped
        title: 'Establish typography scale & airy spacing tokens',
        description:
            'Create calm, uncluttered spacing presets (Airy, Balanced, Compact).',
        priority: TaskPriority.medium,
        startDate: today.subtract(const Duration(days: 10)),
        dueDate: today.subtract(const Duration(days: 3)),
        effortHours: 3,
        tags: const ['Design'],
        assignee: 'Maya',
        milestoneId: 'ms_1',
        createdAt: today.subtract(const Duration(days: 12)),
      ),

      // Project 2: Q4 Brand & Web Refresh
      TaskItem(
        id: 't_7',
        projectId: 'proj_brand',
        stageId: p2Stages[2].id, // Execution
        title: 'Finalize hero messaging & value propositions',
        description:
            'Keep copy clear, concise, and aligned with the approachable product tone.',
        priority: TaskPriority.urgent,
        startDate: today.subtract(const Duration(days: 3)),
        dueDate: today.subtract(const Duration(days: 1)), // Overdue!
        effortHours: 4,
        tags: const ['Copy', 'Web'],
        assignee: 'Sam',
        milestoneId: 'ms_4',
        createdAt: today.subtract(const Duration(days: 9)),
      ),
      TaskItem(
        id: 't_8',
        projectId: 'proj_brand',
        stageId: p2Stages[1].id, // Planning
        title: 'Audit current customer case studies',
        description:
            'Select 3 strong stories highlighting multi-project visibility.',
        priority: TaskPriority.medium,
        startDate: today,
        dueDate: today.add(const Duration(days: 5)),
        effortHours: 3,
        tags: const ['Content'],
        assignee: 'Jordan',
        milestoneId: 'ms_5',
        createdAt: today.subtract(const Duration(days: 4)),
      ),
      TaskItem(
        id: 't_9',
        projectId: 'proj_brand',
        stageId: p2Stages[3].id, // QA & Verify
        title: 'Accessibility contrast check on dark surfaces',
        description:
            'Verify WCAG AA contrast across all accent presets and status chips.',
        priority: TaskPriority.high,
        startDate: today.subtract(const Duration(days: 2)),
        dueDate: today.add(const Duration(days: 2)),
        effortHours: 2,
        tags: const ['A11y', 'Design'],
        assignee: 'Maya',
        milestoneId: 'ms_4',
        createdAt: today.subtract(const Duration(days: 6)),
      ),
      TaskItem(
        id: 't_10',
        projectId: 'proj_brand',
        stageId: p2Stages[4].id, // Launched
        title: 'Approve icon library & illustration moodboard',
        priority: TaskPriority.low,
        dueDate: today.subtract(const Duration(days: 4)),
        tags: const ['Brand'],
        milestoneId: 'ms_4',
        createdAt: today.subtract(const Duration(days: 11)),
      ),

      // Project 3: Workspace & Automation
      TaskItem(
        id: 't_11',
        projectId: 'proj_studio',
        stageId: p3Stages[1].id, // Doing
        title: 'Configure GitHub Actions multi-platform matrix',
        description:
            'Build and test Flutter targets for Web, Linux, Windows, Android, and iOS.',
        priority: TaskPriority.medium,
        startDate: today.subtract(const Duration(days: 1)),
        dueDate: today.add(const Duration(days: 4)),
        tags: const ['DevOps'],
        milestoneId: 'ms_6',
        subtasks: const [
          SubTask(id: 'st_6', title: 'Add flutter analyze step', isDone: true),
          SubTask(id: 'st_7', title: 'Add web release artifact job', isDone: false),
        ],
        createdAt: today.subtract(const Duration(days: 5)),
      ),
      TaskItem(
        id: 't_12',
        projectId: 'proj_studio',
        stageId: p3Stages[0].id, // To Do
        title: 'Document weekly project review ritual',
        description:
            'Create a 15-minute Friday review checklist for clearing stale tasks.',
        priority: TaskPriority.low,
        dueDate: today.add(const Duration(days: 9)),
        tags: const ['Process'],
        createdAt: today.subtract(const Duration(days: 2)),
      ),
      TaskItem(
        id: 't_13',
        projectId: 'proj_studio',
        stageId: p3Stages[2].id, // Done
        title: 'Archive completed Q3 planning notes',
        priority: TaskPriority.low,
        dueDate: today.subtract(const Duration(days: 2)),
        tags: const ['Admin'],
        createdAt: today.subtract(const Duration(days: 7)),
      ),
    ];

    final risks = [
      RiskItem(
        id: 'r_1',
        projectId: 'proj_verdant',
        title: 'Web storage quota limits for very large workspaces',
        mitigationPlan:
            'Provide one-click JSON export/import and keep task attachments external.',
        severity: RiskSeverity.medium,
        status: RiskStatus.mitigated,
        owner: 'Alex',
        createdAt: today.subtract(const Duration(days: 7)),
      ),
      RiskItem(
        id: 'r_2',
        projectId: 'proj_verdant',
        title: 'Decision: Default to Airy density with progressive disclosure',
        mitigationPlan:
            'Users can switch to Balanced or Compact and toggle card metadata in Settings.',
        severity: RiskSeverity.low,
        status: RiskStatus.resolved,
        owner: 'Maya',
        isDecision: true,
        createdAt: today.subtract(const Duration(days: 10)),
      ),
      RiskItem(
        id: 'r_3',
        projectId: 'proj_brand',
        title: 'Copy approval delay could compress web QA window',
        mitigationPlan:
            'Build page layout with provisional copy and schedule a 48-hour final review.',
        severity: RiskSeverity.high,
        status: RiskStatus.open,
        owner: 'Sam',
        createdAt: today.subtract(const Duration(days: 3)),
      ),
    ];

    return SampleWorkspaceData(
      projects: projects,
      tasks: tasks,
      milestones: milestones,
      risks: risks,
    );
  }
}
