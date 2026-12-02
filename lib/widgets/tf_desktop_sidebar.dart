import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../navigation/app_routes.dart';
import '../state/app_state.dart';
import '../theme/tide_fold_theme.dart';
import 'tf_backend_sheet.dart';
import 'tf_shell.dart';
import 'tf_widgets.dart';

/// Production desktop navigation sidebar rendered on viewports >= 1024px
/// so Customer, Driver, Staff, Owner, and Kiosk workspaces behave like a
/// cohesive multi-role web application instead of a floating phone frame.
class TfDesktopSidebar extends StatelessWidget {
  const TfDesktopSidebar({super.key});

  String _currentPath(BuildContext context) {
    try {
      return GoRouterState.of(context).uri.path;
    } catch (_) {
      return AppRoutes.homeQuickOrder;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);
    final path = _currentPath(context);
    final isStaffLocked =
        state.productionRoleGuard && state.portalSessionRole == 'staff';

    final workspaces = <(String, IconData, String, bool)>[
      ('Customer App', Icons.shopping_bag_rounded, AppRoutes.homeQuickOrder, false),
      ('Driver Dispatch', Icons.local_shipping_rounded, AppRoutes.driverDispatchRoute, false),
      ('Shop Staff Floor', Icons.storefront_rounded, AppRoutes.shopStaffIntakeQueue, false),
      ('Owner Console', Icons.analytics_rounded, AppRoutes.shopOwnerRevenueOps, isStaffLocked),
      ('Self-Serve Kiosk', Icons.tablet_mac_rounded, AppRoutes.inStoreKiosk, false),
      ('Live Machine Board', Icons.local_laundry_service_rounded, AppRoutes.liveWasherDryerBoard, false),
    ];

    final activeGroup = _groupForPath(path);
    final sectionLinks = _linksForGroup(activeGroup, isStaffLocked);

    return Material(
      color: c.surfaceContainerLowest,
      child: Container(
        width: 256,
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(color: c.outlineVariant.withValues(alpha: 0.45)),
          ),
        ),
        child: Column(
        children: [
          // Brand header
          InkWell(
            onTap: () => TfNav.go(context, AppRoutes.webAppDownload),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 16, 14),
              child: Row(
                children: [
                  const TfBrandLogo(size: 38),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tide & Fold',
                          style: TideFoldTypography.display(context, size: 19),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Downtown Hub · Live',
                          style: context.tfText.labelSmall?.copyWith(
                            color: c.primary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 15,
                    color: c.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: c.outlineVariant.withValues(alpha: 0.4)),

          // Scrollable navigation body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                  child: Text(
                    'WORKSPACES',
                    style: context.tfText.labelSmall?.copyWith(
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                      color: c.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final ws in workspaces)
                  _SidebarItem(
                    label: ws.$1,
                    icon: ws.$2,
                    active: _isWorkspaceActive(ws.$3, path),
                    locked: ws.$4,
                    onTap: () {
                      if (ws.$4) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Owner Console locked for Floor Staff. Sign in as Owner to unlock.',
                            ),
                          ),
                        );
                        return;
                      }
                      if (ws.$3 == AppRoutes.shopOwnerRevenueOps) {
                        state.setPortalSessionRole('owner');
                      }
                      TfNav.go(context, ws.$3);
                    },
                  ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                  child: Text(
                    activeGroup.toUpperCase(),
                    style: context.tfText.labelSmall?.copyWith(
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                      color: c.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final link in sectionLinks)
                  _SidebarItem(
                    label: link.$1,
                    icon: link.$2,
                    active: path == link.$3 ||
                        (link.$3 == AppRoutes.activeOrderTracker &&
                            path.startsWith('/track/')),
                    onTap: () => TfNav.go(context, link.$3),
                  ),
              ],
            ),
          ),

