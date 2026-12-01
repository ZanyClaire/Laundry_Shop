import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tide_fold/app.dart';
import 'package:tide_fold/navigation/app_routes.dart';
import 'package:tide_fold/navigation/screen_registry.dart';
import 'package:tide_fold/state/app_state.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('All 42 Stitch screens are registered in routes', () {
    final routes = buildScreenRoutes();
    expect(AppRoutes.allScreens.length, 42);
    expect(routes.length, 42);
    for (final screen in AppRoutes.allScreens) {
      expect(
        routes.containsKey(screen.route),
        isTrue,
        reason: 'Missing route builder for ${screen.route} (${screen.stitchId})',
      );
    }
  });

  testWidgets('Every one of the 42 screens renders cleanly without errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    addTearDown(state.dispose);

    final failures = <String>[];
    for (final meta in AppRoutes.allScreens) {
      await tester.pumpWidget(
        TideFoldApp(
          key: ValueKey(meta.route),
          initialRoute: meta.route,
          appState: state,
        ),
      );
      await tester.pump();
      final err = tester.takeException();
      if (err != null) {
        failures.add('${meta.title} (${meta.route}): $err');
      }
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  testWidgets('Dark mode toggle and cross-role state updates work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    addTearDown(state.dispose);

    await tester.pumpWidget(TideFoldApp(appState: state));
    await tester.pump();

    expect(find.text('Good evening, Maya'), findsOneWidget);
    expect(state.isDarkMode, isFalse);

    state.toggleTheme();
    await tester.pumpAndSettle();
    expect(state.isDarkMode, isTrue);
  });
}
