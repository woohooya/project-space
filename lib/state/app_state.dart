import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/project_models.dart';
import '../models/theme_preferences.dart';
import 'sample_data.dart';

enum TopDestination {
  portfolio,
  focus,
  project,
  settings,
}

class AppState extends ChangeNotifier {
  static const _storageKey = 'canopy_pm_workspace_v1';

  bool _initialized = false;
  ThemePreferences _themePrefs = const ThemePreferences();
  List<Project> _projects = [];
  List<TaskItem> _tasks = [];
  List<Milestone> _milestones = [];
  List<RiskItem> _risks = [];

  TopDestination _destination = TopDestination.portfolio;
  String? _activeProjectId;
  bool _sidebarExpanded = true;
  int _idCounter = 100;

  bool get initialized => _initialized;
  ThemePreferences get themePrefs => _themePrefs;
  List<Project> get projects => List.unmodifiable(_projects);
  List<Project> get activeProjects =>
      _projects.where((p) => !p.isArchived).toList();
  List<Project> get archivedProjects =>
      _projects.where((p) => p.isArchived).toList();
  List<TaskItem> get tasks => List.unmodifiable(_tasks);
  List<Milestone> get milestones => List.unmodifiable(_milestones);
  List<RiskItem> get risks => List.unmodifiable(_risks);

  TopDestination get destination => _destination;
  String? get activeProjectId => _activeProjectId;
  bool get sidebarExpanded => _sidebarExpanded;

  Project? get activeProject {
    if (_activeProjectId == null) return null;
    for (final p in _projects) {
      if (p.id == _activeProjectId) return p;
    }
    return null;
  }

