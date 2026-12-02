import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import '../navigation/app_routes.dart';
import '../theme/tide_fold_theme.dart';
import 'tf_desktop_sidebar.dart';

/// Custom branded Tide & Fold app logo loaded from `assets/branding/tide_fold_icon.png`.
class TfBrandLogo extends StatelessWidget {
  const TfBrandLogo({
    super.key,
    this.size = 40,
    this.borderRadius,
  });

  final double size;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.28);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        'assets/branding/tide_fold_icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          color: context.tfColors.oceanBlue,
          child: Icon(
            Icons.local_laundry_service_rounded,
            color: Colors.white,
            size: size * 0.55,
          ),
        ),
      ),
    );
  }
}

/// Adaptive production shell:
/// - On Desktop (>= 1024px) with [showDesktopSidebar]: displays the persistent
///   [TfDesktopSidebar] plus a roomy responsive workspace (up to 880px for
///   transactional flows or 1320px for wide ops dashboards).
/// - On Mobile / Tablet (< 1024px) or standalone auth/landing screens: renders
///   clean edge-to-edge or centered full-bleed responsive content.
class TfResponsiveFrame extends StatelessWidget {
  const TfResponsiveFrame({
    super.key,
    required this.child,
    this.isWide = false,
    this.showDesktopSidebar = true,
  });

  final Widget child;
  final bool isWide;
  final bool showDesktopSidebar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final c = context.tfColors;
        final isDesktop = constraints.maxWidth >= 1024;

        if (isDesktop && showDesktopSidebar) {
          final maxContentW = isWide ? 1320.0 : 880.0;
          return ColoredBox(
            color: c.surface,
            child: Row(
              children: [
                const TfDesktopSidebar(),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxContentW),
                      child: ClipRect(child: child),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final maxW = isWide ? 1320.0 : 560.0;
        if (constraints.maxWidth <= maxW + 24) {
          return child;
        }
        return ColoredBox(
          color: c.surfaceContainerHigh.withValues(alpha: 0.4),
          child: Center(
            child: Container(
              width: maxW,
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.symmetric(
                  vertical: BorderSide(
                    color: c.outlineVariant.withValues(alpha: 0.45),
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: context.isDark ? 0.35 : 0.08,
                    ),
                    blurRadius: 28,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRect(child: child),
            ),
          ),
        );
      },
    );
  }
}

/// Circular icon button matching Stitch 36-40px header icon buttons.
class TfCircleIconButton extends StatelessWidget {
  const TfCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badgeDot = false,
    this.filled = false,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool badgeDot;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? c.primary : c.surfaceContainerLowest,
              border: filled
                  ? null
                  : Border.all(
                      color: c.outlineVariant.withValues(alpha: 0.6),
                    ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: filled ? c.onPrimary : c.onSurface,
            ),
          ),
          if (badgeDot)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: c.brightCoral,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surface, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
  }
}

/// Elevated tonal card matching Tide & Fold `rounded-lg` (16-20px) cards.
class TfCard extends StatelessWidget {
  const TfCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.highlighted = false,
    this.tonal = false,
    this.borderColor,
    this.borderRadius = 18,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool highlighted;
  final bool tonal;
  final Color? borderColor;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final bg = tonal ? c.surfaceContainer : c.surfaceContainerLowest;
    final bColor = borderColor ??
        (highlighted
            ? c.oceanBlue
            : c.outlineVariant.withValues(alpha: 0.5));
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(
        color: bColor,
        width: highlighted ? 2 : 1,
      ),
    );
    return Material(
      color: bg,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}

/// Pill status badge with optional colored live dot.
class TfStatusPill extends StatelessWidget {
  const TfStatusPill({
    super.key,
    required this.label,
    this.color,
    this.showDot = true,
    this.icon,
  });

