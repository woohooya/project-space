import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/project_editor_dialog.dart';
import '../widgets/task_editor_sheet.dart';
import 'focus_screen.dart';
import 'portfolio_screen.dart';
import 'project_workspace_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  Widget _buildActiveScreen(AppState state) {
    switch (state.destination) {
      case TopDestination.portfolio:
        return const PortfolioScreen();
      case TopDestination.focus:
        return const FocusScreen();
      case TopDestination.settings:
        return const SettingsScreen();
      case TopDestination.project:
        final proj = state.activeProject ??
            (state.activeProjects.isNotEmpty
                ? state.activeProjects.first
                : null);
        if (proj == null) return const PortfolioScreen();
        return ProjectWorkspaceScreen(
          key: ValueKey(proj.id),
          project: proj,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;

    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: _buildActiveScreen(state),
    );

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            _DesktopSidebar(expanded: state.sidebarExpanded),
            Expanded(child: body),
          ],
        ),
      );
    }

    // Mobile & Tablet layout
    final bottomIndex = switch (state.destination) {
      TopDestination.portfolio => 0,
      TopDestination.focus => 1,
      TopDestination.project => 2,
      TopDestination.settings => 3,
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: Border(bottom: BorderSide(color: c.border)),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/project_space_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Project Space',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'New Project',
            icon: const Icon(Icons.create_new_folder_outlined, size: 21),
            onPressed: () => showProjectEditorDialog(context),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: c.surface,
        child: const SafeArea(
          child: _SidebarContent(expanded: true, closeDrawerOnTap: true),
        ),
      ),
      body: body,
      floatingActionButton: state.destination == TopDestination.settings
          ? null
          : FloatingActionButton(
              backgroundColor: c.accent,
              foregroundColor: c.onAccent,
              elevation: 2,
              onPressed: () => showTaskEditorSheet(
                context,
                initialProjectId: state.destination == TopDestination.project
                    ? state.activeProjectId
                    : null,
              ),
              child: const Icon(Icons.add_rounded),
            ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: c.surface,
        indicatorColor: c.accentSoft,
        selectedIndex: bottomIndex,
        onDestinationSelected: (idx) {
          switch (idx) {
            case 0:
              state.selectDestination(TopDestination.portfolio);
            case 1:
              state.selectDestination(TopDestination.focus);
            case 2:
              if (state.activeProject != null) {
                state.selectDestination(TopDestination.project);
              } else if (state.activeProjects.isNotEmpty) {
                state.openProject(state.activeProjects.first.id);
              } else {
                state.selectDestination(TopDestination.portfolio);
              }
            case 3:
              state.selectDestination(TopDestination.settings);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.center_focus_weak_rounded),
            selectedIcon: Icon(Icons.center_focus_strong_rounded),
            label: 'Focus',
          ),
          NavigationDestination(
            icon: Icon(Icons.view_kanban_outlined),
            selectedIcon: Icon(Icons.view_kanban_rounded),
            label: 'Workspace',
          ),
          NavigationDestination(
            icon: Icon(Icons.palette_outlined),
            selectedIcon: Icon(Icons.palette_rounded),
            label: 'Customize',
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final c = CanopyColors.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      width: expanded ? 256 : 74,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.border)),
      ),
      child: _SidebarContent(expanded: expanded),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({
    required this.expanded,
    this.closeDrawerOnTap = false,
  });

  final bool expanded;
  final bool closeDrawerOnTap;

  void _maybeCloseDrawer(BuildContext context) {
    if (closeDrawerOnTap) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final c = CanopyColors.of(context);
    final activeProjects = state.activeProjects;

    return Column(
      children: [
        // Brand & collapse toggle
        Padding(
          padding: EdgeInsets.fromLTRB(
            expanded ? 18 : 14,
            18,
            expanded ? 12 : 14,
            14,
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset(
                  'assets/images/project_space_icon.png',
                  width: 38,
                  height: 38,
                  fit: BoxFit.cover,
                ),
              ),
              if (expanded) ...[
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Project Space',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          letterSpacing: -0.3,
                          fontWeight: FontWeight.w700,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!closeDrawerOnTap)
                  IconButton(
                    tooltip: 'Collapse sidebar',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.chevron_left_rounded,
                        size: 20, color: c.textMuted),
                    onPressed: state.toggleSidebar,
                  ),
              ],
            ],
          ),
        ),
        if (!expanded && !closeDrawerOnTap)
          IconButton(
            tooltip: 'Expand sidebar',
            icon: Icon(Icons.chevron_right_rounded,
                size: 20, color: c.textMuted),
            onPressed: state.toggleSidebar,
          ),

        const SizedBox(height: 6),

        // Primary Nav
        _NavTile(
          icon: Icons.grid_view_outlined,
          activeIcon: Icons.grid_view_rounded,
          label: 'Portfolio',
          expanded: expanded,
          selected: state.destination == TopDestination.portfolio,
          onTap: () {
            state.selectDestination(TopDestination.portfolio);
            _maybeCloseDrawer(context);
          },
        ),
        _NavTile(
          icon: Icons.center_focus_weak_rounded,
          activeIcon: Icons.center_focus_strong_rounded,
          label: 'My Focus',
          badge: state.totalDueTodayTasks + state.totalOverdueTasks > 0
              ? '${state.totalDueTodayTasks + state.totalOverdueTasks}'
              : null,
          expanded: expanded,
          selected: state.destination == TopDestination.focus,
          onTap: () {
            state.selectDestination(TopDestination.focus);
            _maybeCloseDrawer(context);
          },
        ),

        const SizedBox(height: 18),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 10, 6),
            child: Row(
              children: [
                Text(
                  'PROJECTS',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'New project',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.add_rounded, size: 18, color: c.textMuted),
                  onPressed: () {
                    _maybeCloseDrawer(context);
                    showProjectEditorDialog(context);
                  },
                ),
              ],
            ),
          )
        else
          const Divider(indent: 16, endIndent: 16),

        // Projects list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: activeProjects.length,
            itemBuilder: (context, idx) {
              final p = activeProjects[idx];
              final selected = state.destination == TopDestination.project &&
                  state.activeProjectId == p.id;
              return _ProjectNavTile(
                name: p.name,
                color: p.color,
                icon: p.icon,
                expanded: expanded,
                selected: selected,
                onTap: () {
                  state.openProject(p.id);
                  _maybeCloseDrawer(context);
                },
              );
            },
          ),
        ),

        const Divider(),
        const SizedBox(height: 8),
        _NavTile(
          icon: Icons.palette_outlined,
          activeIcon: Icons.palette_rounded,
          label: 'Customize & Theme',
          expanded: expanded,
          selected: state.destination == TopDestination.settings,
          onTap: () {
            state.selectDestination(TopDestination.settings);
            _maybeCloseDrawer(context);
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.expanded,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool expanded;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = CanopyColors.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 10, vertical: 2),
      child: Tooltip(
        message: expanded ? '' : label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? 12 : 0,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: selected ? c.accentSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              mainAxisAlignment:
                  expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? activeIcon : icon,
                  size: 20,
                  color: selected ? c.accentBright : c.textSecondary,
                ),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? c.textPrimary : c.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.accent.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.accentBright,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectNavTile extends StatelessWidget {
  const _ProjectNavTile({
    required this.name,
    required this.color,
    required this.icon,
    required this.expanded,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final IconData icon;
  final bool expanded;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CanopyColors.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 10, vertical: 2),
      child: Tooltip(
        message: expanded ? '' : name,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? 12 : 0,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: selected ? c.accentSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              mainAxisAlignment:
                  expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 14, color: color),
                ),
                if (expanded) ...[
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? c.textPrimary : c.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