  String generateId(String prefix) {
    _idCounter++;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _loadFromMap(data);
      } else {
        _loadSampleData();
      }
    } catch (_) {
      _loadSampleData();
    }
    _initialized = true;
    notifyListeners();
  }

  void _loadSampleData() {
    final sample = SampleWorkspaceData.generate();
    _projects = List.of(sample.projects);
    _tasks = List.of(sample.tasks);
    _milestones = List.of(sample.milestones);
    _risks = List.of(sample.risks);
    if (_projects.isNotEmpty) {
      _activeProjectId = _projects.first.id;
    }
  }

  void _loadFromMap(Map<String, dynamic> data) {
    _themePrefs = ThemePreferences.fromJson(
      data['themePrefs'] as Map<String, dynamic>?,
    );
    _projects = (data['projects'] as List<dynamic>? ?? [])
        .map((e) => Project.fromJson(e as Map<String, dynamic>))
        .toList();
    _tasks = (data['tasks'] as List<dynamic>? ?? [])
        .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
        .toList();
    _milestones = (data['milestones'] as List<dynamic>? ?? [])
        .map((e) => Milestone.fromJson(e as Map<String, dynamic>))
        .toList();
    _risks = (data['risks'] as List<dynamic>? ?? [])
        .map((e) => RiskItem.fromJson(e as Map<String, dynamic>))
        .toList();
    if (_projects.isNotEmpty) {
      _activeProjectId = _projects.first.id;
    }
  }

  Map<String, dynamic> toBackupMap() => {
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'themePrefs': _themePrefs.toJson(),
        'projects': _projects.map((p) => p.toJson()).toList(),
        'tasks': _tasks.map((t) => t.toJson()).toList(),
        'milestones': _milestones.map((m) => m.toJson()).toList(),
        'risks': _risks.map((r) => r.toJson()).toList(),
      };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toBackupMap());

  String? importJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return 'Invalid JSON format: expected an object.';
      }
      _loadFromMap(decoded);
      _destination = TopDestination.portfolio;
      _saveAndNotify();
      return null;
    } catch (e) {
      return 'Could not parse JSON backup: $e';
    }
  }

  Future<void> _saveAndNotify() async {
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(toBackupMap()));
    } catch (_) {
      // Ignore storage failures on restricted platforms
    }
  }

  // Navigation
  void selectDestination(TopDestination dest) {
    _destination = dest;
    notifyListeners();
  }

  void openProject(String projectId) {
    _activeProjectId = projectId;
    _destination = TopDestination.project;
    notifyListeners();
  }

  void toggleSidebar() {
    _sidebarExpanded = !_sidebarExpanded;
    notifyListeners();
  }

  // Theme & Workspace Preferences
  void updateThemePrefs(ThemePreferences prefs) {
    _themePrefs = prefs;
    _saveAndNotify();
  }

  void resetToSampleWorkspace() {
    _loadSampleData();
    _destination = TopDestination.portfolio;
    _saveAndNotify();
  }

  void startBlankWorkspace() {
    _projects = [];
    _tasks = [];
    _milestones = [];
    _risks = [];
    _activeProjectId = null;
    _destination = TopDestination.portfolio;
    _saveAndNotify();
  }

  // Project Queries
  Project? projectById(String id) {
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<TaskItem> tasksForProject(String projectId) =>
      _tasks.where((t) => t.projectId == projectId).toList();

  List<TaskItem> tasksForStage(String projectId, String stageId) => _tasks
      .where((t) => t.projectId == projectId && t.stageId == stageId)
      .toList();

  List<Milestone> milestonesForProject(String projectId) {
    final list = _milestones.where((m) => m.projectId == projectId).toList();
    list.sort((a, b) => a.targetDate.compareTo(b.targetDate));
    return list;
  }

  List<RiskItem> risksForProject(String projectId) {
    final list = _risks.where((r) => r.projectId == projectId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  bool isTaskDone(TaskItem task) {
    final project = projectById(task.projectId);
    if (project == null) return false;
    return project.isStageDone(task.stageId);
  }

  double projectProgress(String projectId) {
    final list = tasksForProject(projectId);
    if (list.isEmpty) return 0.0;
    final doneCount = list.where(isTaskDone).length;
    return doneCount / list.length;
  }

  int projectOverdueCount(String projectId) {
    return tasksForProject(projectId)
        .where((t) => t.isOverdue(isTaskDone(t)))
        .length;
  }

  int get totalOpenTasks => _tasks.where((t) => !isTaskDone(t)).length;

  int get totalOverdueTasks =>
      _tasks.where((t) => t.isOverdue(isTaskDone(t))).length;

  int get totalDueTodayTasks =>
      _tasks.where((t) => !isTaskDone(t) && t.isDueToday()).length;

  // Project CRUD
  void addProject(Project project) {
    _projects.add(project);
    _activeProjectId = project.id;
    _saveAndNotify();
  }

  void updateProject(Project updated) {
    final idx = _projects.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    _projects[idx] = updated;
    // Remap orphaned task stages to first stage if a stage was deleted
    final validStageIds = updated.stages.map((s) => s.id).toSet();
    if (validStageIds.isNotEmpty) {
      final fallback = updated.stages.first.id;
      for (var i = 0; i < _tasks.length; i++) {
        if (_tasks[i].projectId == updated.id &&
            !validStageIds.contains(_tasks[i].stageId)) {
          _tasks[i] = _tasks[i].copyWith(stageId: fallback);
        }
      }
    }
    _saveAndNotify();
  }

  void toggleProjectPin(String projectId) {
    final p = projectById(projectId);
    if (p == null) return;
    updateProject(p.copyWith(isPinned: !p.isPinned));
  }

  void toggleProjectArchive(String projectId) {
    final p = projectById(projectId);
    if (p == null) return;
    updateProject(p.copyWith(isArchived: !p.isArchived));
    if (_activeProjectId == projectId && !p.isArchived) {
      _destination = TopDestination.portfolio;
    }
  }

  void deleteProject(String projectId) {
    _projects.removeWhere((p) => p.id == projectId);
    _tasks.removeWhere((t) => t.projectId == projectId);
    _milestones.removeWhere((m) => m.projectId == projectId);
    _risks.removeWhere((r) => r.projectId == projectId);
    if (_activeProjectId == projectId) {
      _activeProjectId = _projects.isNotEmpty ? _projects.first.id : null;
      _destination = TopDestination.portfolio;
    }
    _saveAndNotify();
  }

  // Task CRUD
  void addTask(TaskItem task) {
    _tasks.insert(0, task);
    _saveAndNotify();
  }

  void updateTask(TaskItem updated) {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    _saveAndNotify();
  }

  void deleteTask(String taskId) {
    _tasks.removeWhere((t) => t.id == taskId);
    _saveAndNotify();
  }

  void moveTaskToStage(String taskId, String newStageId) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    if (_tasks[idx].stageId == newStageId) return;
    _tasks[idx] = _tasks[idx].copyWith(stageId: newStageId);
    _saveAndNotify();
  }

  void toggleTaskCompletion(String taskId) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _tasks[idx];
    final project = projectById(task.projectId);
    if (project == null || project.stages.isEmpty) return;

    final currentlyDone = project.isStageDone(task.stageId);
    final targetStageId = currentlyDone
        ? project.stages.first.id
        : project.doneStage.id;
    _tasks[idx] = task.copyWith(stageId: targetStageId);
    _saveAndNotify();
  }

  void toggleSubtask(String taskId, String subtaskId) {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final task = _tasks[idx];
    final updatedSubtasks = task.subtasks.map((s) {
      if (s.id == subtaskId) return s.copyWith(isDone: !s.isDone);
      return s;
    }).toList();
    _tasks[idx] = task.copyWith(subtasks: updatedSubtasks);
    _saveAndNotify();
  }

  // Milestone CRUD
  void addMilestone(Milestone milestone) {
    _milestones.add(milestone);
    _saveAndNotify();
  }

  void updateMilestone(Milestone updated) {
    final idx = _milestones.indexWhere((m) => m.id == updated.id);
    if (idx == -1) return;
    _milestones[idx] = updated;
    _saveAndNotify();
  }

  void deleteMilestone(String milestoneId) {
    _milestones.removeWhere((m) => m.id == milestoneId);
    for (var i = 0; i < _tasks.length; i++) {
      if (_tasks[i].milestoneId == milestoneId) {
        _tasks[i] = _tasks[i].copyWith(clearMilestone: true);
      }
    }
    _saveAndNotify();
  }

  // Risk / Decision CRUD
  void addRisk(RiskItem risk) {
    _risks.insert(0, risk);
    _saveAndNotify();
  }

  void updateRisk(RiskItem updated) {
    final idx = _risks.indexWhere((r) => r.id == updated.id);
    if (idx == -1) return;
    _risks[idx] = updated;
    _saveAndNotify();
  }

  void deleteRisk(String riskId) {
    _risks.removeWhere((r) => r.id == riskId);
    _saveAndNotify();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
