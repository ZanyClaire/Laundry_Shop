import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../navigation/app_routes.dart';
import '../state/app_state.dart';
import '../theme/tide_fold_theme.dart';
import 'tf_widgets.dart';

/// Shared GoRouter navigation & modal utilities for all 42 Tide & Fold screens.
class TfNav {
  static void go(BuildContext context, String route) {
    final state = AppStateScope.of(context);
    final meta = AppRoutes.byRoute(route);
    state.setActiveRole(meta.role);
    context.go(route);
  }

  static void push(BuildContext context, String route) {
    final state = AppStateScope.of(context);
    final meta = AppRoutes.byRoute(route);
    state.setActiveRole(meta.role);
    context.push(route);
  }

  static void backOrGo(BuildContext context, String fallbackRoute) {
    if (context.canPop()) {
      context.pop();
    } else {
      go(context, fallbackRoute);
    }
  }

  static void openHub(BuildContext context, String currentRoute) {
    final state = AppStateScope.of(context);
    showRoleAndScreenHub(
      context,
      currentRoute: currentRoute,
      onSelectRoute: (route) => go(context, route),
      onToggleTheme: state.toggleTheme,
    );
  }

  static void showNotificationsSheet(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Live Alerts & Notifications',
                  style: TideFoldTypography.display(context, size: 20),
                ),
                TfStatusPill(
                  label: '${state.liveAlerts.length} active',
                  color: c.primary,
                  showDot: false,
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final alert in state.liveAlerts) ...[
              TfCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.notifications_active_rounded,
                        size: 18, color: c.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(alert, style: context.tfText.bodySmall?.copyWith(color: c.onSurface)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  static void showWorkspaceDrawer(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final isStaffLocked =
        state.productionRoleGuard && state.portalSessionRole == 'staff';

    final items = <(String, String, IconData, String, bool)>[
      ('Public Website & Tracker', 'Landing page & order lookup', Icons.language_rounded, AppRoutes.webAppDownload, false),
      ('Customer Booking App', 'Schedule pickup & track washes', Icons.shopping_bag_rounded, AppRoutes.homeQuickOrder, false),
      ('Driver Dispatch App', 'Live stops, bag scans & payouts', Icons.local_shipping_rounded, AppRoutes.driverDispatchRoute, false),
      ('Shop Staff Floor Queue', 'Intake staging, tags & machines', Icons.storefront_rounded, AppRoutes.shopStaffIntakeQueue, false),
      ('Owner Revenue Console', 'Sales, fleet & staff permissions', Icons.analytics_rounded, AppRoutes.shopOwnerRevenueOps, isStaffLocked),
      ('Self-Service Kiosk', 'In-store QR Ph washer start', Icons.tablet_mac_rounded, AppRoutes.inStoreKiosk, false),
      ('Live Washer / Dryer Board', 'Real-time floor availability', Icons.local_laundry_service_rounded, AppRoutes.liveWasherDryerBoard, false),
      ('Sign In / Switch Account', 'Authenticate role session', Icons.login_rounded, AppRoutes.signIn, false),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.outlineVariant,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const TfBrandLogo(size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tide & Fold Workspaces',
                            style: TideFoldTypography.display(context, size: 19),
                          ),
                          Text(
                            'Switch between Customer, Fleet, Floor & Owner portals',
                            style: context.tfText.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (final item in items) ...[
                  TfCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      if (item.$5) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Owner Console is locked for Floor Staff. Sign in as Owner to access.',
                            ),
                          ),
                        );
                        return;
                      }
                      if (item.$4 == AppRoutes.shopOwnerRevenueOps) {
                        state.setPortalSessionRole('owner');
                      }
                      go(context, item.$4);
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            item.$3,
                            size: 18,
                            color: item.$5 ? c.outline : c.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.$1, style: context.tfText.titleSmall),
                              Text(item.$2, style: context.tfText.labelSmall),
                            ],
                          ),
                        ),
                        Icon(
                          item.$5
                              ? Icons.lock_outline_rounded
                              : Icons.chevron_right_rounded,
                          size: 18,
                          color: c.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Customer top header:
/// Pickup address selector + Workspace Menu (mobile) + Demo Role Hub (dev)
/// + Theme toggle + Live Notifications drawer.
class TfCustomerHeader extends StatelessWidget implements PreferredSizeWidget {
  const TfCustomerHeader({
    super.key,
    required this.currentRoute,
  });

  final String currentRoute;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final addr = state.selectedAddress;
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              if (!isDesktop) ...[
                TfCircleIconButton(
                  size: 36,
                  icon: Icons.menu_rounded,
                  tooltip: 'Workspaces & Portals',
                  onTap: () => TfNav.showWorkspaceDrawer(context),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: InkWell(
                  onTap: () => TfNav.push(context, AppRoutes.savedAddressesPin),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Pickup address',
                          style: context.tfText.labelSmall,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: c.primary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                addr.street.split(',').take(2).join(','),
                                style: context.tfText.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.expand_more_rounded,
                              size: 18,
                              color: c.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (state.showRoleHub) ...[
                TfCircleIconButton(
                  size: 36,
                  icon: Icons.apps_rounded,
                  tooltip: 'All 42 screens (Dev Hub)',
                  onTap: () => TfNav.openHub(context, currentRoute),
                ),
                const SizedBox(width: 6),
              ],
              TfCircleIconButton(
                size: 36,
                icon: context.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                tooltip: 'Toggle Light / Dark theme',
                onTap: state.toggleTheme,
              ),
              const SizedBox(width: 6),
              TfCircleIconButton(
                size: 36,
                icon: Icons.notifications_none_rounded,
                badgeDot: state.liveAlerts.isNotEmpty,
                tooltip: 'Order notifications',
                onTap: () => TfNav.showNotificationsSheet(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contextual subscreen AppBar with optional back button, title/subtitle,
/// optional branded icon, Role Hub button (gated in prod mode), and Theme toggle.
class TfSubAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TfSubAppBar({
    super.key,
    required this.title,
    required this.currentRoute,
    this.subtitle,
    this.backFallbackRoute,
    this.leadingIcon,
    this.useBrandLogo = false,
    this.extraActions = const [],
  });

  final String title;
  final String? subtitle;
  final String currentRoute;
  final String? backFallbackRoute;
  final IconData? leadingIcon;
  final bool useBrandLogo;
  final List<Widget> extraActions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          bottom: BorderSide(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              if (backFallbackRoute != null) ...[
                TfCircleIconButton(
                  size: 38,
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onTap: () => TfNav.backOrGo(context, backFallbackRoute!),
                ),
                const SizedBox(width: 10),
              ] else if (!isDesktop) ...[
                TfCircleIconButton(
                  size: 36,
                  icon: Icons.menu_rounded,
                  tooltip: 'Workspaces & Portals',
                  onTap: () => TfNav.showWorkspaceDrawer(context),
                ),
                const SizedBox(width: 10),
              ] else if (useBrandLogo) ...[
                const TfBrandLogo(size: 38),
                const SizedBox(width: 10),
              ] else if (leadingIcon != null) ...[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(leadingIcon, color: c.onPrimary, size: 20),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: TideFoldTypography.display(context, size: 19),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: context.tfText.labelSmall?.copyWith(
                          color: c.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              ...extraActions,
              if (state.showRoleHub) ...[
                const SizedBox(width: 6),
                TfCircleIconButton(
                  size: 36,
                  icon: Icons.apps_rounded,
                  tooltip: 'All 42 screens (Dev Hub)',
                  onTap: () => TfNav.openHub(context, currentRoute),
                ),
              ],
              const SizedBox(width: 6),
              TfCircleIconButton(
                size: 36,
                icon: context.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                tooltip: 'Toggle theme',
                onTap: state.toggleTheme,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
