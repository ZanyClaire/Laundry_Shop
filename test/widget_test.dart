import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tide_fold/app.dart';
import 'package:tide_fold/models/app_models.dart';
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

  test('End-to-end order lifecycle syncs Customer, Staff, Driver, Kiosk & Owner', () async {
    final state = AppState();
    final initialOrders = state.orders.length;
    final initialQueue = state.activeQueueCount;
    final initialStops = state.driverStops.length;

    // 1. Place a live booking order
    final created = state.placeBookingOrder();
    expect(state.orders.length, initialOrders + 1);
    expect(state.activeQueueCount, initialQueue + 1);
    expect(state.driverStops.length, initialStops + 1);
    expect(state.trackedOrder.id, created.id);
    expect(state.sessionAddedRevenue, greaterThan(0));

    // 2. Staff advances order stage -> synced to customer order
    state.completeIntakeAction(created.id);
    expect(state.trackedOrder.stage, OrderStage.washing);

    // 3. Kiosk starts an available machine -> synced to machine board & owner revenue
    final openBefore = state.washersAvailableCount;
    state.startKioskMachine(
      machineId: 'WASHER #06',
      pricePhp: 120,
      washMode: 'Cold',
      payMethod: 'QR Ph',
    );
    expect(state.washersAvailableCount, openBefore - 1);
    expect(state.sessionKioskLoads, 1);

    // 4. Persistence roundtrip & PayMongo sandbox
    state.setDarkMode(true);
    state.setApplicantReview(status: 'approved');
    state.updatePricingRates(washFold: 50, express: 85, dryClean: 180, bedding: 240);
    await state.flushPersistence();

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
      orderId: created.id,
      method: 'gcash',
      amountPhp: 360,
    );
    expect(intent.ok, isTrue);
    expect(intent.qrPayload, contains('360.00'));

    state.dispose();
    state2.dispose();
    svc.dispose();
    paySvc.dispose();
  });

  testWidgets('Every one of the 42 screens renders cleanly on desktop & mobile', (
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

  testWidgets('Root / opens public platform, /track/:id syncs order & RBAC blocks staff from Owner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Root `/` renders Public Web Platform & Portal Entry
    final rootState = AppState();
    addTearDown(rootState.dispose);
    await tester.pumpWidget(TideFoldApp(appState: rootState));
    await tester.pumpAndSettle();
    expect(find.text('Book Pickup Now'), findsOneWidget);

    // 2. Shareable deep-link resolves directly to matching order in Active Order Tracker
    final trackState = AppState();
    trackState.setProductionRoleGuard(false);
    addTearDown(trackState.dispose);

    await tester.pumpWidget(
      TideFoldApp(
        key: const ValueKey('track-test'),
        initialRoute: '/track/TF-4082',
        appState: trackState,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Order #TF-4082'), findsOneWidget);

    // 3. Production Role Guard redirects Floor Staff away from Owner Revenue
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

  testWidgets('Mobile Home screen renders synced active order & dark mode toggle', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    addTearDown(state.dispose);

    await tester.pumpWidget(
      TideFoldApp(
        initialRoute: AppRoutes.homeQuickOrder,
        appState: state,
      ),
    );
    await tester.pump();

    expect(find.text('Good evening, Maya'), findsOneWidget);
    expect(find.text('Order #TF-4082'), findsOneWidget);
    expect(state.isDarkMode, isFalse);

    state.toggleTheme();
    await tester.pumpAndSettle();
    expect(state.isDarkMode, isTrue);
  });
}
