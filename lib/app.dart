import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'navigation/app_router.dart';
import 'state/app_state.dart';
import 'theme/tide_fold_theme.dart';

class TideFoldApp extends StatefulWidget {
  const TideFoldApp({
    super.key,
    this.initialRoute = '/',
    this.appState,
  });

  final String initialRoute;
  final AppState? appState;

  @override
  State<TideFoldApp> createState() => _TideFoldAppState();
}

class _TideFoldAppState extends State<TideFoldApp> {
  late final AppState _state;
  late final bool _ownsState;
  late final GoRouter _router;
  late final ThemeData _lightTheme;
  late final ThemeData _darkTheme;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _state = widget.appState ?? AppState();
    _lightTheme = TideFoldTheme.light();
    _darkTheme = TideFoldTheme.dark();
    if (_ownsState) {
      _state.hydrate();
    }
    _router = createAppRouter(
      state: _state,
      initialLocation: widget.initialRoute,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    if (_ownsState) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          return MaterialApp.router(
            title: 'Tide & Fold — Smart Laundry Platform',
            debugShowCheckedModeBanner: false,
            theme: _lightTheme,
            darkTheme: _darkTheme,
            themeMode: _state.themeMode,
            themeAnimationDuration: const Duration(milliseconds: 240),
            themeAnimationCurve: Curves.easeInOut,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
