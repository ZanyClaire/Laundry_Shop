import 'package:go_router/go_router.dart';
import '../state/app_state.dart';
import 'app_routes.dart';
import 'screen_registry.dart';

/// Production GoRouter configuration covering all 42 Stitch routes,
/// shareable deep-link aliases (`/track/:orderId`, `/kiosk`, `/board`, `/download`),
/// and role-based route protection when Production Role Guard is active.
GoRouter createAppRouter({
  required AppState state,
  String initialLocation = AppRoutes.homeQuickOrder,
}) {
  final screenBuilders = buildScreenRoutes();

  const publicRoutes = {
    AppRoutes.appLaunchIntro,
    AppRoutes.signIn,
    AppRoutes.createAccount,
    AppRoutes.otpVerification,
    AppRoutes.forgotPassword,
    AppRoutes.driverSignIn,
    AppRoutes.driverRegistration,
    AppRoutes.shopStaffSignIn,
    AppRoutes.shopOwnerSignIn,
    AppRoutes.inStoreKiosk,
    AppRoutes.webAppDownload,
  };

  const ownerOnlyRoutes = {
    AppRoutes.shopOwnerRevenueOps,
    AppRoutes.ownerDriverCustomerMonitor,
  };

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: state,
    redirect: (context, routerState) {
      final path = routerState.uri.path;
      if (!state.productionRoleGuard) return null;

      final isPublicDeepLink =
          path.startsWith('/track/') ||
          path == '/kiosk' ||
          path == '/download';

      if (!state.isAuthenticated &&
          !publicRoutes.contains(path) &&
          !isPublicDeepLink) {
        return AppRoutes.signIn;
      }
      if (state.portalSessionRole == 'staff' && ownerOnlyRoutes.contains(path)) {
        return AppRoutes.shopStaffIntakeQueue;
      }
      return null;
    },
    routes: [
      // Shareable deep-link aliases
      GoRoute(
        path: '/',
        redirect: (_, _) => AppRoutes.homeQuickOrder,
      ),
      GoRoute(
        path: '/track/:orderId',
        builder: (context, _) =>
            screenBuilders[AppRoutes.activeOrderTracker]!(context),
      ),
      GoRoute(
        path: '/kiosk',
        redirect: (_, _) => AppRoutes.inStoreKiosk,
      ),
      GoRoute(
        path: '/board',
        redirect: (_, _) => AppRoutes.liveWasherDryerBoard,
      ),
      GoRoute(
        path: '/download',
        redirect: (_, _) => AppRoutes.webAppDownload,
      ),

      // All 42 canonical Stitch screen routes
      for (final entry in screenBuilders.entries)
        GoRoute(
          path: entry.key,
          builder: (context, _) => entry.value(context),
        ),
    ],
    errorBuilder: (context, _) =>
        screenBuilders[AppRoutes.homeQuickOrder]!(context),
  );
}
