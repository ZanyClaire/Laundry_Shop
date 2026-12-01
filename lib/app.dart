import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'navigation/app_router.dart';
import 'navigation/app_routes.dart';
import 'state/app_state.dart';
import 'theme/tide_fold_theme.dart';

class TideFoldApp extends StatefulWidget {
  const TideFoldApp({
    super.key,
    this.initialRoute = AppRoutes.homeQuickOrder,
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

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _state = widget.appState ?? AppState();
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
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return MaterialApp.router(
            title: 'Tide & Fold — Laundry Shop',
            debugShowCheckedModeBanner: false,
            theme: TideFoldTheme.light(),
            darkTheme: TideFoldTheme.dark(),
            themeMode: _state.themeMode,
            themeAnimationDuration: const Duration(milliseconds: 300),
            themeAnimationCurve: Curves.easeInOut,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