  final String label;
  final Color? color;
  final bool showDot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final tone = color ?? c.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: context.isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: tone),
            const SizedBox(width: 4),
          ] else if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: context.tfText.labelSmall?.copyWith(
              color: tone,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Primary pill action button.
class TfPrimaryButton extends StatelessWidget {
  const TfPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.fullWidth = true,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool fullWidth;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final btn = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: destructive ? c.error : c.primary,
        foregroundColor: destructive ? c.onError : c.onPrimary,
        minimumSize: Size(fullWidth ? double.infinity : 0, 48),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            Icon(trailingIcon, size: 18),
          ],
        ],
      ),
    );
    return btn;
  }
}

/// Outlined pill action button.
class TfOutlinedButton extends StatelessWidget {
  const TfOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(fullWidth ? double.infinity : 0, compact ? 38 : 46),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 18,
          vertical: compact ? 8 : 12,
        ),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 16 : 18),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// Section header row with optional trailing link or mono label.
class TfSectionHeader extends StatelessWidget {
  const TfSectionHeader({
    super.key,
    required this.title,
    this.trailingText,
    this.onTrailingTap,
    this.trailingWidget,
  });

  final String title;
  final String? trailingText;
  final VoidCallback? onTrailingTap;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: context.tfText.titleMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        if (trailingWidget != null)
          trailingWidget!
        else if (trailingText != null)
          InkWell(
            onTap: onTrailingTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                trailingText!,
                style: TideFoldTypography.mono(
                  context,
                  size: 12.5,
                  color: onTrailingTap != null ? c.primary : c.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Metric card for dashboards (Owner, Driver Shift, Staff).
class TfMetricCard extends StatelessWidget {
  const TfMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.icon,
    this.accentColor,
    this.trendLabel,
  });

  final String label;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color? accentColor;
  final String? trendLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final tone = accentColor ?? c.primary;
    return TfCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.tfText.labelMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (icon != null)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 17, color: tone),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TideFoldTypography.mono(
              context,
              size: 20,
              weight: FontWeight.w700,
              color: c.onSurface,
            ),
          ),
          if (subtitle != null || trendLabel != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                if (trendLabel != null) ...[
                  Text(
                    trendLabel!,
                    style: TideFoldTypography.mono(
                      context,
                      size: 11.5,
                      color: tone,
                    ),
                  ),
                  if (subtitle != null) const SizedBox(width: 6),
                ],
                if (subtitle != null)
                  Expanded(
                    child: Text(
                      subtitle!,
                      style: context.tfText.labelSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive Role & 42-Screen Navigator Modal Sheet so the user can explore
/// every role (Customer, Driver, Staff, Kiosk, Owner, Web) and all 42 screens.
Future<void> showRoleAndScreenHub(
  BuildContext context, {
  required String currentRoute,
  required ValueChanged<String> onSelectRoute,
  required VoidCallback onToggleTheme,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _RoleHubSheet(
      currentRoute: currentRoute,
      onSelectRoute: (route) {
        Navigator.of(ctx).pop();
        onSelectRoute(route);
      },
      onToggleTheme: onToggleTheme,
    ),
  );
}

class _RoleHubSheet extends StatefulWidget {
  const _RoleHubSheet({
    required this.currentRoute,
    required this.onSelectRoute,
    required this.onToggleTheme,
  });

  final String currentRoute;
  final ValueChanged<String> onSelectRoute;
  final VoidCallback onToggleTheme;

  @override
  State<_RoleHubSheet> createState() => _RoleHubSheetState();
}

class _RoleHubSheetState extends State<_RoleHubSheet> {
  String _selectedGroup = 'All';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final groups = <String>[
      'All',
      ...{for (final s in AppRoutes.allScreens) s.group},
    ];
    final q = _query.trim().toLowerCase();
    final filtered = AppRoutes.allScreens.where((s) {
      final gOk = _selectedGroup == 'All' || s.group == _selectedGroup;
      final qOk = q.isEmpty ||
          s.title.toLowerCase().contains(q) ||
          s.stitchId.toLowerCase().contains(q) ||
          s.group.toLowerCase().contains(q);
      return gOk && qOk;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: c.outlineVariant.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: c.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: Row(
                  children: [
                    const TfBrandLogo(size: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tide & Fold · Role & Screen Hub',
                            style: context.tfText.titleMedium,
                          ),
                          Text(
                            'Jump to any role or any of the 42 Flutter screens',
                            style: context.tfText.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    TfCircleIconButton(
                      icon: context.isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      onTap: widget.onToggleTheme,
                      tooltip: 'Toggle theme',
                    ),
                  ],
                ),
              ),
              // Quick Role Switcher Bar
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  itemCount: AppRole.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final role = AppRole.values[i];
                    return ActionChip(
                      avatar: Icon(role.icon, size: 16, color: c.primary),
                      label: Text(role.label),
                      onPressed: () => widget.onSelectRoute(
                        AppRoutes.defaultRouteForRole(role),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded, size: 20),
                    hintText: 'Search all 42 screens...',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  itemCount: groups.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, i) {
                    final g = groups[i];
                    final selected = g == _selectedGroup;
                    return ChoiceChip(
                      label: Text(g),
                      selected: selected,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : c.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _selectedGroup = g),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              const Divider(),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final s = filtered[i];
                    final active = s.route == widget.currentRoute;
                    return TfCard(
                      highlighted: active,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      onTap: () => widget.onSelectRoute(s.route),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: active
                                  ? c.primary
                                  : c.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              s.icon,
                              size: 18,
                              color: active ? c.onPrimary : c.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.title, style: context.tfText.titleSmall),
                                Text(
                                  '${s.group} · ${s.stitchId}',
                                  style: TideFoldTypography.mono(
                                    context,
                                    size: 11,
                                    weight: FontWeight.w500,
                                    color: c.onSurfaceVariant,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: c.onSurfaceVariant,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Shared Customer 5-Tab Bottom Navigation Bar.
class TfCustomerBottomNav extends StatelessWidget {
  const TfCustomerBottomNav({
    super.key,
    required this.currentIndex,
    required this.onNavigate,
  });

  /// Pass -1 when no tab is highlighted (subscreens).
  final int currentIndex;
  final ValueChanged<String> onNavigate;

  static const _routes = [
    AppRoutes.homeQuickOrder,
    AppRoutes.servicePricing,
    AppRoutes.activeOrderTracker,
    AppRoutes.pickupDeliveryScheduler,
    AppRoutes.profileAccountSettings,
  ];

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 1024) {
      return const SizedBox.shrink();
    }
    final c = context.tfColors;
    final items = const [
      (Icons.home_outlined, Icons.home_rounded, 'Home'),
      (
        Icons.local_laundry_service_outlined,
        Icons.local_laundry_service_rounded,
        'Services',
      ),
      (Icons.radar_outlined, Icons.radar_rounded, 'Track'),
      (Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Schedule'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Me'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == currentIndex;
              final item = items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onNavigate(_routes[i]),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        active ? item.$2 : item.$1,
                        size: 22,
                        color: active ? c.primary : c.onSurfaceVariant,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$3,
                        style: context.tfText.labelSmall?.copyWith(
                          color: active ? c.primary : c.onSurfaceVariant,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Shared Driver 4-Tab Bottom Navigation Bar.
class TfDriverBottomNav extends StatelessWidget {
  const TfDriverBottomNav({
    super.key,
    required this.currentIndex,
    required this.onNavigate,
  });

  final int currentIndex;
  final ValueChanged<String> onNavigate;

  static const _routes = [
    AppRoutes.driverDispatchRoute,
    AppRoutes.driverScanBag,
    AppRoutes.driverEarnings,
    AppRoutes.driverProfileAbout,
  ];

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= 1024) {
      return const SizedBox.shrink();
    }
    final c = context.tfColors;
    final items = const [
      (Icons.route_outlined, Icons.route_rounded, 'Route'),
      (Icons.qr_code_scanner_rounded, Icons.qr_code_scanner_rounded, 'Scan Bag'),
      (Icons.payments_outlined, Icons.payments_rounded, 'Earnings'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Me'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: c.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == currentIndex;
              final item = items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onNavigate(_routes[i]),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        active ? item.$2 : item.$1,
                        size: 22,
                        color: active ? c.primary : c.onSurfaceVariant,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$3,
                        style: context.tfText.labelSmall?.copyWith(
                          color: active ? c.primary : c.onSurfaceVariant,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// Editorial photo banner backed by real bundled high-resolution photography
/// (or live camera bytes when captured) with subtle readability scrim.
class TfPhotoBanner extends StatelessWidget {
  const TfPhotoBanner({
    super.key,
    required this.icon,
    required this.label,
    this.caption,
    this.height = 160,
    this.badgeText,
    this.accentColor,
    this.imageAsset,
    this.imageBytes,
  });

  final IconData icon;
  final String label;
  final String? caption;
  final double height;
  final String? badgeText;
  final Color? accentColor;
  final String? imageAsset;
  final Uint8List? imageBytes;

  String _resolvedAsset() {
    if (imageAsset != null && imageAsset!.isNotEmpty) return imageAsset!;
    final lower = '${label.toLowerCase()} ${(badgeText ?? '').toLowerCase()} ${(caption ?? '').toLowerCase()}';
    if (lower.contains('concierge') ||
        lower.contains('dispatch') ||
        lower.contains('handover') ||
        lower.contains('delivery') ||
        lower.contains('pickup') ||
        lower.contains('bag')) {
      return 'assets/images/concierge_delivery.jpg';
    }
    if (lower.contains('wash') ||
        lower.contains('machine') ||
        lower.contains('dryer') ||
        lower.contains('kiosk') ||
        lower.contains('studio')) {
      return 'assets/images/modern_washers.jpg';
    }
    return 'assets/images/hero_folded_linen.jpg';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final tone = accentColor ?? c.oceanBlue;
    final fallbackBg = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tone.withValues(alpha: 0.3), c.surfaceContainerHigh],
        ),
      ),
    );

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageBytes != null)
            Image.memory(
              imageBytes!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallbackBg,
            )
          else
            Image.asset(
              _resolvedAsset(),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallbackBg,
            ),
          // Subtle bottom gradient scrim for crisp legibility
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.45, 1.0],
                colors: [
                  Colors.black.withValues(alpha: 0.14),
                  Colors.black.withValues(alpha: 0.10),
                  Colors.black.withValues(alpha: 0.72),
                ],
              ),
            ),
          ),
          if (badgeText != null)
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 13, color: tone),
                    const SizedBox(width: 5),
                    Text(
                      badgeText!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    shadows: [
                      Shadow(color: Colors.black45, blurRadius: 6),
                    ],
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple responsive bar chart for Owner Revenue & Ops analytics.
class TfBarChart extends StatelessWidget {
  const TfBarChart({
    super.key,
    required this.labels,
    required this.values,
    this.highlightIndex,
    this.height = 170,
  });

  final List<String> labels;
  final List<double> values;
  final int? highlightIndex;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.tfColors;
    final maxVal = values.fold<double>(1, (a, b) => a > b ? a : b);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final frac = (values[i] / maxVal).clamp(0.08, 1.0);
          final active = i == highlightIndex;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '₱${(values[i] / 1000).toStringAsFixed(1)}k',
                      style: TideFoldTypography.mono(
                        context,
                        size: 10.5,
                        color: active ? c.primary : c.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: frac,
                        widthFactor: 0.72,
                        child: Container(
                          decoration: BoxDecoration(
                            color: active
                                ? c.oceanBlue
                                : c.primary.withValues(alpha: 0.28),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      labels[i],
                      style: context.tfText.labelSmall?.copyWith(
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? c.onSurface : c.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
