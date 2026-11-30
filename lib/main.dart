import 'package:material_ui/material_ui.dart';
import 'screens/app_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CanopyApp());
}

class CanopyApp extends StatefulWidget {
  const CanopyApp({super.key});

  @override
  State<CanopyApp> createState() => _CanopyAppState();
}

class _CanopyAppState extends State<CanopyApp> {
  final AppState _appState = AppState();

  @override
  void initState() {
    super.initState();
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: ListenableBuilder(
        listenable: _appState,
        builder: (context, _) {
          final theme = AppTheme.build(_appState.themePrefs);
          return MaterialApp(
            title: 'Project Space — Flexible Project Management',
            debugShowCheckedModeBanner: false,
            theme: theme,
            home: _appState.initialized
                ? const AppShell()
                : Scaffold(
                    body: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.park_outlined,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(height: 14),
                          const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
