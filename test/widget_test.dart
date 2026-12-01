import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tide_fold/app.dart';
import 'package:tide_fold/navigation/app_routes.dart';
import 'package:tide_fold/navigation/screen_registry.dart';
import 'package:tide_fold/services/backend_config.dart';
import 'package:tide_fold/services/backend_service.dart';
import 'package:tide_fold/services/payment_gateway_service.dart';
import 'package:tide_fold/state/app_state.dart';
import 'package:tide_fold/widgets/tf_qr_and_map.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    TfInteractiveMap.enableLiveOsmTiles = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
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

  test('Persistence roundtrip, Backend healthCheck, and PayMongo sandbox work', () async {
    final state1 = AppState();
    state1.setDarkMode(true);
    state1.setApplicantReview(status: 'approved');
    state1.updatePricingRates(washFold: 50, express: 85, dryClean: 180, bedding: 240);
    await state1.flushPersistence();

    final state2 = AppState();
    await state2.hydrate();
    expect(state2.isDarkMode, isTrue);
    expect(state2.applicantStatus, 'approved');
    expect(state2.rateWashFoldPerKg, 50);

    final svc = BackendService();
    final health = await svc.healthCheck(const BackendConfig());
    expect(health.ok, isTrue);

    final paySvc = PaymentGatewayService();
    final intent = await paySvc.createPhPaymentIntent(
      orderId: '#TF-4082',
      method: 'gcash',
      amountPhp: 360,
    );
    expect(intent.ok, isTrue);
    expect(intent.qrPayload, contains('360.00'));

    state1.dispose();
    state2.dispose();
    svc.dispose();
    paySvc.dispose();
  });

  testWidgets('Every one of the 42 screens renders cleanly via GoRouter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    state.setProductionRoleGuard(false);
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

  testWidgets('Deep-link /track/TF-4082 & Production Role Guard RBAC work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Shareable deep-link resolves directly to Active Order Tracker
    final trackState = AppState();
    trackState.setProductionRoleGuard(false);
    addTearDown(trackState.dispose);

    await tester.pumpWidget(
      TideFoldApp(initialRoute: '/track/TF-4082', appState: trackState),
    );
    await tester.pumpAndSettle();
    expect(find.text('Order #TF-4082'), findsOneWidget);

    // 2. Production Role Guard redirects Floor Staff away from Owner Revenue
    final rbacState = AppState();
    rbacState.setPortalSessionRole('staff');
    rbacState.setProductionRoleGuard(true);
    addTearDown(rbacState.dispose);

    await tester.pumpWidget(
      TideFoldApp(
        key: const ValueKey('rbac-test'),
        initialRoute: AppRoutes.shopOwnerRevenueOps,
        appState: rbacState,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Downtown Hub · Staff Queue'), findsOneWidget);
    expect(rbacState.showRoleHub, isFalse);
  });

  testWidgets('Dark mode toggle works smoothly', (tester) async {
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