          // Footer controls (Account, Cloud Sync, Theme)
          Divider(height: 1, color: c.outlineVariant.withValues(alpha: 0.4)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              children: [
                InkWell(
                  onTap: () => showBackendSettingsSheet(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: c.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: c.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.backendConfig.mode.label,
                            style: context.tfText.labelSmall?.copyWith(
                              color: c.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.cloud_done_outlined,
                          size: 15,
                          color: c.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => TfNav.go(context, AppRoutes.signIn),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        icon: const Icon(Icons.login_rounded, size: 15),
                        label: const Text(
                          'Switch Role',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    TfCircleIconButton(
                      size: 36,
                      icon: context.isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      tooltip: 'Toggle Light / Dark theme',
                      onTap: state.toggleTheme,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  String _groupForPath(String path) {
    if (path.startsWith('/driver/')) return 'Driver Menu';
    if (path.startsWith('/owner/')) return 'Owner Controls';
    if (path.startsWith('/staff/') ||
        path.startsWith('/kiosk') ||
        path.startsWith('/board')) {
      return 'Hub Floor';
    }
    return 'Customer Menu';
  }

  bool _isWorkspaceActive(String wsRoute, String currentPath) {
    if (wsRoute == AppRoutes.homeQuickOrder) {
      return currentPath.startsWith('/customer/') ||
          currentPath.startsWith('/track/');
    }
    if (wsRoute == AppRoutes.driverDispatchRoute) {
      return currentPath.startsWith('/driver/');
    }
    if (wsRoute == AppRoutes.shopStaffIntakeQueue) {
      return currentPath.startsWith('/staff/');
    }
    if (wsRoute == AppRoutes.shopOwnerRevenueOps) {
      return currentPath.startsWith('/owner/');
    }
    if (wsRoute == AppRoutes.inStoreKiosk) {
      return currentPath == AppRoutes.inStoreKiosk || currentPath == '/kiosk';
    }
    if (wsRoute == AppRoutes.liveWasherDryerBoard) {
      return currentPath == AppRoutes.liveWasherDryerBoard ||
          currentPath == '/board';
    }
    return false;
  }

  List<(String, IconData, String)> _linksForGroup(
    String group,
    bool isStaffLocked,
  ) {
    switch (group) {
      case 'Driver Menu':
        return const [
          ('Dispatch Route', Icons.alt_route_rounded, AppRoutes.driverDispatchRoute),
          ('Scan Bag Tag', Icons.qr_code_scanner_rounded, AppRoutes.driverScanBag),
          ('Customer Chat', Icons.chat_bubble_outline_rounded, AppRoutes.driverChatDriverView),
          ('Earnings & Payouts', Icons.payments_outlined, AppRoutes.driverEarnings),
          ('Shift Summary', Icons.summarize_outlined, AppRoutes.driverShiftSummary),
          ('Incident Support', Icons.report_problem_outlined, AppRoutes.driverIncidentSupport),
          ('Driver Profile', Icons.person_outline_rounded, AppRoutes.driverProfileAbout),
        ];
      case 'Owner Controls':
        return [
          ('Revenue & Ops', Icons.bar_chart_rounded, AppRoutes.shopOwnerRevenueOps),
          ('Fleet & Customers', Icons.groups_rounded, AppRoutes.ownerDriverCustomerMonitor),
          ('Floor Intake Queue', Icons.storefront_rounded, AppRoutes.shopStaffIntakeQueue),
          ('Live Machine Board', Icons.local_laundry_service_rounded, AppRoutes.liveWasherDryerBoard),
          ('Staff & Pricing', Icons.manage_accounts_rounded, AppRoutes.staffOwnerSettings),
        ];
      case 'Hub Floor':
        return [
          ('Intake Queue', Icons.inventory_2_outlined, AppRoutes.shopStaffIntakeQueue),
          ('Live Machine Board', Icons.local_laundry_service_rounded, AppRoutes.liveWasherDryerBoard),
          ('Self-Serve Kiosk', Icons.tablet_mac_rounded, AppRoutes.inStoreKiosk),
          if (!isStaffLocked)
            ('Owner Revenue', Icons.bar_chart_rounded, AppRoutes.shopOwnerRevenueOps),
          ('Hub Account', Icons.manage_accounts_rounded, AppRoutes.staffOwnerSettings),
        ];
      default:
        return const [
          ('Quick Order', Icons.home_rounded, AppRoutes.homeQuickOrder),
          ('Services & Rates', Icons.local_laundry_service_outlined, AppRoutes.servicePricing),
          ('Schedule Pickup', Icons.calendar_today_rounded, AppRoutes.pickupDeliveryScheduler),
          ('Live Order Tracker', Icons.track_changes_rounded, AppRoutes.activeOrderTracker),
          ('Order History', Icons.history_rounded, AppRoutes.orderHistoryRebook),
          ('Weekly Plan', Icons.autorenew_rounded, AppRoutes.recurringWeeklyPlan),
          ('Vouchers & Promos', Icons.confirmation_number_outlined, AppRoutes.promoVouchersReferrals),
          ('Saved Addresses', Icons.location_on_outlined, AppRoutes.savedAddressesPin),
          ('Profile & Settings', Icons.person_outline_rounded, AppRoutes.profileAccountSettings),
        ];
    }
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.locked = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: active ? c.primary.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: locked
                      ? c.outline
                      : active
                          ? c.primary
                          : c.onSurfaceVariant,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: context.tfText.bodySmall?.copyWith(
                      color: locked
                          ? c.outline
                          : active
                              ? c.primary
                              : c.onSurface,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (locked)
                  Icon(Icons.lock_outline_rounded, size: 14, color: c.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
