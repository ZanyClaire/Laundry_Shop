import 'package:material_ui/material_ui.dart';
import 'navigation/app_routes.dart';
import 'navigation/screen_registry.dart';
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
  late final Map<String, WidgetBuilder> _routes;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _state = widget.appState ?? AppState();
    if (_ownsState) {
      _state.hydrate();
    }
    _routes = buildScreenRoutes();
  }

  @override
  void dispose() {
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
          return MaterialApp(
            title: 'Tide & Fold — Laundry Shop',
            debugShowCheckedModeBanner: false,
            theme: TideFoldTheme.light(),
            darkTheme: TideFoldTheme.dark(),
            themeMode: _state.themeMode,
            themeAnimationDuration: const Duration(milliseconds: 300),
            themeAnimationCurve: Curves.easeInOut,
            initialRoute: widget.initialRoute,
            routes: _routes,
            onUnknownRoute: (settings) => MaterialPageRoute(
              builder: (_) => _routes[AppRoutes.homeQuickOrder]!(context),
            ),
          );
        },
      ),
    );
  }
}
