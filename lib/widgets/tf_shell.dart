import 'package:material_ui/material_ui.dart';
import '../navigation/app_routes.dart';
import '../state/app_state.dart';
import '../theme/tide_fold_theme.dart';
import 'tf_widgets.dart';

/// Shared navigation & modal utilities for all 42 Tide & Fold screens.
class TfNav {
  static void go(BuildContext context, String route) {
    final state = AppStateScope.of(context);
    final meta = AppRoutes.byRoute(route);
    state.setActiveRole(meta.role);
    Navigator.of(context).pushReplacementNamed(route);
  }

  static void push(BuildContext context, String route) {
    final state = AppStateScope.of(context);
    final meta = AppRoutes.byRoute(route);
    state.setActiveRole(meta.role);
    Navigator.of(context).pushNamed(route);
  }

  static void backOrGo(BuildContext context, String fallbackRoute) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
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
}

/// Customer top header matching Stitch screens 6, 7, 8, 12:
/// Pickup address selector + Role Hub switcher + Theme toggle + Notifications.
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
              TfCircleIconButton(
                size: 36,
                icon: Icons.apps_rounded,
                tooltip: 'Roles & all 42 screens',
                onTap: () => TfNav.openHub(context, currentRoute),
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
              const SizedBox(width: 6),
              TfCircleIconButton(
                size: 36,
                icon: Icons.notifications_none_rounded,
                badgeDot: true,
                tooltip: 'Order notifications',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Order #TF-4082 · Delivered to concierge at 6:28 PM',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contextual subscreen AppBar with optional back button, title/subtitle,
/// Role Hub button, and Theme toggle.
class TfSubAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TfSubAppBar({
    super.key,
    required this.title,
    required this.currentRoute,
    this.subtitle,
    this.backFallbackRoute,
    this.leadingIcon,
    this.extraActions = const [],
  });

  final String title;
  final String? subtitle;
  final String currentRoute;
  final String? backFallbackRoute;
  final IconData? leadingIcon;
  final List<Widget> extraActions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final state = AppStateScope.of(context);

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
              const SizedBox(width: 6),
              TfCircleIconButton(
                size: 36,
                icon: Icons.apps_rounded,
                tooltip: 'Roles & all 42 screens',
                onTap: () => TfNav.openHub(context, currentRoute),
              ),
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
